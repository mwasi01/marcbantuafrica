"""
Marcbantu Africa — offline map packs.

A pack is a PMTiles file in R2 covering one region. Clients discover packs
here, download the one covering their farm, and render offline afterwards.

The file itself is served from a public R2 domain (or any CDN in front of
the bucket) because PMTiles needs HTTP range requests, which a Worker proxy
would have to reimplement. Set FILES_PUBLIC_URL to the bucket's public base
URL; without it the client only receives the R2 key.
"""
from utils import success_response, error_response, require_auth, to_float, log_event
from constants import HTTP, ErrorCode
from db import DB


def _public_url(env, file_key: str):
    base = getattr(env, "FILES_PUBLIC_URL", None)
    if not base:
        return None
    base = str(base).rstrip("/")
    return f"{base}/{file_key.lstrip('/')}"


async def list_packs(request, env):
    """GET /api/map/packs?lat=&lon=

    Lists active packs. With lat/lon it also marks which pack covers that
    point, so the client can suggest the right download first.
    """
    user, err = require_auth(request, env)
    if err:
        return err

    url = getattr(request, "url", None)
    params = url.search_params if url is not None else {}
    lat = to_float(params.get("lat"))
    lon = to_float(params.get("lon"))

    db = DB(env)
    packs = await db.query(
        """
        SELECT id, region_slug, name, country,
               min_lat, min_lon, max_lat, max_lon,
               min_zoom, max_zoom, size_bytes, file_key, version, updated_at
        FROM map_packs
        WHERE active = 1
        ORDER BY name
        """
    )

    out = []
    covering = None
    for p in packs:
        item = dict(p)
        item["download_url"] = _public_url(env, p["file_key"]) or f"/api/map/packs/{p['id']}/file"
        item["size_mb"] = round((p["size_bytes"] or 0) / (1024 * 1024), 1)
        is_cover = (
            lat is not None and lon is not None
            and p.get("min_lat") is not None
            and p["min_lat"] <= lat <= p["max_lat"]
            and p["min_lon"] <= lon <= p["max_lon"]
        )
        item["covers_point"] = is_cover
        if is_cover and covering is None:
            covering = p["region_slug"]
        out.append(item)

    return success_response({
        "packs": out,
        "covering": covering,
        "files_public": bool(getattr(env, "FILES_PUBLIC_URL", None)),
    })


async def pack_file(request, env, pack_id: int):
    """GET /api/map/packs/:id/file

    Streams the PMTiles file from R2 with HTTP range support.

    PMTiles reads the file by byte range, so a client can start rendering
    after the first few kilobytes and keep the rest on disk. A Worker proxy
    keeps the bucket private (and makes every download attributable to a
    signed-in farmer) without needing a public R2 domain.
    """
    from js import Response, Headers

    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    pack = await db.query_one(
        "SELECT id, file_key, size_bytes, name FROM map_packs WHERE id = ? AND active = 1",
        [pack_id],
    )
    if not pack:
        return error_response("Pack not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)

    key = pack["file_key"]
    bucket = getattr(env, "FILES", None)
    if bucket is None:
        return error_response("File storage is not configured",
                              status=HTTP.INTERNAL_SERVER_ERROR, code="NO_STORAGE")

    headers = Headers.new()
    headers.set("Content-Type", "application/vnd.pmtiles")
    headers.set("Accept-Ranges", "bytes")
    headers.set("Cache-Control", "private, max-age=86400")

    # ---- range request (what PMTiles actually uses)
    range_header = ""
    try:
        range_header = request.headers.get("Range") or ""
    except Exception:
        range_header = ""

    if range_header.startswith("bytes="):
        try:
            spec = range_header.split("=", 1)[1].split(",")[0].strip()
            start_s, _, end_s = spec.partition("-")
            start = int(start_s) if start_s else 0
            length = None
            if end_s:
                end = int(end_s)
                length = max(0, end - start + 1)
            obj = await bucket.get(key, range={"offset": start, "length": length})
            if obj is None:
                return error_response("File not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)

            total = obj.size if hasattr(obj, "size") else (pack.get("size_bytes") or 0)
            end_actual = start + (length - 1 if length else max(0, total - 1))
            headers.set("Content-Range", f"bytes {start}-{end_actual}/{total}")
            return Response.new(obj.body, status=206, headers=headers)
        except Exception as exc:
            # A malformed Range header should not break the download; fall
            # through to the full response.
            log_event("map_pack_range_error", {"pack_id": pack_id, "error": str(exc)})

    obj = await bucket.get(key)
    if obj is None:
        return error_response("File not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)

    if pack.get("size_bytes"):
        headers.set("Content-Length", str(pack["size_bytes"]))
    return Response.new(obj.body, status=200, headers=headers)


async def get_pack(request, env, pack_id: int):
    """GET /api/map/packs/:id — one pack's metadata."""
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    pack = await db.query_one("SELECT * FROM map_packs WHERE id = ?", [pack_id])
    if not pack:
        return error_response("Pack not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)

    pack["download_url"] = _public_url(env, pack["file_key"])
    pack["size_mb"] = round((pack.get("size_bytes") or 0) / (1024 * 1024), 1)
    return success_response(pack)
