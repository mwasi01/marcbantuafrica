"""
Marcbantu Africa - drone mission logic.

Pure standard library, no I/O, so it runs in a Worker and in tests.

The job here is to keep a flight's lifecycle honest: when is a mission
flyable-complete, when may it be queued, what may be recorded as a product.
Photogrammetry itself happens elsewhere (ODM on a compute node); this module
is the contract around it.
"""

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
        gsd_m = (alt * (sensor_width_mm / 1000.0)) / (focal_mm * image_width_px)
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

    status = (out.get("status") or "").strip()
    if status == "done" and not out["has_orthomosaic"]:
        out["warning"] = "Mission is marked done but no orthomosaic was recorded"
    return out
