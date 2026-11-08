"""
Marcbantu Africa — BantuTube (video platform) routes.
"""
import json
import traceback
from typing import Optional

from utils import (
    success_response, error_response, parse_json, require_auth,
    get_auth_user, now_iso, to_int, log_event, require_fields,
    paginated_response, _sp,
)
from constants import HTTP, ErrorCode
from db import DB


async def moderate_text(env, text: str) -> dict:
    if not text or not text.strip():
        return {"flagged": False, "score": 0.0, "raw": None}
    try:
        resp = await env.AI.run(
            "@cf/meta/llama-guard-3-8b",
            {"messages": [{"role": "user", "content": text[:4000]}]},
        )
        verdict = (resp or {}).get("response", "safe")
        flagged = not str(verdict).strip().lower().startswith("safe")
        return {"flagged": flagged, "score": 1.0 if flagged else 0.0, "raw": resp}
    except Exception as e:
        log_event("bantutube.moderation_error", {"error": str(e)})
        return {"flagged": False, "score": 0.0, "raw": {"error": str(e)}}


async def create_stream_upload_url(env, max_duration_seconds: int = 3600) -> dict:
    account_id = getattr(env, "STREAM_ACCOUNT_ID", None)
    token = getattr(env, "STREAM_API_TOKEN", None)
    if not account_id or not token:
        raise RuntimeError("Stream not configured")

    from js import fetch as js_fetch, Object, Headers
    import json as _json

    url = f"https://api.cloudflare.com/client/v4/accounts/{account_id}/stream/direct_upload"
    headers = Headers.new()
    headers.set("Authorization", f"Bearer {token}")
    headers.set("Content-Type", "application/json")
    init = Object.new()
    init.method = "POST"
    init.headers = headers
    init.body = _json.dumps({
        "maxDurationSeconds": max_duration_seconds,
        "requireSignedURLs": False,
    })
    resp = await js_fetch(url, init)
    body = await resp.json()
    body = body.to_py() if hasattr(body, "to_py") else body
    body = body or {}

    # Cloudflare returns 200 even on auth/scope errors — check success flag
    if not body.get("success"):
        errs = body.get("errors") or []
        msg = errs[0].get("message") if errs and isinstance(errs[0], dict) else "unknown"
        raise RuntimeError(f"Stream API rejected: {msg}")

    result = body.get("result") or {}
    upload_url = result.get("uploadURL")
    uid = result.get("uid")
    if not upload_url or not uid:
        raise RuntimeError(
            f"Stream response missing uploadURL/uid. result keys={list(result.keys())}"
        )
    return {"uploadURL": upload_url, "uid": uid}


def _stream_hls(env, uid):
    if not uid:
        return None
    sub = getattr(env, "STREAM_CUSTOMER_SUBDOMAIN", None)
    if not sub:
        return None
    return f"https://customer-{sub}.cloudflarestream.com/{uid}/manifest/video.m3u8"


def _stream_mp4(env, uid):
    if not uid:
        return None
    sub = getattr(env, "STREAM_CUSTOMER_SUBDOMAIN", None)
    if not sub:
        return None
    return f"https://customer-{sub}.cloudflarestream.com/{uid}/downloads/default.mp4"


def _is_pro(env, farmer):
    tier = (farmer or {}).get("subscription_tier") or "starter"
    return tier in ("pro", "business")


def _optional_user(request, env):
    """Return user dict if authenticated, else None. Never raises."""
    try:
        return get_auth_user(request, env)
    except Exception as e:
        log_event("bantutube.optional_auth_error", {"error": str(e)})
        return None


async def _approved_count(db, farmer_id):
    row = await db.query_one(
        "SELECT COUNT(*) AS c FROM videos WHERE farmer_id = ? AND status = 'published'",
        [farmer_id],
    )
    return int(row["c"]) if row else 0


async def _video_row(db, video_id):
    return await db.query_one("SELECT * FROM videos WHERE id = ?", [video_id])


async def _record_view(db, video_id, farmer_id, source="direct"):
    try:
        await db.insert("video_views", {
            "video_id": video_id,
            "farmer_id": farmer_id,
            "source": source,
        })
    except Exception:
        pass
    try:
        await db.execute("UPDATE videos SET view_count = view_count + 1 WHERE id = ?", [video_id])
    except Exception:
        pass


async def upload_url(request, env):
    user, err = require_auth(request, env)
    if err:
        return err
    try:
        data = await create_stream_upload_url(env)
    except Exception as e:
        log_event("bantutube.stream_error", {"error": str(e)})
        return error_response("Stream upload URL failed", status=502, code="STREAM_ERROR")
    return success_response({"uploadURL": data["uploadURL"], "uid": data["uid"]})


