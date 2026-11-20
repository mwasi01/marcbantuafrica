"""
Marcbantu Africa — drone mission routes.

These endpoints manage mission metadata and uploaded assets. Photogrammetry
and crop analysis remain external processing jobs; this API does not claim
that a mission has been processed.
"""
import json

from constants import ErrorCode, HTTP
from db import DB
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

    out = drone.summarise(mission, assets)
    ready, reasons = drone.check_ready(
        out.get("photo_count"), out.get("overlap_pct")
    )
    out["readiness"] = {"ready": ready, "reasons": reasons}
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

    await db.insert("drone_assets", {
        "mission_id": mission_id,
        "kind": kind,
        "file_key": upload["file_key"],
        "file_size": upload.get("file_size"),
        "mime": mime,
        "meta_json": json.dumps({"upload_id": upload_id}),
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
