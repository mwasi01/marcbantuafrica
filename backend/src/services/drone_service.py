"""
Marcbantu Africa - drone mission logic.

Pure standard library, no I/O, so it runs in a Worker and in tests.

The job here is to keep a flight's lifecycle honest: when is a mission
flyable-complete, when may it be queued, what may be recorded as a product.
Photogrammetry itself happens elsewhere (ODM on a compute node); this module
is the contract around it.
"""
import json
import math

# Minimum photos before a mission can be handed to ODM. Below this,
# structure-from-motion has nothing to reconstruct.
MIN_PHOTOS = 12

# Realistic overlap for agricultural mapping; below this, orthomosaics have
# holes between flight lines.
RECOMMENDED_OVERLAP_PCT = 70

TRANSITIONS = {
    "uploading":  {"ready", "failed"},
    "ready":      {"queued", "uploading", "failed"},
    "queued":     {"processing", "failed"},
    "processing": {"done", "failed"},
    "done":       set(),
    "failed":     {"uploading", "ready"},     # retry after fixing the flight
}

PRODUCT_KINDS = {"orthomosaic", "dsm", "pointcloud", "tiles", "report"}
PHOTO_KIND = "photo"
PLATFORMS = {"manual", "dji", "mavlink"}
SIMULATED_DRONE_COMMANDS = {
    "hold", "resume", "return_to_home", "land", "emergency_stop",
}


def validate_rgb_analysis(value: dict) -> dict:
    """Validate a low-resolution RGB greenness proxy, not a crop diagnosis."""
    if not isinstance(value, dict) or value.get("method") != "vari_rgb_v1":
        raise ValueError("RGB analysis must use method vari_rgb_v1")
    try:
        mean_vari = float(value["mean_vari"])
        green_fraction = float(value["green_fraction"])
        sample_count = int(value["sample_count"])
    except (KeyError, TypeError, ValueError):
        raise ValueError("RGB analysis values are incomplete or invalid")
    if not math.isfinite(mean_vari) or not -1 <= mean_vari <= 1:
        raise ValueError("mean_vari must be between -1 and 1")
    if not math.isfinite(green_fraction) or not 0 <= green_fraction <= 1:
        raise ValueError("green_fraction must be between 0 and 1")
    if not 1 <= sample_count <= 262144:
        raise ValueError("sample_count must be between 1 and 262144")
    return {
        "method": "vari_rgb_v1",
        "mean_vari": round(mean_vari, 4),
        "green_fraction": round(green_fraction, 4),
        "sample_count": sample_count,
        "label": "RGB greenness estimate; not NDVI or an agronomic diagnosis",
    }


def asset_rgb_analysis(asset: dict) -> dict | None:
    meta = asset.get("meta_json")
    if not meta:
        return None
    try:
        decoded = json.loads(meta) if isinstance(meta, str) else meta
        analysis = decoded.get("rgb_analysis") if isinstance(decoded, dict) else None
        return validate_rgb_analysis(analysis) if analysis else None
    except (TypeError, ValueError):
        return None


def aggregate_rgb_health(assets) -> dict | None:
    """Summarize available RGB proxies; never label them NDVI or diagnosis."""
    samples = [
        analysis for analysis in (asset_rgb_analysis(a) for a in assets or [])
        if analysis is not None
    ]
    if not samples:
        return None
    count = sum(item["sample_count"] for item in samples)
    return {
        "method": "vari_rgb_v1",
        "mean_vari": round(sum(item["mean_vari"] * item["sample_count"] for item in samples) / count, 4),
        "green_fraction": round(sum(item["green_fraction"] * item["sample_count"] for item in samples) / count, 4),
        "photos_analyzed": len(samples),
        "sample_count": count,
        "label": "RGB greenness estimate; not NDVI or an agronomic diagnosis",
    }


def can_transition(current: str, target: str) -> bool:
    return target in TRANSITIONS.get((current or "").strip(), set())


def check_ready(photo_count: int, overlap_pct=None) -> tuple:
    """May this mission be queued? Returns (ok, reasons)."""
    reasons = []
    count = int(photo_count or 0)
    if count < MIN_PHOTOS:
        reasons.append(f"Only {count} photos; ODM needs at least {MIN_PHOTOS}")
    if overlap_pct is not None:
        try:
            if float(overlap_pct) < RECOMMENDED_OVERLAP_PCT:
                reasons.append(
                    f"Overlap {float(overlap_pct):.0f}% is below the recommended "
                    f"{RECOMMENDED_OVERLAP_PCT}%; expect gaps"
                )
        except (TypeError, ValueError):
            pass
    # Overlap is advisory: too little is a warning, not a blocker.
    blocking = [r for r in reasons if not r.startswith("Overlap")]
    return (len(blocking) == 0, reasons)


