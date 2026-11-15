"""
Marcbantu Africa — machinery logic.

Pure functions, standard library only, so they run in a Worker and in tests.

The two questions this answers for a farmer:
  * "How much work did the tractor actually do?"  -> area from a GPS track
  * "When does it need servicing?"                -> engine hours, not dates
"""

import math

from services import geo_service as geo

DEFAULT_SERVICE_INTERVAL_H = 250.0


# ------------------------------------------------------------------ tracks
def track_distance_m(track) -> float:
    """Total path length of a GPS track in metres.

    `track` is a list of {"lat": .., "lon": ..} or [lat, lon] points.
    """
    pts = _points(track)
    if len(pts) < 2:
        return 0.0
    total = 0.0
    for i in range(len(pts) - 1):
        total += geo.haversine_m(pts[i][0], pts[i][1], pts[i + 1][0], pts[i + 1][1])
    return total


def _points(track):
    out = []
    for item in track or []:
        try:
            if isinstance(item, dict):
                lat = item.get("lat", item.get("latitude"))
                lon = item.get("lon", item.get("lng", item.get("longitude")))
            else:
                lat, lon = item[0], item[1]
            out.append((float(lat), float(lon)))
        except (TypeError, ValueError, IndexError):
            continue
    return out


def swept_area_ha(track, width_m) -> float:
    """Hectares worked, from distance travelled and implement width.

    This is the honest approximation a machine without a section controller
    can produce: distance x width. It over-counts when passes overlap, so
    `swept_area_ha` is reported for the session and callers should say so.
    """
    if not width_m or width_m <= 0:
        return 0.0
    return round(track_distance_m(track) * float(width_m) / 10_000.0, 4)


def summarise_session(track, width_m, engine_hours=None, fuel_litres=None) -> dict:
    """Everything worth storing about one work session."""
    distance = track_distance_m(track)
    area = swept_area_ha(track, width_m)
    out = {
        "distance_m": round(distance, 1),
        "area_ha": area,
    }
    if engine_hours:
        out["engine_hours"] = round(float(engine_hours), 2)
        if distance > 0 and engine_hours > 0:
            out["avg_speed_kmh"] = round((distance / 1000.0) / float(engine_hours), 2)
    if fuel_litres:
        out["fuel_litres"] = round(float(fuel_litres), 2)
        if engine_hours and engine_hours > 0:
            out["fuel_per_hour"] = round(float(fuel_litres) / float(engine_hours), 2)
    if distance > 0 and area > 0:
        out["m2_per_ha_note"] = "area is distance x implement width; overlapping passes over-count"
    return out


# --------------------------------------------------------------- servicing
def service_status(current_hours: float, interval_h: float = None, last_service_hours: float = 0.0) -> dict:
    """Where the machine stands against its service interval."""
    interval = float(interval_h or DEFAULT_SERVICE_INTERVAL_H)
    if interval <= 0:
        interval = DEFAULT_SERVICE_INTERVAL_H
    current = float(current_hours or 0.0)
    last = float(last_service_hours or 0.0)

    due_at = last + interval
    remaining = due_at - current

    if remaining <= 0:
        state = "overdue"
    elif remaining <= interval * 0.1:
        state = "due_soon"
    else:
        state = "ok"

    return {
        "due_at_hours": round(due_at, 1),
        "remaining_hours": round(remaining, 1),
        "interval_hours": round(interval, 1),
        "state": state,
    }


def next_service_hours(current_hours: float, interval_h: float, last_service_hours: float = 0.0) -> float:
    return round(float(last_service_hours or 0.0) + float(interval_h or DEFAULT_SERVICE_INTERVAL_H), 1)


# ------------------------------------------------------------------ costing
def estimate_cost(hectares=None, rate_per_ha=None, engine_hours=None, hourly_rate=None) -> dict:
    """Quote a job either per hectare or per engine hour."""
    per_ha = None
    if hectares is not None and rate_per_ha:
        per_ha = round(float(hectares) * float(rate_per_ha), 2)
    per_hour = None
    if engine_hours is not None and hourly_rate:
        per_hour = round(float(engine_hours) * float(hourly_rate), 2)

    if per_ha is not None and per_hour is not None:
        total = per_ha          # per-hectare pricing wins when both exist
        basis = "per_hectare"
    elif per_ha is not None:
        total = per_ha
        basis = "per_hectare"
    elif per_hour is not None:
        total = per_hour
        basis = "per_hour"
    else:
        return {"total": None, "basis": None, "note": "No rate is set for this machine"}

    return {"total": total, "basis": basis}


# -------------------------------------------------------------- utilisation
def utilisation(usage_rows, days: int = 30, hours_per_day: float = 8.0) -> dict:
    """How hard a machine is being worked, as a fraction of a working day."""
    hours = 0.0
    for row in usage_rows or []:
        try:
            hours += float(row.get("engine_hours") or 0.0)
        except (TypeError, ValueError):
            continue
    capacity = max(1, int(days)) * float(hours_per_day or 8.0)
    pct = (hours / capacity) * 100.0 if capacity else 0.0
    return {
        "engine_hours": round(hours, 1),
        "capacity_hours": round(capacity, 1),
        "utilisation_pct": round(min(pct, 100.0), 1),
    }


# ------------------------------------------------------------------ bookings
BOOKING_TRANSITIONS = {
    "requested": {"accepted", "declined", "cancelled"},
    "accepted": {"completed", "cancelled"},
    "declined": set(),
    "completed": set(),
    "cancelled": set(),
}


def can_transition(current: str, target: str) -> bool:
    return target in BOOKING_TRANSITIONS.get((current or "").strip(), set())


def is_open(status: str) -> bool:
    return (status or "").strip() in ("requested", "accepted")
