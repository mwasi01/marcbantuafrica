"""
Marcbantu Africa — machinery routes.

Owners register machines, log work sessions (which convert a GPS track into
hectares), record services, and hire them out to other farmers.
"""
import json

from constants import ErrorCode, HTTP, Tier
from db import DB
from middleware import check_tier
from services import machinery_service as mech
from utils import (
    error_response,
    log_event,
    now_iso,
    parse_json,
    require_auth,
    require_fields,
    success_response,
    to_float,
    to_int,
)


async def _owned(db, machine_id: int, farmer_id: int):
    return await db.query_one(
        "SELECT * FROM machinery WHERE id = ? AND owner_id = ?", [machine_id, farmer_id]
    )


def _with_service(row: dict) -> dict:
    """Attach the service state to a machine row."""
    out = dict(row)
    last = row.get("last_service_hours")
    if last is None:
        last = 0.0
    out["service"] = mech.service_status(
        row.get("current_hours") or 0.0,
        row.get("service_interval_h"),
        last,
    )
    return out


# ============================================================
# LIST / CREATE MACHINES
# ============================================================
async def list_machinery(request, env):
    """GET /api/machinery — my machines, with service state."""
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    rows = await db.query(
        """
        SELECT m.*,
               (SELECT MAX(hours_at_service) FROM machinery_services s
                 WHERE s.machinery_id = m.id) AS last_service_hours
        FROM machinery m
        WHERE m.owner_id = ? AND m.active = 1
        ORDER BY m.kind, m.name
        """,
        [user["id"]],
    )
    return success_response([_with_service(r) for r in rows or []])


async def create_machinery(request, env):
    """POST /api/machinery"""
    user, err = require_auth(request, env)
    if err:
        return err

    data = await parse_json(request)
    err_msg = require_fields(data, ["name"])
    if err_msg:
        return error_response(err_msg, status=HTTP.BAD_REQUEST, code=ErrorCode.MISSING_FIELD)

    db = DB(env)
    machine_id = await db.insert("machinery", {
        "owner_id": user["id"],
        "farm_id": to_int(data.get("farm_id")) or None,
        "name": str(data["name"]).strip()[:120],
        "kind": (data.get("kind") or "tractor").strip()[:40],
        "make": data.get("make"),
        "model": data.get("model"),
        "year": to_int(data.get("year")) or None,
        "power_hp": to_float(data.get("power_hp")) or None,
        "implement_width_m": to_float(data.get("implement_width_m")) or None,
        "registration_no": data.get("registration_no"),
        "hourly_rate": to_float(data.get("hourly_rate")) or None,
        "hire_rate_per_ha": to_float(data.get("hire_rate_per_ha")) or None,
        "fuel_litres_per_hour": to_float(data.get("fuel_litres_per_hour")) or None,
        "current_hours": to_float(data.get("current_hours")) or 0.0,
        "service_interval_h": to_float(data.get("service_interval_h")) or 250.0,
        "for_hire": 1 if data.get("for_hire") else 0,
        "location_lat": to_float(data.get("location_lat")) or None,
        "location_lon": to_float(data.get("location_lon")) or None,
        "notes": data.get("notes"),
    })

    row = await db.query_one("SELECT * FROM machinery WHERE id = ?", [machine_id])
    return success_response(_with_service(row), message="Machine added", status=HTTP.CREATED)


