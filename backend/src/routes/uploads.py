"""
Marcbantu Africa — Upload routes.
File uploads to R2 (photos, documents, PDFs).
"""

from js import Response, Object
from utils import (
    success_response, error_response, require_auth,
    now_iso, to_int, log_event, generate_reference,
    js_headers,
)
from constants import HTTP, ErrorCode
from db import DB


# ============================================================
# FILE SIZE LIMITS (bytes)
# ============================================================
# Telegram-style: any file type is accepted. Whats limiting a chat should
# not be what we allow, only what the transport can carry.
#
# A Worker request body is capped by Cloudflare (~100 MB), so the direct
# multipart route is capped there and larger files go through the presigned
# direct-to-R2 path, which never passes through the Worker.
MAX_FILE_SIZE = 100 * 1024 * 1024        # 100 MB through the Worker
PRESIGN_MAX_FILE_SIZE = 5 * 1024 * 1024 * 1024   # 5 GB direct to R2

# Types that are safe to render inline in a browser. Everything else is
# served as a download: an uploaded .html or .svg must never execute on our
# origin, which is the one thing "send anything" cannot mean.
SAFE_INLINE_TYPES = {
    'image/jpeg', 'image/png', 'image/webp', 'image/gif', 'image/heic', 'image/heif',
    'audio/webm', 'audio/ogg', 'audio/mpeg', 'audio/mp4', 'audio/m4a', 'audio/x-m4a',
    'audio/aac', 'audio/wav', 'audio/x-wav',
    'video/mp4', 'video/webm', 'video/quicktime', 'video/3gpp', 'video/ogg',
    'application/pdf',
}


def _acceptable_mime(mime: str) -> bool:
    """Any non-empty content type is accepted. Kept as a hook for policy."""
    return bool((mime or '').strip())


def _safe_filename(file_key: str) -> str:
    """A filename safe to put in a Content-Disposition header."""
    import re

    name = (file_key or "file").rsplit("/", 1)[-1]
    name = re.sub(r"[^A-Za-z0-9._-]", "_", name)
    return name[:120] or "file"


# ============================================================
# UPLOAD FILE
# ============================================================
async def upload_file(request, env):
    """POST /api/uploads
    Form data: file (required), entity?, entity_id?, farm_id?
    Returns: {id, file_key, url}
    """
    user, err = require_auth(request, env)
    if err:
        return err

    try:
        form = await request.formData()
    except Exception:
        return error_response("Invalid form data", status=HTTP.BAD_REQUEST, code=ErrorCode.VALIDATION_ERROR)

    file = form.get('file')
    if not file:
        return error_response("'file' is required", status=HTTP.BAD_REQUEST, code=ErrorCode.MISSING_FIELD)

    # Get file info
    file_name = getattr(file, 'name', 'file')
    file_size = getattr(file, 'size', 0)
    content_type = getattr(file, 'type', 'application/octet-stream')

    if file_size > MAX_FILE_SIZE:
        return error_response(f"File too large (max {MAX_FILE_SIZE // 1024 // 1024}MB)",
                             status=HTTP.BAD_REQUEST, code=ErrorCode.VALIDATION_ERROR)

    if not _acceptable_mime(content_type):
        return error_response("A content type is required",
                             status=HTTP.BAD_REQUEST, code=ErrorCode.VALIDATION_ERROR)

    # Read content
    try:
        content = await file.arrayBuffer()
    except Exception:
        return error_response("Failed to read file", status=HTTP.BAD_REQUEST, code=ErrorCode.INTERNAL_ERROR)

    # Generate R2 key
    ext = file_name.rsplit('.', 1)[-1].lower() if '.' in file_name else 'bin'
    ref = generate_reference('F')
    file_key = f"uploads/{user['id']}/{ref}.{ext}"

    # Upload to R2
    try:
        await env.FILES.put(file_key, content, {
            'httpMetadata': {'contentType': content_type},
            'customMetadata': {
                'farmer_id': str(user['id']),
                'original_name': file_name[:200],
            },
        })
    except Exception as e:
        log_event('r2_upload_failed', {'error': str(e), 'key': file_key})
        return error_response("Upload failed", status=HTTP.INTERNAL_ERROR, code=ErrorCode.INTERNAL_ERROR)

    # Build public URL (in production, use a signed URL or public bucket)
    url = f"https://api.marcbantuafrica.com/files/{file_key}"

    # Save metadata
    db = DB(env)
    upload_id = await db.insert('uploads', {
        'farmer_id': user['id'],
        'farm_id': to_int(form.get('farm_id')) or None,
        'entity': form.get('entity'),
        'entity_id': to_int(form.get('entity_id')) or None,
        'file_key': file_key,
        'file_name': file_name,
        'file_type': content_type.split('/')[0],
        'file_size': file_size,
        'mime_type': content_type,
        'url': url,
    })

    log_event('file_uploaded', {
        'upload_id': upload_id,
        'farmer_id': user['id'],
        'size': file_size,
    })

    return success_response({
        'id': upload_id,
        'file_key': file_key,
        'url': url,
        'file_name': file_name,
        'file_size': file_size,
        'mime_type': content_type,
    }, message="File uploaded", status=HTTP.CREATED)


