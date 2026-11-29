"""Public application distribution metadata."""

from utils import success_response


async def downloads(request, env):
    """GET /api/app/downloads — public Android APK location and release metadata."""
    url = str(getattr(env, "ANDROID_APK_PUBLIC_URL", "") or "").strip()
    if not url.startswith("https://"):
        url = ""
    return success_response({
        "android": {
            "available": bool(url),
            "url": url or None,
            "version": str(getattr(env, "ANDROID_APK_VERSION", "") or "").strip() or None,
            "bucket": str(getattr(env, "ANDROID_APK_R2_BUCKET", "") or "").strip() or None,
        },
    })