async def get_machinery(request, env, machine_id: int):
    """GET /api/machinery/:id — machine, recent sessions and service history."""
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    machine = await _owned(db, machine_id, user["id"])
    if not machine:
        return error_response("Machine not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)

    usage = await db.query(
        """SELECT id, work_type, started_at, ended_at, engine_hours, fuel_litres,
                  distance_m, area_ha, plot_id
           FROM machinery_usage WHERE machinery_id = ?
           ORDER BY COALESCE(started_at, created_at) DESC LIMIT 20""",
        [machine_id],
    )
    services = await db.query(
        """SELECT id, service_type, done_at, hours_at_service, next_due_hours, cost
           FROM machinery_services WHERE machinery_id = ?
           ORDER BY COALESCE(done_at, created_at) DESC LIMIT 20""",
        [machine_id],
    )

    out = _with_service(machine)
    out["recent_usage"] = usage or []
    out["services"] = services or []
    out["utilisation_30d"] = mech.utilisation(usage or [], days=30)
    return success_response(out)


# ============================================================
# LOG A WORK SESSION
# ============================================================
async def log_usage(request, env, machine_id: int):
    """POST /api/machinery/:id/usage

    Body: {track: [{lat, lon}...], engine_hours?, fuel_litres?, work_type?,
           plot_id?, started_at?, ended_at?}

    Distance and hectares are computed here from the track, and engine hours
    are added to the machine so its service clock stays correct.
    """
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    machine = await _owned(db, machine_id, user["id"])
    if not machine:
        return error_response("Machine not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)

    data = await parse_json(request)
    track = data.get("track") or data.get("points") or []
    width = to_float(data.get("implement_width_m")) or machine.get("implement_width_m")
    engine_hours = to_float(data.get("engine_hours"))
    fuel = to_float(data.get("fuel_litres"))

    summary = mech.summarise_session(track, width, engine_hours=engine_hours, fuel_litres=fuel)
    if not summary.get("distance_m"):
        return error_response("A track with at least two points is required to log work",
                              status=HTTP.BAD_REQUEST, code=ErrorCode.VALIDATION_ERROR)

    # Keep the stored track small: 5 m tolerance removes GPS jitter without
    # changing the shape of a field pass.
    simplified = geo_simplify(track, 5.0)

    usage_id = await db.insert("machinery_usage", {
        "machinery_id": machine_id,
        "operator_id": to_int(data.get("operator_id")) or user["id"],
        "plot_id": to_int(data.get("plot_id")) or None,
        "work_type": (data.get("work_type") or "field work").strip()[:60],
        "started_at": data.get("started_at") or now_iso(),
        "ended_at": data.get("ended_at") or now_iso(),
        "engine_hours": engine_hours,
        "fuel_litres": fuel,
        "distance_m": summary.get("distance_m"),
        "area_ha": summary.get("area_ha"),
        "track_json": json.dumps(simplified, separators=(",", ":")),
        "notes": data.get("notes"),
    })

    # Engine hours are cumulative: this is the machine's wear clock.
    if engine_hours and engine_hours > 0:
        await db.update(
            "machinery",
            {
                "current_hours": float(machine.get("current_hours") or 0.0) + float(engine_hours),
                "updated_at": now_iso(),
            },
            "id = ?",
            [machine_id],
        )

    updated = await db.query_one(
        """SELECT m.*, (SELECT MAX(hours_at_service) FROM machinery_services s
                        WHERE s.machinery_id = m.id) AS last_service_hours
           FROM machinery m WHERE m.id = ?""",
        [machine_id],
    )

    log_event("machinery_usage_logged", {
        "machinery_id": machine_id, "area_ha": summary.get("area_ha"),
        "distance_m": summary.get("distance_m"),
    })

    return success_response({
        "usage_id": usage_id,
        "summary": summary,
        "machine": _with_service(updated) if updated else None,
    }, message="Work session logged", status=HTTP.CREATED)


def geo_simplify(track, tolerance_m: float):
    """Wrap geo_service.simplify for {lat, lon} dictionaries."""
    from services import geo_service

    pts = []
    for item in track or []:
        try:
            if isinstance(item, dict):
                pts.append((float(item.get("lat")), float(item.get("lon", item.get("lng")))))
            else:
                pts.append((float(item[0]), float(item[1])))
        except (TypeError, ValueError):
            continue
    simple = geo_service.simplify(pts, tolerance_m)
    return [{"lat": lat, "lon": lon} for lat, lon in simple]


# ============================================================
# RECORD A SERVICE
# ============================================================
async def add_service(request, env, machine_id: int):
    """POST /api/machinery/:id/service"""
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    machine = await _owned(db, machine_id, user["id"])
    if not machine:
        return error_response("Machine not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)

    data = await parse_json(request)
    hours = to_float(data.get("hours_at_service"))
    if hours is None:
        hours = float(machine.get("current_hours") or 0.0)

    interval = to_float(machine.get("service_interval_h")) or 250.0
    next_due = mech.next_service_hours(hours, interval, 0.0)

    service_id = await db.insert("machinery_services", {
        "machinery_id": machine_id,
        "service_type": (data.get("service_type") or "service").strip()[:60],
        "done_at": data.get("done_at") or now_iso(),
        "hours_at_service": hours,
        "next_due_hours": next_due,
        "cost": to_float(data.get("cost")) or None,
        "notes": data.get("notes"),
    })

    await db.update("machinery", {"updated_at": now_iso()}, "id = ?", [machine_id])

    return success_response({
        "service_id": service_id,
        "hours_at_service": hours,
        "next_due_hours": next_due,
        "service": mech.service_status(machine.get("current_hours") or 0.0, interval, hours),
    }, message="Service recorded", status=HTTP.CREATED)


# ============================================================
# HIRE: browse, request, respond
# ============================================================
async def list_for_hire(request, env):
    """GET /api/machinery/hire — machines other farmers offer for hire."""
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    rows = await db.query(
        """
        SELECT m.id, m.name, m.kind, m.make, m.model, m.power_hp,
               m.hire_rate_per_ha, m.hourly_rate, m.location_lat, m.location_lon,
               f.full_name AS owner_name, f.county AS owner_county
        FROM machinery m
        JOIN farmers f ON m.owner_id = f.id
        WHERE m.for_hire = 1 AND m.active = 1 AND m.status = 'available'
          AND m.owner_id <> ?
        ORDER BY f.county, m.name
        """,
        [user["id"]],
    )
    return success_response(rows or [])


async def request_booking(request, env, machine_id: int):
    """POST /api/machinery/:id/booking"""
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    machine = await db.query_one(
        "SELECT * FROM machinery WHERE id = ? AND for_hire = 1 AND active = 1", [machine_id]
    )
    if not machine:
        return error_response("Machine is not offered for hire",
                              status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)
    if machine["owner_id"] == user["id"]:
        return error_response("You cannot book your own machine",
                              status=HTTP.BAD_REQUEST, code=ErrorCode.VALIDATION_ERROR)

    data = await parse_json(request)
    hectares = to_float(data.get("hectares"))
    quote = mech.estimate_cost(
        hectares=hectares,
        rate_per_ha=machine.get("hire_rate_per_ha"),
        hourly_rate=None,
    )

    booking_id = await db.insert("machinery_bookings", {
        "machinery_id": machine_id,
        "requester_id": user["id"],
        "plot_id": to_int(data.get("plot_id")) or None,
        "work_type": (data.get("work_type") or "field work").strip()[:60],
        "scheduled_for": data.get("scheduled_for"),
        "status": "requested",
        "hectares": hectares,
        "quoted_cost": quote.get("total"),
        "message": (data.get("message") or "")[:400],
    })

    await db.insert("notifications", {
        "farmer_id": machine["owner_id"],
        "type": "machinery",
        "title": "New machinery request",
        "message": f"{user.get('full_name', 'A farmer')} requested {machine['name']}",
    })

    return success_response({
        "booking_id": booking_id,
        "status": "requested",
        "quoted_cost": quote.get("total"),
        "quote_basis": quote.get("basis"),
    }, message="Request sent", status=HTTP.CREATED)


async def list_bookings(request, env):
    """GET /api/machinery/bookings — both sides of every booking."""
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    incoming = await db.query(
        """
        SELECT b.*, m.name AS machine_name, m.kind, f.full_name AS requester_name
        FROM machinery_bookings b
        JOIN machinery m ON b.machinery_id = m.id
        JOIN farmers f ON b.requester_id = f.id
        WHERE m.owner_id = ?
        ORDER BY CASE b.status WHEN 'requested' THEN 0 ELSE 1 END, b.id DESC
        LIMIT 50
        """,
        [user["id"]],
    )
    outgoing = await db.query(
        """
        SELECT b.*, m.name AS machine_name, m.kind, f.full_name AS owner_name
        FROM machinery_bookings b
        JOIN machinery m ON b.machinery_id = m.id
        JOIN farmers f ON m.owner_id = f.id
        WHERE b.requester_id = ?
        ORDER BY b.id DESC
        LIMIT 50
        """,
        [user["id"]],
    )
    return success_response({"incoming": incoming or [], "outgoing": outgoing or []})


async def respond_booking(request, env, booking_id: int):
    """POST /api/machinery/bookings/:id/respond  {action: accepted|declined|completed|cancelled}"""
    user, err = require_auth(request, env)
    if err:
        return err

    data = await parse_json(request)
    action = (data.get("action") or "").strip().lower()
    if action not in ("accepted", "declined", "completed", "cancelled"):
        return error_response("action must be accepted, declined, completed or cancelled",
                              status=HTTP.BAD_REQUEST, code=ErrorCode.VALIDATION_ERROR)

    db = DB(env)
    booking = await db.query_one(
        """SELECT b.*, m.owner_id FROM machinery_bookings b
           JOIN machinery m ON b.machinery_id = m.id WHERE b.id = ?""",
        [booking_id],
    )
    if not booking:
        return error_response("Booking not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)

    is_owner = booking["owner_id"] == user["id"]
    is_requester = booking["requester_id"] == user["id"]
    if not (is_owner or is_requester):
        return error_response("Not authorized", status=HTTP.FORBIDDEN, code=ErrorCode.FORBIDDEN)

    # Owners accept/decline/complete; requesters may only cancel.
    if action in ("accepted", "declined", "completed") and not is_owner:
        return error_response("Only the machine owner can do that",
                              status=HTTP.FORBIDDEN, code=ErrorCode.FORBIDDEN)
    if action == "cancelled" and not is_requester:
        return error_response("Only the requester can cancel",
                              status=HTTP.FORBIDDEN, code=ErrorCode.FORBIDDEN)

    current = booking.get("status") or "requested"
    if not mech.can_transition(current, action):
        return error_response(f"A booking that is {current} cannot become {action}",
                              status=HTTP.BAD_REQUEST, code=ErrorCode.VALIDATION_ERROR)

    await db.update("machinery_bookings", {"status": action, "updated_at": now_iso()},
                    "id = ?", [booking_id])

    # Keep the machine's own status honest.
    if action == "accepted":
        await db.update("machinery", {"status": "in_use", "updated_at": now_iso()},
                        "id = ?", [booking["machinery_id"]])
    elif action in ("completed", "cancelled", "declined"):
        open_count = await db.query_one(
            "SELECT COUNT(*) AS n FROM machinery_bookings WHERE machinery_id = ? AND status IN ('requested','accepted')",
            [booking["machinery_id"]],
        )
        if not open_count or not open_count.get("n"):
            await db.update("machinery", {"status": "available", "updated_at": now_iso()},
                            "id = ?", [booking["machinery_id"]])

    notify_to = booking["requester_id"] if is_owner else booking["owner_id"]
    await db.insert("notifications", {
        "farmer_id": notify_to,
        "type": "machinery",
        "title": f"Machinery request {action}",
        "message": f"Booking #{booking_id} was {action}",
    })

    return success_response({"id": booking_id, "status": action}, message=f"Booking {action}")


async def list_control_events(request, env, machine_id: int):
    """GET /api/machinery/:id/controls — simulation audit history only."""
    user, err = require_auth(request, env)
    if err:
        return err
    db = DB(env)
    if not await _owned(db, machine_id, user["id"]):
        return error_response("Machine not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)
    if not await check_tier(user["id"], env, Tier.PRO):
        return error_response("Tractor simulator requires Pro or Business",
                              status=HTTP.FORBIDDEN, code=ErrorCode.TIER_LIMIT_EXCEEDED)
    rows = await db.query(
        """SELECT id, mode, command, result, created_at FROM tractor_control_events
           WHERE machinery_id = ? AND owner_id = ? ORDER BY id DESC LIMIT 50""",
        [machine_id, user["id"]],
    )
    return success_response(rows or [])


async def simulate_control(request, env, machine_id: int):
    """Simulation-only tractor command adapter; never talks to a real machine."""
    user, err = require_auth(request, env)
    if err:
        return err
    db = DB(env)
    machine = await _owned(db, machine_id, user["id"])
    if not machine:
        return error_response("Machine not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)
    data = await parse_json(request)
    if data.get("mode") != "simulation":
        return error_response("Only simulation mode is available; live control is disabled",
                              status=HTTP.FORBIDDEN, code=ErrorCode.FORBIDDEN)
    if not await check_tier(user["id"], env, Tier.PRO):
        return error_response("Tractor simulator requires Pro or Business",
                              status=HTTP.FORBIDDEN, code=ErrorCode.TIER_LIMIT_EXCEEDED)
    command = str(data.get("command") or "").strip().lower()
    allowed = {"start", "pause", "stop", "emergency_stop"}
    if command not in allowed:
        return error_response("Unsupported tractor simulation command",
                              status=HTTP.BAD_REQUEST, code=ErrorCode.VALIDATION_ERROR)
    if data.get("confirmation") != "SIMULATE":
        return error_response("Type SIMULATE to confirm this non-hardware action",
                              status=HTTP.BAD_REQUEST, code=ErrorCode.VALIDATION_ERROR)
    recent = await db.query_one(
        """SELECT COUNT(*) AS n FROM tractor_control_events
           WHERE machinery_id = ? AND owner_id = ? AND created_at >= datetime('now', '-1 minute')""",
        [machine_id, user["id"]],
    )
    if int((recent or {}).get("n") or 0) >= 10:
        return error_response("Simulation command rate limit reached; try again in a minute",
                              status=HTTP.TOO_MANY_REQUESTS, code=ErrorCode.RATE_LIMITED)
    states = {
        "start": "running",
        "pause": "paused",
        "stop": "stopped",
        "emergency_stop": "emergency_stopped",
    }
    simulator = {
        "source": "internal_simulator",
        "state": states[command],
        "machine_name": machine.get("name"),
        "recorded_at": now_iso(),
        "hardware_dispatched": False,
    }
    result = json.dumps({
        "simulated": True,
        "hardware_dispatched": False,
        "state": states[command],
        "simulator": simulator,
        "notice": "Simulation only; no tractor or OEM controller was contacted.",
    })
    event_id = await db.insert("tractor_control_events", {
        "machinery_id": machine_id, "owner_id": user["id"], "mode": "simulation",
        "command": command, "confirmation": "SIMULATE", "result": result,
    })
    return success_response({
        "id": event_id, "mode": "simulation", "command": command,
        "simulated": True, "hardware_dispatched": False, "simulator": simulator,
        "notice": "Simulation only; no tractor or OEM controller was contacted.",
    }, message="Simulated command recorded", status=HTTP.CREATED)
