"""
Marcbantu Africa - Drone mission routes.
Matches the real drone_missions schema and the Android client's field names.
"""
from utils import (
    success_response, error_response, parse_json, require_auth,
    now_iso, to_int, get_query, log_event,
)
from constants import HTTP, ErrorCode
from db import DB


async def _owns_farm(db, farm_id, farmer_id):
    row = await db.query_one(
        "SELECT id FROM farms WHERE id = ? AND farmer_id = ?",
        [farm_id, farmer_id]
    )
    return row is not None


async def list_missions(request, env):
    """GET /api/drone/missions[?farm_id=N]"""
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    farm_id_raw = get_query(request, "farm_id")

    if farm_id_raw:
        farm_id = to_int(farm_id_raw)
        if not farm_id:
            return error_response("Invalid farm_id", status=HTTP.BAD_REQUEST,
                                  code=ErrorCode.VALIDATION_ERROR)
        rows = await db.query(
            "SELECT * FROM drone_missions WHERE owner_id = ? AND farm_id = ? "
            "ORDER BY created_at DESC",
            [user["id"], farm_id]
        )
    else:
        rows = await db.query(
            "SELECT * FROM drone_missions WHERE owner_id = ? "
            "ORDER BY created_at DESC",
            [user["id"]]
        )

    return success_response(rows)


async def create_mission(request, env):
    """POST /api/drone/missions
    Body: {farm_id?, plot_id?, name, area_ha?, altitude_m?, overlap_pct?, notes?, platform?}
    """
    user, err = require_auth(request, env)
    if err:
        return err

    data = await parse_json(request)

    name = (data.get("name") or "").strip()
    if not name:
        return error_response("name is required", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.VALIDATION_ERROR)

    db = DB(env)

    farm_id = to_int(data.get("farm_id")) or None
    if farm_id and not await _owns_farm(db, farm_id, user["id"]):
        return error_response("Farm not found", status=HTTP.NOT_FOUND,
                              code=ErrorCode.NOT_FOUND)

    # Only columns that exist in drone_missions. platform is not a column
    # (if the client sends it, note it in notes so nothing is lost).
    notes = data.get("notes")
    platform = data.get("platform")
    if platform and not notes:
        notes = f"platform: {platform}"

    row = {
        "owner_id": user["id"],
        "farm_id": farm_id,
        "plot_id": to_int(data.get("plot_id")) or None,
        "name": name,
        "area_ha": data.get("area_ha"),
        "altitude_m": data.get("altitude_m"),
        "overlap_pct": data.get("overlap_pct"),
        "notes": notes,
        "photo_count": 0,
        "status": "uploading",
        "created_at": now_iso(),
        "updated_at": now_iso(),
    }

    mission_id = await db.insert("drone_missions", row)
    if not mission_id:
        return error_response("Failed to create mission",
                              status=HTTP.INTERNAL_ERROR,
                              code=ErrorCode.INTERNAL_ERROR)

    mission = await db.query_one(
        "SELECT * FROM drone_missions WHERE id = ?", [mission_id]
    )

    log_event("drone_mission_created",
              {"mission_id": mission_id, "farmer_id": user["id"]})

    return success_response(mission, message="Mission created successfully",
                            status=HTTP.CREATED)