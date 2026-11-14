"""
Marcbantu Africa — Voice Call signaling routes.
Uses D1 as the signaling channel (polling-based).
Media flows peer-to-peer via WebRTC.
"""
from utils import (
    success_response, error_response, parse_json, require_auth,
    now_iso, to_int, log_event, require_fields, _sp,
)
from constants import HTTP, ErrorCode
from db import DB


# ============================================================
# INITIATE CALL
# ============================================================
async def initiate_call(request, env):
    """POST /api/calls
    Body: {callee_id}
    Returns: {call_id, callee}
    """
    user, err = require_auth(request, env)
    if err:
        return err

    data = await parse_json(request)
    err_msg = require_fields(data, ['callee_id'])
    if err_msg:
        return error_response(err_msg, status=HTTP.BAD_REQUEST, code=ErrorCode.MISSING_FIELD)

    callee_id = to_int(data['callee_id'])
    if callee_id == user['id']:
        return error_response("Cannot call yourself",
                             status=HTTP.BAD_REQUEST, code=ErrorCode.VALIDATION_ERROR)

    db = DB(env)

    callee = await db.query_one(
        "SELECT id, full_name, county, location FROM farmers WHERE id = ?",
        [callee_id]
    )
    if not callee:
        return error_response("Farmer not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)

    # Kill any existing ringing call between these two (idempotency)
    await db.execute("""
        UPDATE calls SET status='failed', ended_at=?, end_reason='superseded'
        WHERE (caller_id=? AND callee_id=?) AND status='ringing'
    """, [now_iso(), user['id'], callee_id])

    # Create new call
    call_type = data.get('call_type', 'voice')
    call_id = await db.insert('calls', {
        'caller_id': user['id'],
        'callee_id': callee_id,
        'status': 'ringing',
        'call_type': call_type,
    })

    # Notify callee (so they see a bell badge if not on messages page)
    await db.insert('notifications', {
        'farmer_id': callee_id,
        'type': 'message',
        'title': 'Incoming call',
        'message': f"{user.get('full_name', 'Someone')} is calling you",
        'action_url': f'/messages.html?call={call_id}',
        'priority': 'high',
    })

    log_event("call_initiated", {"call_id": call_id, "caller": user['id'], "callee": callee_id})

    caller = await db.query_one(
        "SELECT id, full_name, county, location FROM farmers WHERE id = ?",
        [user['id']]
    )

    return success_response({
        'call_id': call_id,
        'caller': caller,
        'callee': callee,
    }, message="Call initiated", status=HTTP.CREATED)


# ============================================================
# GET CALL STATE (polled by both sides)
# ============================================================
async def get_call(request, env, call_id: int):
    """GET /api/calls/:id
    Returns the current state of the call, including SDP and ICE.
    """
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    call = await db.query_one("SELECT * FROM calls WHERE id = ?", [call_id])
    if not call:
        return error_response("Call not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)

    if call['caller_id'] != user['id'] and call['callee_id'] != user['id']:
        return error_response("Not authorized", status=HTTP.FORBIDDEN, code=ErrorCode.FORBIDDEN)

    # Auto-expire ringing calls after 45 seconds
    if call['status'] == 'ringing':
        try:
            from datetime import datetime, timezone
            started = datetime.fromisoformat(call['started_at'].replace('Z', '+00:00'))
            now = datetime.now(timezone.utc)
            elapsed = (now - started.replace(tzinfo=timezone.utc)).total_seconds()
            if elapsed > 45:
                await db.update('calls', {
                    'status': 'missed',
                    'ended_at': now_iso(),
                    'end_reason': 'timeout',
                }, 'id = ?', [call_id])
                call['status'] = 'missed'
        except Exception:
            pass

    return success_response(call)


# ============================================================
# SET OFFER (caller → server)
# ============================================================
async def set_offer(request, env, call_id: int):
    """POST /api/calls/:id/offer
    Body: {sdp}
    """
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    call = await db.query_one("SELECT * FROM calls WHERE id = ?", [call_id])
    if not call or call['caller_id'] != user['id']:
        return error_response("Not authorized", status=HTTP.FORBIDDEN, code=ErrorCode.FORBIDDEN)

    data = await parse_json(request)
    err_msg = require_fields(data, ['sdp'])
    if err_msg:
        return error_response(err_msg, status=HTTP.BAD_REQUEST, code=ErrorCode.MISSING_FIELD)

    await db.update('calls', {'offer': str(data['sdp'])}, 'id = ?', [call_id])
    return success_response({'ok': True})


# ============================================================
# SET ANSWER (callee → server)
# ============================================================
async def set_answer(request, env, call_id: int):
    """POST /api/calls/:id/answer
    Body: {sdp}
    """
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    call = await db.query_one("SELECT * FROM calls WHERE id = ?", [call_id])
    if not call or call['callee_id'] != user['id']:
        return error_response("Not authorized", status=HTTP.FORBIDDEN, code=ErrorCode.FORBIDDEN)

    data = await parse_json(request)
    err_msg = require_fields(data, ['sdp'])
    if err_msg:
        return error_response(err_msg, status=HTTP.BAD_REQUEST, code=ErrorCode.MISSING_FIELD)

    await db.update('calls', {
        'answer': str(data['sdp']),
        'status': 'accepted',
        'accepted_at': now_iso(),
    }, 'id = ?', [call_id])

    log_event("call_answered", {"call_id": call_id})
    return success_response({'ok': True})


# ============================================================
# EXCHANGE ICE CANDIDATES
# ============================================================
async def set_ice(request, env, call_id: int):
    """POST /api/calls/:id/ice
    Body: {candidate} — single ICE candidate from this side
    Server appends to the appropriate array.
    """
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    call = await db.query_one("SELECT * FROM calls WHERE id = ?", [call_id])
    if not call:
        return error_response("Call not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)

    is_caller = call['caller_id'] == user['id']
    is_callee = call['callee_id'] == user['id']
    if not (is_caller or is_callee):
        return error_response("Not authorized", status=HTTP.FORBIDDEN, code=ErrorCode.FORBIDDEN)

    data = await parse_json(request)
    if 'candidate' not in data:
        return error_response("candidate required", status=HTTP.BAD_REQUEST, code=ErrorCode.MISSING_FIELD)

    import json
    field = 'caller_candidates' if is_caller else 'callee_candidates'
    existing = call.get(field)
    arr = []
    if existing:
        try: arr = json.loads(existing)
        except Exception: arr = []
    arr.append(data['candidate'])

    await db.update('calls', {field: json.dumps(arr)}, 'id = ?', [call_id])
    return success_response({'count': len(arr)})


# ============================================================
# ACCEPT / REJECT (callee only)
# ============================================================
async def accept_call(request, env, call_id: int):
    """POST /api/calls/:id/accept — callee accepts (before SDP answer)"""
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    call = await db.query_one("SELECT * FROM calls WHERE id = ?", [call_id])
    if not call or call['callee_id'] != user['id']:
        return error_response("Not authorized", status=HTTP.FORBIDDEN, code=ErrorCode.FORBIDDEN)

    if call['status'] not in ('ringing', 'accepted'):
        return error_response("Call is not ringing", status=HTTP.BAD_REQUEST, code=ErrorCode.VALIDATION_ERROR)

    await db.update('calls', {
        'status': 'accepted',
        'accepted_at': now_iso(),
    }, 'id = ?', [call_id])

    log_event("call_accepted", {"call_id": call_id})
    return success_response({'ok': True})


async def reject_call(request, env, call_id: int):
    """POST /api/calls/:id/reject"""
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    call = await db.query_one("SELECT * FROM calls WHERE id = ?", [call_id])
    if not call or call['callee_id'] != user['id']:
        return error_response("Not authorized", status=HTTP.FORBIDDEN, code=ErrorCode.FORBIDDEN)

    await db.update('calls', {
        'status': 'rejected',
        'ended_at': now_iso(),
        'end_reason': 'rejected',
    }, 'id = ?', [call_id])

    log_event("call_rejected", {"call_id": call_id})
    return success_response({'ok': True})


# ============================================================
# END CALL
# ============================================================
async def end_call(request, env, call_id: int):
    """POST /api/calls/:id/end"""
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    call = await db.query_one("SELECT * FROM calls WHERE id = ?", [call_id])
    if not call:
        return error_response("Call not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)
    if call['caller_id'] != user['id'] and call['callee_id'] != user['id']:
        return error_response("Not authorized", status=HTTP.FORBIDDEN, code=ErrorCode.FORBIDDEN)

    # Calculate duration
    duration = None
    if call.get('accepted_at'):
        try:
            from datetime import datetime, timezone
            acc = datetime.fromisoformat(call['accepted_at'].replace('Z', '+00:00'))
            now = datetime.now(timezone.utc)
            duration = int((now - acc.replace(tzinfo=timezone.utc)).total_seconds())
        except Exception:
            pass

    reason = 'caller_hangup' if call['caller_id'] == user['id'] else 'callee_hangup'

    await db.update('calls', {
        'status': 'ended',
        'ended_at': now_iso(),
        'duration_seconds': duration,
        'end_reason': reason,
    }, 'id = ?', [call_id])

    log_event("call_ended", {"call_id": call_id, "duration": duration})
    return success_response({'ok': True, 'duration': duration})


# ============================================================
# POLL FOR INCOMING (callee polls this)
# ============================================================
async def poll_incoming(request, env):
    """GET /api/calls/incoming
    Returns the most recent ringing call for the current user, if any.
    """
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    call = await db.query_one("""
        SELECT c.*, f.full_name as caller_name, f.county as caller_county, f.location as caller_location
        FROM calls c
        JOIN farmers f ON c.caller_id = f.id
        WHERE c.callee_id = ? AND c.status = 'ringing'
        ORDER BY c.id DESC
        LIMIT 1
    """, [user['id']])

    if not call:
        return success_response({'call': None})

    # Auto-expire after 45 seconds
    try:
        from datetime import datetime, timezone
        started = datetime.fromisoformat(call['started_at'].replace('Z', '+00:00'))
        now = datetime.now(timezone.utc)
        elapsed = (now - started.replace(tzinfo=timezone.utc)).total_seconds()
        if elapsed > 45:
            await db.update('calls', {
                'status': 'missed',
                'ended_at': now_iso(),
                'end_reason': 'timeout',
            }, 'id = ?', [call['id']])
            return success_response({'call': None})
    except Exception:
        pass

    return success_response({'call': call})


# ============================================================
# CALL HISTORY
# ============================================================
async def list_calls(request, env):
    """GET /api/calls?limit=50"""
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    url = _sp(request)
    limit = min(to_int(url.search_params.get('limit', 50), 50), 100)

    calls = await db.query("""
        SELECT c.*,
               caller.full_name as caller_name,
               callee.full_name as callee_name
        FROM calls c
        JOIN farmers caller ON c.caller_id = caller.id
        JOIN farmers callee ON c.callee_id = callee.id
        WHERE c.caller_id = ? OR c.callee_id = ?
        ORDER BY c.id DESC
        LIMIT ?
    """, [user['id'], user['id'], limit])

    return success_response(calls)


# ============================================================
# TURN CREDENTIALS — proxies Cloudflare Realtime TURN
# ============================================================
async def turn_status(request, env):
    """GET /api/calls/turn-status — is TURN configured? Never leaks secrets."""
    user, err = require_auth(request, env)
    if err:
        return err

    token_id = getattr(env, "TURN_TOKEN_ID", None)
    api_token = getattr(env, "TURN_TOKEN_API_TOKEN", None)
    configured = bool(token_id and api_token)
    return success_response({
        "configured": configured,
        "key_id_hint": (str(token_id)[:8] + "…") if token_id else None,
        "has_api_token": bool(api_token),
        "note": "STUN only until TURN_TOKEN_ID and TURN_TOKEN_API_TOKEN are both set",
    })


async def turn_credentials(request, env):
    """GET /api/calls/turn-credentials
    Returns fresh short-lived ICE servers for the client to use.
    """
    user, err = require_auth(request, env)
    if err:
        return err

    token_id = getattr(env, "TURN_TOKEN_ID", None)
    api_token = getattr(env, "TURN_TOKEN_API_TOKEN", None)

    if not token_id or not api_token:
        # Graceful fallback: return Google STUN only
        return success_response({
            "iceServers": [
                {"urls": ["stun:stun.l.google.com:19302", "stun:stun1.l.google.com:19302"]}
            ],
            "source": "stun-fallback",
        })

    try:
        from js import fetch as js_fetch, Object, Headers
        import json as _json

        url = f"https://rtc.live.cloudflare.com/v1/turn/keys/{token_id}/credentials/generate-ice-servers"
        headers = Headers.new()
        headers.set("Authorization", f"Bearer {api_token}")
        headers.set("Content-Type", "application/json")
        init = Object.new()
        init.method = "POST"
        init.headers = headers
        init.body = _json.dumps({"ttl": 86400})

        resp = await js_fetch(url, init)
        data = await resp.json()
        data = data.to_py() if hasattr(data, "to_py") else data
        ice_servers = (data or {}).get("iceServers") or []
        if not ice_servers:
            raise RuntimeError("no iceServers in response")

        return success_response({
            "iceServers": ice_servers,
            "source": "cloudflare-turn",
        })
    except Exception as e:
        log_event("turn_credentials_error", {"error": str(e)})
        # Fall back to STUN so calls still try
        return success_response({
            "iceServers": [
                {"urls": ["stun:stun.l.google.com:19302", "stun:stun1.l.google.com:19302"]}
            ],
            "source": "stun-fallback-after-error",
            "error": str(e),
        })