# ============================================================
# PRESIGNED DIRECT UPLOAD (no size cap — browser uploads to R2)
# ============================================================
async def presign_upload(request, env):
    """POST /api/uploads/presign
    Body: {filename, mime, size?, context?}
    Returns: {upload_url, file_key, expires_in}
    """
    user, err = require_auth(request, env)
    if err:
        return err

    data = await request.json()
    data = data.to_py() if hasattr(data, 'to_py') else (data or {})

    filename = (data.get('filename') or '').strip()
    mime = (data.get('mime') or 'application/octet-stream').strip()
    size = int(data.get('size') or 0)

    if not filename:
        return error_response("filename required", status=HTTP.BAD_REQUEST, code=ErrorCode.MISSING_FIELD)

    if size and size > PRESIGN_MAX_FILE_SIZE:
        return error_response(
            f"File too large ({size // 1024 // 1024}MB). Max is {PRESIGN_MAX_FILE_SIZE // 1024 // 1024}MB.",
            status=HTTP.BAD_REQUEST,
            code=ErrorCode.VALIDATION_ERROR,
        )

    if not _acceptable_mime(mime):
        return error_response("A content type is required",
                             status=HTTP.BAD_REQUEST, code=ErrorCode.VALIDATION_ERROR)

    ext = filename.rsplit('.', 1)[-1].lower() if '.' in filename else 'bin'
    ref = generate_reference('F')
    file_key = f"uploads/{user['id']}/{ref}.{ext}"

    # Generate a signed PUT URL — valid 15 min
    try:
        url = await env.FILES.createPresignedUrl(file_key, {
            'method': 'PUT',
            'expiresIn': 900,
            'headers': {'content-type': mime},
        })
    except Exception as e:
        log_event('r2_presign_failed', {'error': str(e), 'key': file_key})
        return error_response("Could not create upload URL", status=HTTP.INTERNAL_ERROR, code=ErrorCode.INTERNAL_ERROR)

    return success_response({
        'upload_url': url,
        'file_key': file_key,
        'expires_in': 900,
    })