def gsd_from_altitude(altitude_m: float, sensor_width_mm: float = 13.2,
                      image_width_px: int = 5472, focal_mm: float = 8.8) -> float:
    """Ground sample distance in cm/pixel, for one common drone camera.

    GSD = (altitude x sensor width) / (focal length x image width)
    Defaults match a 1-inch sensor at 8.8 mm; override for other cameras.
    """
    try:
        alt = float(altitude_m)
        if alt <= 0:
            return 0.0
        gsd_m = (alt * sensor_width_mm) / (focal_mm * image_width_px)
        return round(gsd_m * 100.0, 2)
    except (TypeError, ValueError, ZeroDivisionError):
        return 0.0


def flight_estimate(area_ha: float, gsd_cm: float, overlap_pct: float = 75.0) -> dict:
    """Rough flight planning numbers, for advising the pilot before flying.

    Deliberately conservative and clearly labelled as an estimate: battery,
    wind and terrain decide the real flight.
    """
    try:
        area = float(area_ha or 0)
        gsd = float(gsd_cm or 0)
    except (TypeError, ValueError):
        return {"error": "area and gsd must be numbers"}

    if area <= 0 or gsd <= 0:
        return {"error": "area_ha and gsd_cm must be greater than zero"}

    # Effective coverage per photo shrinks as overlap rises: 75/75 overlap
    # keeps ~6% of each frame unique. This is an approximation of a
    # cross-hatched flight plan, not a survey-grade calculation.
    keep = max(0.02, (1.0 - float(overlap_pct or 75.0) / 100.0) ** 2)
    footprint_m2 = (gsd / 100.0 * 5472) * (gsd / 100.0 * 3648)
    useful_m2 = footprint_m2 * keep
    photos = int((area * 10_000.0) / useful_m2) if useful_m2 > 0 else 0

    # At ~5 m/s ground speed, a 20-minute battery covers about 6 km of flight
    # line; time is the flight distance plus turns, not the area.
    return {
        "estimated_photos": photos,
        "gsd_cm": round(gsd, 2),
        "overlap_pct": round(float(overlap_pct or 75.0), 1),
        "note": "estimate only - battery, wind and terrain decide the real flight",
    }


def summarise(mission: dict, assets=None) -> dict:
    """Mission plus a clear statement of what exists and what is missing."""
    out = dict(mission or {})
    assets = assets or []
    by_kind = {}
    for a in assets:
        by_kind.setdefault(a.get("kind"), []).append(a)

    out["has_orthomosaic"] = bool(by_kind.get("orthomosaic"))
    out["has_dsm"] = bool(by_kind.get("dsm"))
    out["assets_by_kind"] = {k: len(v) for k, v in by_kind.items()}
    out["rgb_health"] = aggregate_rgb_health(assets)

    status = (out.get("status") or "").strip()
    if status == "done" and not out["has_orthomosaic"]:
        out["warning"] = "Mission is marked done but no orthomosaic was recorded"
    return out


def planning_brief(mission: dict) -> dict:
    """Return a provider-labelled, non-executable flight planning brief."""
    platform = (mission.get("platform") or "manual").strip().lower()
    if platform not in PLATFORMS:
        platform = "manual"
    area = mission.get("area_ha")
    gsd = mission.get("gsd_cm")
    estimate = flight_estimate(area, gsd, mission.get("overlap_pct")) if area and gsd else None
    return {
        "platform": platform,
        "status": "planning_only",
        "executable": False,
        "dispatch_enabled": False,
        "estimate": estimate,
        "parameters": {
            "area_ha": area,
            "altitude_m": mission.get("altitude_m"),
            "gsd_cm": gsd,
            "overlap_pct": mission.get("overlap_pct"),
        },
        "preflight_checks": [
            "Pilot confirms airspace, local rules, weather, and landowner permission.",
            "Pilot independently validates the survey and flight envelope in the vendor app.",
            "This brief is not a DJI wayline, MAVLink mission, or vehicle command file.",
        ],
    }
