# Android APK website downloads

The public website links to `/download.html`. That page reads `/api/app/downloads` and exposes an APK link only when `ANDROID_APK_PUBLIC_URL` is configured as an HTTPS URL. The URL is provided by Worker variables; the website never guesses a bucket URL or exposes R2 credentials.

## R2 release setup

1. Create the production R2 bucket named `marcbantu-android-releases` (or update `ANDROID_APK_RELEASES` in `wrangler.toml` to the chosen bucket name). This is separate from the private `marcbantu-files` upload bucket.
2. Attach a public custom domain to the release bucket in Cloudflare R2, for example `downloads.marcbantuafrica.com`. Configure DNS and confirm the bucket domain is publicly readable over HTTPS.
3. Build and verify a production-signed release APK. Do not publish the debug APK or the current debug-key-signed release variant as a trusted public install: the Android project’s checked-in release signing configuration is explicitly development-only and must be replaced with a controlled release keystore first.
4. Upload the reviewed APK as `android/marcbantu-africa.apk` to the bucket using an authenticated Cloudflare workflow, then verify the object’s content type and public HTTPS download.
5. Set Worker variables `ANDROID_APK_PUBLIC_URL=https://downloads.marcbantuafrica.com/android/marcbantu-africa.apk` and `ANDROID_APK_VERSION=<release-version>`. `ANDROID_APK_R2_BUCKET` identifies the configured bucket; the Worker binding is included in `wrangler.toml`.
6. Deploy the website and API, then test `/api/app/downloads`, `/download.html`, and the actual APK URL from a logged-out browser.

The repository does not contain Cloudflare credentials, the configured public bucket/custom domain, a production signing keystore, or an uploaded APK. No bucket creation, upload, or deployment is performed by the source change. Until setup is complete, the website deliberately displays “coming soon.”
