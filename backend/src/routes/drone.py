"""
Marcbantu Africa — drone mission routes.

These endpoints manage mission metadata and uploaded assets. Photogrammetry
and crop analysis remain external processing jobs; this API does not claim
that a mission has been processed.
"""
import json
import math
from datetime import datetime

from constants import ErrorCode, HTTP, Tier
from db import DB
from middleware import check_tier
from services import drone_service as drone
from utils import (
    error_response,
    get_query,
    now_iso,
    parse_json,
    require_auth,
    success_response,
    to_float,
    to_int,
)


def _file_url(file_key: str) -> str:
    return f"https://api.marcbantuafrica.com/files/{file_key}"


def _optional_float(data: dict, key: str):
    value = data.get(key)
    return None if value in (None, "") else to_float(value, None)


async def _owned_mission(db: DB, mission_id: int, owner_id: int):
    return await db.query_one(
        """SELECT m.*, f.name AS farm_name, p.name AS plot_name
           FROM drone_missions m
           JOIN farms f ON f.id = m.farm_id
           LEFT JOIN plots p ON p.id = m.plot_id
           WHERE m.id = ? AND m.owner_id = ?""",
        [mission_id, owner_id],
    )


async def _mission_with_assets(db: DB, mission: dict) -> dict:
    assets = await db.query(
        """SELECT id, mission_id, kind, file_key, file_size, mime, meta_json, created_at
           FROM drone_assets WHERE mission_id = ? ORDER BY created_at, id""",
        [mission["id"]],
    )
    assets = assets or []
    for asset in assets:
        asset["url"] = _file_url(asset["file_key"])
        asset["rgb_analysis"] = drone.asset_rgb_analysis(asset)

    out = drone.summarise(mission, assets)
    ready, reasons = drone.check_ready(
        out.get("photo_count"), out.get("overlap_pct")
    )
    out["readiness"] = {"ready": ready, "reasons": reasons}
    out["planning"] = drone.planning_brief(out)
    out["assets"] = assets
    return out