# ============================================================
# COMPLETE UPLOAD — record metadata after browser PUT succeeds
# ============================================================
async def complete_upload(request, env):
    """POST /api/uploads/complete
    Body: {file_key, file_name, file_size, mime_type, context?}
    Returns: {id, file_key, url, file_name, file_size, mime_type}
    """
    user, err = require_auth(request, env)
    if err:
        return err

    data = await request.json()
    data = data.to_py() if hasattr(data, 'to_py') else (data or {})

    file_key = (data.get('file_key') or '').strip()
    if not file_key:
        return error_response("file_key required", status=HTTP.BAD_REQUEST, code=ErrorCode.MISSING_FIELD)

    # Verify the object actually exists in R2
    try:
        head = await env.FILES.head(file_key)
        if not head:
            return error_response("File not found in storage", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)
        actual_size = head.size if hasattr(head, 'size') else None
    except Exception:
        actual_size = None

    url = f"https://api.marcbantuafrica.com/files/{file_key}"

    file_name = data.get('file_name') or file_key.rsplit('/', 1)[-1]
    file_size = int(data.get('file_size') or actual_size or 0)
    mime = data.get('mime_type') or 'application/octet-stream'

    db = DB(env)
    upload_id = await db.insert('uploads', {
        'farmer_id': user['id'],
        'farm_id': None,
        'entity': data.get('context'),
        'entity_id': None,
        'file_key': file_key,
        'file_name': file_name,
        'file_type': mime.split('/')[0],
        'file_size': file_size,
        'mime_type': mime,
        'url': url,
    })

    return success_response({
        'id': upload_id,
        'file_key': file_key,
        'url': url,
        'file_name': file_name,
        'file_size': file_size,
        'mime_type': mime,
    }, message="Upload recorded", status=HTTP.CREATED)


# ============================================================
# GET UPLOAD
# ============================================================
async def get_upload(request, env, upload_id: int):
    """GET /api/uploads/:id"""
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    upload = await db.query_one(
        "SELECT * FROM uploads WHERE id = ? AND farmer_id = ?",
        [upload_id, user['id']]
    )
    if not upload:
        return error_response("Upload not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)

    return success_response(upload)


# ============================================================
# DELETE UPLOAD
# ============================================================
async def delete_upload(request, env, upload_id: int):
    """DELETE /api/uploads/:id"""
    user, err = require_auth(request, env)
    if err:
        return err

    db = DB(env)
    upload = await db.query_one(
        "SELECT * FROM uploads WHERE id = ? AND farmer_id = ?",
        [upload_id, user['id']]
    )
    if not upload:
        return error_response("Upload not found", status=HTTP.NOT_FOUND, code=ErrorCode.NOT_FOUND)

    # Delete from R2
    try:
        await env.FILES.delete(upload['file_key'])
    except Exception as e:
        log_event('r2_delete_failed', {'error': str(e), 'key': upload['file_key']})

    # Delete metadata
    await db.delete('uploads', 'id = ?', [upload_id])

    return success_response(None, message="File deleted")


# ============================================================
# SERVE FILE (proxy from R2)
# ============================================================
async def serve_file(request, env, file_key: str):
    """GET /files/* — proxy from R2. Public read."""
    from urllib.parse import unquote
    file_key = unquote(file_key or "").lstrip("/")

    log_event("serve_file_request", {"key": file_key})

    try:
        obj = await env.FILES.get(file_key)
        if not obj:
            log_event("serve_file_not_found", {"key": file_key})
            return error_response("File not found", status=HTTP.NOT_FOUND)

        # Read content as bytes (Pyodide-compatible)
        content = await obj.arrayBuffer()
        mime = "application/octet-stream"
        if obj.httpMetadata and hasattr(obj.httpMetadata, 'get'):
            mime = obj.httpMetadata.get('contentType') or mime
        elif obj.httpMetadata and getattr(obj.httpMetadata, 'contentType', None):
            mime = obj.httpMetadata.contentType

        return Response.new(content, headers=js_headers({
            'Content-Type': mime,
            'Cache-Control': 'public, max-age=31536000, immutable',
            'Access-Control-Allow-Origin': '*',
            # Any file type may be uploaded, but only safe ones render inline.
            # An uploaded .html or .svg must not execute on our origin.
            'X-Content-Type-Options': 'nosniff',
            'Content-Disposition': 'inline' if mime in SAFE_INLINE_TYPES
                else f'attachment; filename="{_safe_filename(file_key)}"',
        }))
    except Exception as e:
        log_event("serve_file_error", {"key": file_key, "error": str(e)})
        return error_response(f"File fetch failed: {e}", status=HTTP.INTERNAL_ERROR)