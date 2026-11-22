"""
Marcbantu Africa - Drone mission routes.
List and create drone missions for a farm. Ownership enforced via farm check.
"""
from utils import (
    success_response, error_response, parse_json, require_auth,
    now_iso, to_int, log_event, get_query,
)
from constants import HTTP, ErrorCode
from db import DB
import uuid as _uuid
import json as _json


async def _own_farm(db: DB, farm_id: int, farmer_id: int) -> bool:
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
    farm_id = get_query(request, "farm_id")

    if farm_id:
        farm_id = to_int(farm_id)
        if not farm_id or not await _own_farm(db, farm_id, user["id"]):
            return error_response("Farm not found", status=HTTP.NOT_FOUND,
                                  code=ErrorCode.NOT_FOUND)
        rows = await db.query(
            "SELECT * FROM drone_missions WHERE farm_id = ? ORDER BY created_at DESC",
            [farm_id]
        )
    else:
        rows = await db.query(
            """SELECT dm.* FROM drone_missions dm
               JOIN farms f ON f.id = dm.farm_id
               WHERE f.farmer_id = ?
               ORDER BY dm.created_at DESC""",
            [user["id"]]
        )

    return success_response(rows)


async def create_mission(request, env):
    """POST /api/drone/missions"""
    user, err = require_auth(request, env)
    if err:
        return err

    body, perr = parse_json(request)
    if perr:
        return perr

    farm_id = to_int(body.get("farm_id"))
    name = (body.get("name") or "").strip()
    if not farm_id or not name:
        return error_response("farm_id and name are required",
                              status=HTTP.BAD_REQUEST,
                              code=ErrorCode.BAD_REQUEST)

    db = DB(env)
    if not await _own_farm(db, farm_id, user["id"]):
        return error_response("Farm not found", status=HTTP.NOT_FOUND,
                              code=ErrorCode.NOT_FOUND)

    mission_id = str(_uuid.uuid4())
    waypoints = body.get("waypoints") or []
    if not isinstance(waypoints, str):
        waypoints = _json.dumps(waypoints)
    now = now_iso()

    await db.execute(
        """INSERT INTO drone_missions
           (id, farm_id, name, waypoints, status, created_at, updated_at)
           VALUES (?, ?, ?, ?, ?, ?, ?)""",
        [mission_id, farm_id, name, waypoints,
         body.get("status") or "planned", now, now]
    )

    created = await db.query_one(
        "SELECT * FROM drone_missions WHERE id = ?", [mission_id]
    )
    return success_response(created, status=HTTP.CREATED)