async def create_video(request, env):
    user, err = require_auth(request, env)
    if err:
        return err
    body = await parse_json(request)
    body = body or {}

    stream_uid = (body.get("stream_uid") or "").strip()
    title = (body.get("title") or "").strip()
    if not stream_uid or not title:
        return error_response("stream_uid and title required", status=422, code="VALIDATION_ERROR")

    description = body.get("description") or ""
    category = body.get("category") or None
    tags = body.get("tags") or []
    if isinstance(tags, list):
        tags = json.dumps(tags)
    content_type = body.get("content_type") or "video"
    visibility = body.get("visibility") or "public"
    language = body.get("language") or "en"

    mod = await moderate_text(env, " ".join([title, description]))
    if mod["flagged"]:
        return error_response("Content flagged", status=422, code="MODERATION_FLAGGED")

    db = DB(env)
    approved = await _approved_count(db, user["id"])
    initial_status = "pending" if approved < 3 else "processing"

    video_id = await db.insert("videos", {
        "farmer_id": user["id"],
        "stream_uid": stream_uid,
        "title": title,
        "description": description,
        "category": category,
        "tags": tags,
        "content_type": content_type,
        "visibility": visibility,
        "language": language,
        "status": initial_status,
        "moderation_json": json.dumps(mod["raw"]) if mod["raw"] else None,
        "moderation_score": mod["score"],
    })
    return success_response({"id": video_id, "status": initial_status})


async def stream_webhook(request, env):
    body = await parse_json(request)
    body = body or {}
    uid = body.get("uid")
    state = (body.get("status") or {}).get("state")
    if not uid:
        return error_response("No uid", status=422, code="VALIDATION_ERROR")
    db = DB(env)
    if state == "ready":
        duration = body.get("duration") or 0
        size = body.get("size") or 0
        inp = body.get("input") or {}
        thumb = body.get("thumbnail")
        playback = body.get("playback") or {}
        await db.execute(
            """UPDATE videos SET status='published', duration_seconds=?, size_bytes=?,
                 width=?, height=?, thumbnail_url=?, playback_hls_url=?, playback_dash_url=?,
                 published_at=CURRENT_TIMESTAMP WHERE stream_uid=?""",
            [duration, size, inp.get("width"), inp.get("height"),
             thumb, playback.get("hls"), playback.get("dash"), uid],
        )
    elif state in ("error", "failed"):
        await db.execute(
            "UPDATE videos SET status='rejected', reject_reason=? WHERE stream_uid=?",
            ["transcode_failed", uid],
        )
    return success_response({"received": True})


async def list_videos(request, env):
    """Public — works with or without auth. Never raises on missing auth."""
    try:
        user = _optional_user(request, env)
        url = str(request.url)
        from urllib.parse import urlparse, parse_qs
        q = parse_qs(urlparse(url).query)
        tab = (q.get("tab") or ["all"])[0]
        category = (q.get("category") or [None])[0]
        content_type = (q.get("content_type") or [None])[0]
        page = max(1, to_int((q.get("page") or ["1"])[0], 1))
        page_size = min(50, max(1, to_int((q.get("page_size") or ["20"])[0], 20)))

        db = DB(env)
        me = (user or {}).get("id") or 0

        where = ["v.status = 'published'"]
        params = []
        if category:
            where.append("v.category = ?")
            params.append(category)
        if content_type:
            where.append("v.content_type = ?")
            params.append(content_type)
        if tab == "following" and me:
            where.append(
                "EXISTS (SELECT 1 FROM video_channel_follows cf "
                "WHERE cf.follower_id = ? AND cf.channel_id = v.farmer_id)"
            )
            params.append(me)

        where_sql = " AND ".join(where)
        offset = (page - 1) * page_size

        rows = await db.query(
            "SELECT v.id, v.farmer_id, v.title, v.description, v.category, v.tags,"
            " v.thumbnail_url, v.duration_seconds, v.content_type, v.visibility,"
            " v.view_count, v.like_count, v.comment_count, v.save_count,"
            " v.stream_uid, v.published_at, v.created_at, v.playback_hls_url,"
            " f.full_name AS author_name, f.county AS author_county"
            " FROM videos v JOIN farmers f ON f.id = v.farmer_id"
            " WHERE " + where_sql +
            " ORDER BY v.published_at DESC LIMIT ? OFFSET ?",
            params + [page_size, offset],
        )
        rows = rows or []
        for r in rows:
            r["hls_url"] = r.get("playback_hls_url") or _stream_hls(env, r.get("stream_uid"))
            r["is_mine"] = (r.get("farmer_id") == me)
        return success_response(rows)
    except Exception as e:
        log_event("bantutube.list_videos_error", {
            "error": str(e),
            "trace": traceback.format_exc(),
        })
        return error_response("Failed to load videos", status=500, code="INTERNAL_ERROR")


async def get_video(request, env, video_id):
    try:
        user = _optional_user(request, env)
        db = DB(env)
        row = await _video_row(db, int(video_id))
        if not row:
            return error_response("Not found", status=404, code="NOT_FOUND")
        if row.get("visibility") == "pro_only" and not _is_pro(env, user or {}):
            return error_response("Upgrade required", status=402, code="PRO_ONLY")
        await _record_view(db, int(video_id), (user or {}).get("id"))
        row["hls_url"] = row.get("playback_hls_url") or _stream_hls(env, row.get("stream_uid"))
        row["is_mine"] = (user or {}).get("id") == row.get("farmer_id")
        return success_response(row)
    except Exception as e:
        log_event("bantutube.get_video_error", {
            "error": str(e),
            "trace": traceback.format_exc(),
        })
        return error_response("Failed to load video", status=500, code="INTERNAL_ERROR")