async def list_missions(request, env):
    """GET /api/drone/missions — list the caller's missions."""
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    requested_farm_id = get_query(request, "farm_id")
    farm_id = to_int(requested_farm_id)
    if requested_farm_id and farm_id <= 0:
        return error_response("farm_id must be a positive integer", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.VALIDATION_ERROR)
    params = [user["id"]]
    where = ["m.owner_id = ?"]
    if farm_id:
        farm = await db.query_one(
            "SELECT id FROM farms WHERE id = ? AND farmer_id = ?",
            [farm_id, user["id"]],
        )
        if not farm:
            return error_response("Farm not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)
        where.append("m.farm_id = ?")
        params.append(farm_id)

    where_sql = " AND ".join(where)
    missions = await db.query(
        f"""SELECT m.*, f.name AS farm_name, p.name AS plot_name
            FROM drone_missions m
            JOIN farms f ON f.id = m.farm_id
            LEFT JOIN plots p ON p.id = m.plot_id
            WHERE {where_sql}
            ORDER BY COALESCE(m.flown_at, m.created_at) DESC, m.id DESC""",
        params,
    )
    return success_response([
        await _mission_with_assets(db, mission) for mission in (missions or [])
    ])


async def create_mission(request, env):
    """POST /api/drone/missions."""
    user, err = require_auth(request, env)
    if err:
        return err

    data = await parse_json(request)
    farm_id = to_int(data.get("farm_id"))
    name = str(data.get("name") or "").strip()
    if not farm_id or not name:
        return error_response(
            "farm_id and name are required",
            status=HTTP.BAD_REQUEST,
            code=ErrorCode.MISSING_FIELD,
        )

    db = DB(env)
    farm = await db.query_one(
        "SELECT id FROM farms WHERE id = ? AND farmer_id = ?",
        [farm_id, user["id"]],
    )
    if not farm:
        return error_response("Farm not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)

    plot_id = to_int(data.get("plot_id")) or None
    if plot_id:
        plot = await db.query_one(
            """SELECT p.id FROM plots p JOIN farms f ON f.id = p.farm_id
               WHERE p.id = ? AND p.farm_id = ? AND f.farmer_id = ?""",
            [plot_id, farm_id, user["id"]],
        )
        if not plot:
            return error_response("Plot not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)

    area_ha = _optional_float(data, "area_ha")
    altitude_m = _optional_float(data, "altitude_m")
    overlap_pct = _optional_float(data, "overlap_pct")
    for key, value in (
        ("area_ha", area_ha),
        ("altitude_m", altitude_m),
        ("overlap_pct", overlap_pct),
    ):
        if data.get(key) not in (None, "") and value is None:
            return error_response(f"{key} must be a number", status=HTTP.BAD_REQUEST,
                                  code=ErrorCode.VALIDATION_ERROR)
    if area_ha is not None and area_ha <= 0:
        return error_response("area_ha must be greater than zero", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.VALIDATION_ERROR)
    if altitude_m is not None and altitude_m <= 0:
        return error_response("altitude_m must be greater than zero", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.VALIDATION_ERROR)
    if overlap_pct is not None and not 0 <= overlap_pct <= 100:
        return error_response("overlap_pct must be between 0 and 100", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.VALIDATION_ERROR)

    platform = str(data.get("platform") or "manual").strip().lower()
    if platform not in drone.PLATFORMS:
        return error_response("platform must be manual, dji, or mavlink",
                              status=HTTP.BAD_REQUEST, code=ErrorCode.VALIDATION_ERROR)

    mission_id = await db.insert("drone_missions", {
        "owner_id": user["id"],
        "farm_id": farm_id,
        "plot_id": plot_id,
        "name": name[:120],
        "flown_at": data.get("flown_at") or None,
        "pilot": str(data.get("pilot") or "")[:120] or None,
        "area_ha": area_ha,
        "photo_count": 0,
        "status": "uploading",
        "altitude_m": altitude_m,
        "gsd_cm": drone.gsd_from_altitude(altitude_m) if altitude_m else None,
        "overlap_pct": overlap_pct,
        "platform": platform,
        "notes": str(data.get("notes") or "")[:2000] or None,
        "updated_at": now_iso(),
    })
    mission = await _owned_mission(db, mission_id, user["id"])
    return success_response(
        await _mission_with_assets(db, mission),
        message="Drone mission created",
        status=HTTP.CREATED,
    )


async def get_mission(request, env, mission_id: int):
    """GET /api/drone/missions/:id."""
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    mission = await _owned_mission(db, mission_id, user["id"])
    if not mission:
        return error_response("Mission not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)
    return success_response(await _mission_with_assets(db, mission))


async def add_asset(request, env, mission_id: int):
    """POST /api/drone/missions/:id/assets — associate an owned upload."""
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    mission = await _owned_mission(db, mission_id, user["id"])
    if not mission:
        return error_response("Mission not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)

    data = await parse_json(request)
    upload_id = to_int(data.get("upload_id"))
    kind = str(data.get("kind") or "photo").strip().lower()
    if not upload_id:
        return error_response("upload_id is required", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.MISSING_FIELD)
    if kind != drone.PHOTO_KIND and kind not in drone.PRODUCT_KINDS:
        return error_response("Unsupported drone asset kind", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.VALIDATION_ERROR)

    upload = await db.query_one(
        """SELECT id, file_key, file_size, mime_type, farm_id
           FROM uploads WHERE id = ? AND farmer_id = ?""",
        [upload_id, user["id"]],
    )
    if not upload:
        return error_response("Upload not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)
    upload_farm_id = to_int(upload.get("farm_id"))
    if upload_farm_id and upload_farm_id != to_int(mission.get("farm_id")):
        return error_response("Upload belongs to a different farm", status=HTTP.FORBIDDEN,
                              code=ErrorCode.FORBIDDEN)
    mime = upload.get("mime_type") or "application/octet-stream"
    if kind == drone.PHOTO_KIND and not mime.lower().startswith("image/"):
        return error_response("Mission photos must be image files", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.VALIDATION_ERROR)

    duplicate = await db.query_one(
        "SELECT id FROM drone_assets WHERE mission_id = ? AND file_key = ?",
        [mission_id, upload["file_key"]],
    )
    if duplicate:
        return error_response("This file is already attached to the mission",
                              status=HTTP.CONFLICT, code=ErrorCode.CONFLICT)

    rgb_analysis = data.get("rgb_analysis")
    if rgb_analysis is not None:
        try:
            rgb_analysis = drone.validate_rgb_analysis(rgb_analysis)
        except ValueError as exc:
            return error_response(str(exc), status=HTTP.BAD_REQUEST,
                                  code=ErrorCode.VALIDATION_ERROR)
        if kind != drone.PHOTO_KIND:
            return error_response("RGB analysis may only be attached to a photo",
                                  status=HTTP.BAD_REQUEST, code=ErrorCode.VALIDATION_ERROR)

    await db.insert("drone_assets", {
        "mission_id": mission_id,
        "kind": kind,
        "file_key": upload["file_key"],
        "file_size": upload.get("file_size"),
        "mime": mime,
        "meta_json": json.dumps({
            "upload_id": upload_id,
            **({"rgb_analysis": rgb_analysis} if rgb_analysis else {}),
        }),
    })
    photo_count = await db.query_one(
        "SELECT COUNT(*) AS n FROM drone_assets WHERE mission_id = ? AND kind = ?",
        [mission_id, drone.PHOTO_KIND],
    )
    count = int((photo_count or {}).get("n") or 0)
    updates = {"photo_count": count, "updated_at": now_iso()}
    is_ready, _ = drone.check_ready(count, mission.get("overlap_pct"))
    if mission.get("status") == "uploading" and is_ready:
        updates["status"] = "ready"
    await db.update("drone_missions", updates, "id = ?", [mission_id])

    updated = await _owned_mission(db, mission_id, user["id"])
    return success_response(
        await _mission_with_assets(db, updated),
        message="Drone asset attached",
        status=HTTP.CREATED,
    )


async def list_telemetry(request, env, mission_id: int):
    """GET /api/drone/missions/:id/telemetry — read-only flight observations."""
    user, err = require_auth(request, env)
    if err:
        return err
    db = DB(env)
    mission = await _owned_mission(db, mission_id, user["id"])
    if not mission:
        return error_response("Mission not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)
    if not await check_tier(user["id"], env, Tier.PRO):
        return error_response("Drone simulator and telemetry require Pro or Business",
                              status=HTTP.FORBIDDEN, code=ErrorCode.TIER_LIMIT_EXCEEDED)
    rows = await db.query(
        """SELECT id, source, recorded_at, latitude, longitude, altitude_m,
                  speed_mps, battery_pct, flight_state
           FROM drone_telemetry WHERE mission_id = ? AND owner_id = ?
           ORDER BY recorded_at DESC, id DESC LIMIT 100""",
        [mission_id, user["id"]],
    )
    return success_response(rows or [])


async def add_telemetry(request, env, mission_id: int):
    """POST /api/drone/missions/:id/telemetry — record a read-only observation."""
    user, err = require_auth(request, env)
    if err:
        return err
    db = DB(env)
    mission = await _owned_mission(db, mission_id, user["id"])
    if not mission:
        return error_response("Mission not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)
    if not await check_tier(user["id"], env, Tier.PRO):
        return error_response("Drone simulator and telemetry require Pro or Business",
                              status=HTTP.FORBIDDEN, code=ErrorCode.TIER_LIMIT_EXCEEDED)

    data = await parse_json(request)
    source = str(data.get("source") or "manual").strip().lower()
    if source not in {"manual", "dji_log_import", "mavlink_log_import"}:
        return error_response("Unsupported telemetry source", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.VALIDATION_ERROR)
    recorded_at = str(data.get("recorded_at") or now_iso()).strip()
    if not recorded_at or len(recorded_at) > 40:
        return error_response("recorded_at must be an ISO timestamp", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.VALIDATION_ERROR)
    try:
        datetime.fromisoformat(recorded_at.replace("Z", "+00:00"))
    except ValueError:
        return error_response("recorded_at must be an ISO timestamp", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.VALIDATION_ERROR)

    values = {}
    ranges = {
        "latitude": (-90, 90), "longitude": (-180, 180),
        "altitude_m": (-1000, 100000), "speed_mps": (0, 500),
        "battery_pct": (0, 100),
    }
    for key, (minimum, maximum) in ranges.items():
        raw = data.get(key)
        if raw in (None, ""):
            values[key] = None
            continue
        number = to_float(raw, None)
        if number is None or not math.isfinite(number) or not minimum <= number <= maximum:
            return error_response(f"{key} is outside the supported range",
                                  status=HTTP.BAD_REQUEST, code=ErrorCode.VALIDATION_ERROR)
        values[key] = number
    if (values["latitude"] is None) != (values["longitude"] is None):
        return error_response("latitude and longitude must be provided together",
                              status=HTTP.BAD_REQUEST, code=ErrorCode.VALIDATION_ERROR)
    recent = await db.query_one(
        """SELECT COUNT(*) AS n FROM drone_telemetry
           WHERE mission_id = ? AND owner_id = ? AND created_at >= datetime('now', '-1 minute')""",
        [mission_id, user["id"]],
    )
    if int((recent or {}).get("n") or 0) >= 30:
        return error_response("Telemetry rate limit reached; try again in a minute",
                              status=HTTP.TOO_MANY_REQUESTS, code=ErrorCode.RATE_LIMITED)
    state = str(data.get("flight_state") or "unknown").strip().lower()
    if len(state) > 40:
        return error_response("flight_state is too long", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.VALIDATION_ERROR)
    telemetry_id = await db.insert("drone_telemetry", {
        "mission_id": mission_id, "owner_id": user["id"], "source": source,
        "recorded_at": recorded_at, **values, "flight_state": state,
    })
    return success_response({
        "id": telemetry_id, "mission_id": mission_id, "source": source,
        "recorded_at": recorded_at, **values, "flight_state": state,
    }, message="Telemetry sample recorded (read-only)", status=HTTP.CREATED)


async def list_control_events(request, env, mission_id: int):
    user, err = require_auth(request, env)
    if err:
        return err
    db = DB(env)
    if not await _owned_mission(db, mission_id, user["id"]):
        return error_response("Mission not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)
    if not await check_tier(user["id"], env, Tier.PRO):
        return error_response("Drone simulator and telemetry require Pro or Business",
                              status=HTTP.FORBIDDEN, code=ErrorCode.TIER_LIMIT_EXCEEDED)
    rows = await db.query(
        """SELECT id, mode, command, result, created_at FROM drone_control_events
           WHERE mission_id = ? AND owner_id = ? ORDER BY id DESC LIMIT 50""",
        [mission_id, user["id"]],
    )
    return success_response(rows or [])


async def simulate_control(request, env, mission_id: int):
    """Simulation-only control adapter. This function never dispatches hardware commands."""
    user, err = require_auth(request, env)
    if err:
        return err
    db = DB(env)
    if not await _owned_mission(db, mission_id, user["id"]):
        return error_response("Mission not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)
    data = await parse_json(request)
    if data.get("mode") != "simulation":
        return error_response("Only simulation mode is available; live control is disabled",
                              status=HTTP.FORBIDDEN, code=ErrorCode.FORBIDDEN)
    if not await check_tier(user["id"], env, Tier.PRO):
        return error_response("Drone simulator and telemetry require Pro or Business",
                              status=HTTP.FORBIDDEN, code=ErrorCode.TIER_LIMIT_EXCEEDED)
    command = str(data.get("command") or "").strip().lower()
    if command not in drone.SIMULATED_DRONE_COMMANDS:
        return error_response("Unsupported simulation command", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.VALIDATION_ERROR)
    if data.get("confirmation") != "SIMULATE":
        return error_response("Type SIMULATE to confirm this non-hardware action",
                              status=HTTP.BAD_REQUEST, code=ErrorCode.VALIDATION_ERROR)
    recent = await db.query_one(
        """SELECT COUNT(*) AS n FROM drone_control_events
           WHERE mission_id = ? AND owner_id = ? AND created_at >= datetime('now', '-1 minute')""",
        [mission_id, user["id"]],
    )
    if int((recent or {}).get("n") or 0) >= 10:
        return error_response("Simulation command rate limit reached; try again in a minute",
                              status=HTTP.TOO_MANY_REQUESTS, code=ErrorCode.RATE_LIMITED)
    states = {
        "hold": "holding",
        "resume": "in_flight",
        "return_to_home": "returning_home",
        "land": "landed",
        "emergency_stop": "emergency_stopped",
    }
    recorded_at = now_iso()
    simulator = {
        "source": "internal_simulator",
        "state": states[command],
        "recorded_at": recorded_at,
        "hardware_dispatched": False,
    }
    result = json.dumps({
        "simulated": True,
        "hardware_dispatched": False,
        "state": states[command],
        "simulator": simulator,
        "notice": "Simulation only; no drone or flight controller was contacted.",
    })
    event_id = await db.insert("drone_control_events", {
        "mission_id": mission_id, "owner_id": user["id"], "mode": "simulation",
        "command": command, "confirmation": "SIMULATE", "result": result,
    })
    return success_response({
        "id": event_id, "mode": "simulation", "command": command,
        "simulated": True, "hardware_dispatched": False, "simulator": simulator,
        "notice": "Simulation only; no drone or flight controller was contacted.",
    }, message="Simulated command recorded", status=HTTP.CREATED)