async def like_video(request, env, video_id):
    user, err = require_auth(request, env)
    if err:
        return err
    try:
        await DB(env).insert("video_likes", {"video_id": int(video_id), "farmer_id": user["id"]})
    except Exception:
        pass
    return success_response({"liked": True})


async def unlike_video(request, env, video_id):
    user, err = require_auth(request, env)
    if err:
        return err
    await DB(env).execute(
        "DELETE FROM video_likes WHERE video_id = ? AND farmer_id = ?",
        [int(video_id), user["id"]],
    )
    return success_response({"liked": False})


async def save_video(request, env, video_id):
    user, err = require_auth(request, env)
    if err:
        return err
    try:
        await DB(env).insert("video_saves", {"video_id": int(video_id), "farmer_id": user["id"]})
    except Exception:
        pass
    return success_response({"saved": True})


async def unsave_video(request, env, video_id):
    user, err = require_auth(request, env)
    if err:
        return err
    await DB(env).execute(
        "DELETE FROM video_saves WHERE video_id = ? AND farmer_id = ?",
        [int(video_id), user["id"]],
    )
    return success_response({"saved": False})


async def comment_video(request, env, video_id):
    user, err = require_auth(request, env)
    if err:
        return err
    body = await parse_json(request)
    body = body or {}
    text = (body.get("body") or "").strip()
    if not text:
        return error_response("Comment required", status=422, code="VALIDATION_ERROR")
    mod = await moderate_text(env, text)
    if mod["flagged"]:
        return error_response("Comment flagged", status=422, code="MODERATION_FLAGGED")
    cid = await DB(env).insert("video_comments", {
        "video_id": int(video_id),
        "farmer_id": user["id"],
        "body": text,
        "status": "published",
    })
    return success_response({"id": cid})


async def list_comments(request, env, video_id):
    rows = await DB(env).query(
        "SELECT c.*, f.full_name AS author_name"
        " FROM video_comments c JOIN farmers f ON f.id = c.farmer_id"
        " WHERE c.video_id = ? AND c.status = 'published'"
        " ORDER BY c.created_at ASC LIMIT 200",
        [int(video_id)],
    )
    return success_response(rows or [])


async def save_progress(request, env, video_id):
    user, err = require_auth(request, env)
    if err:
        return err
    body = await parse_json(request)
    body = body or {}
    pos = int(body.get("position_seconds") or 0)
    dur = int(body.get("duration_seconds") or 0) or None
    await DB(env).execute(
        "INSERT INTO video_watch_progress"
        " (video_id, farmer_id, position_seconds, duration_seconds, updated_at)"
        " VALUES (?, ?, ?, ?, CURRENT_TIMESTAMP)"
        " ON CONFLICT(video_id, farmer_id) DO UPDATE SET"
        " position_seconds=excluded.position_seconds,"
        " duration_seconds=excluded.duration_seconds,"
        " updated_at=CURRENT_TIMESTAMP",
        [int(video_id), user["id"], pos, dur],
    )
    return success_response({"saved": True})


async def continue_watching(request, env):
    user, err = require_auth(request, env)
    if err:
        return err
    rows = await DB(env).query(
        "SELECT v.*, wp.position_seconds, wp.updated_at AS last_watched_at"
        " FROM video_watch_progress wp JOIN videos v ON v.id = wp.video_id"
        " WHERE wp.farmer_id = ? AND v.status = 'published'"
        " AND (wp.duration_seconds IS NULL OR wp.position_seconds < wp.duration_seconds - 30)"
        " ORDER BY wp.updated_at DESC LIMIT 20",
        [user["id"]],
    )
    for r in (rows or []):
        r["hls_url"] = r.get("playback_hls_url") or _stream_hls(env, r.get("stream_uid"))
    return success_response(rows or [])


async def report_video(request, env, video_id):
    user, err = require_auth(request, env)
    if err:
        return err
    body = await parse_json(request)
    body = body or {}
    reason = (body.get("reason") or "").strip()
    if reason not in ("spam", "nudity", "violence", "misinfo", "other"):
        return error_response("Invalid reason", status=422, code="VALIDATION_ERROR")
    rid = await DB(env).insert("video_reports", {
        "video_id": int(video_id),
        "reporter_id": user["id"],
        "reason": reason,
        "details": body.get("details") or None,
    })
    return success_response({"id": rid})


async def download_url(request, env, video_id):
    user, err = require_auth(request, env)
    if err:
        return err
    if not _is_pro(env, user):
        return error_response("Pro only", status=402, code="PRO_ONLY")
    row = await _video_row(DB(env), int(video_id))
    if not row or not row.get("stream_uid"):
        return error_response("Not found", status=404, code="NOT_FOUND")
    return success_response({
        "download_url": _stream_mp4(env, row["stream_uid"]),
        "size_bytes": row.get("size_bytes"),
    })
