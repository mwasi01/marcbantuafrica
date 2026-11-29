# Marcbantu Africa – Android app

Native Android app (Kotlin + Jetpack Compose) for the Marcbantu Africa platform.
It talks to the same backend as the web app (`https://api.marcbantuafrica.com`).

## Features

| Area | What it does |
|---|---|
| Account | Log in, register, reset password by SMS code, edit profile, log out |
| Home | Greeting, local weather and advice, quick actions, this month's income/expenses/profit, tasks, market prices, recent activity |
| Farmer Feed | For you / Following / My posts tabs, photo and video posts, likes, comments, follow, share, message the author |
| Messages | Conversations, live chat (refreshes every 4 s), photo and file attachments, read receipts, farmer search |
| Market | Nearest markets by GPS, all prices with crop search and 7-day trend, sales tracking |
| Farms | Add farms with a GPS location, choose the active farm |
| Farm map | Capture plot boundaries and switch between street tiles and NASA Terra MODIS satellite imagery |
| Drone missions | Record missions, upload photos, estimate RGB greenness, export DJI/MAVLink planning briefs, and review live read-only DJI telemetry plus simulated/imported data |
| Tractor work planner | Register tractors, save and export operator-reviewed plans, view a read-only ISOBUS monitor stub, and test simulation-only commands |
| Records | Log farm activity, filter by type, **works offline** |
| Money | Income/expense dashboard, 6-month chart, top expenses, M-Pesa reference, **works offline** |
| Tasks | To do / in progress / overdue / done, one-tap complete |
| Weather | Current weather, 7-day forecast, farm advice, severe-weather warnings |
| Pests | Crop doctor (camera or gallery plus symptoms), pest library, scouting reports |
| Learning | Courses and enrolment, community forum, Bantu AI assistant chat |
| BantuTube | Video catalogue with categories, native HLS player (ExoPlayer), like, save, comment, share |
| Decision tools | Gross margin, break-even and loan affordability calculators (fully offline) |
| Settings | Light / dark / system theme, sync status, clear cache |
| Marcbantu Coin | MBC wallet, provider-backed IntaSend/Paystack top-up and supported-market cash-out |

### What it adds over the web version
- **Offline-first**: every screen you have opened is saved on the phone and shown when you lose signal.
  New records, transactions, tasks, sales and scouting reports made while offline are queued and synced automatically when the network returns.
- Native GPS, camera, photo picker, share sheet and HLS video player.
- Satellite tiles are a delayed NASA Terra MODIS daily product (~250 m), not live or parcel-resolution imagery.
- Drone photo analysis is a coarse RGB VARI greenness proxy only. It is not NDVI, calibrated multispectral processing, or an agronomic diagnosis; plot overlays show plot-wide averages, not spatial crop maps.
- DJI/MAVLink planning briefs are provider-labelled JSON planning documents, not executable flight plans. Initial MSDK targets are Matrice 30T + RC Plus and Matrice 350 RTK + RC Plus, which are listed as supported by the checked-in V5.20.1 SDK reference. Aircraft/controller connection, GPS, battery, flight mode, waypoint mission state, altitude, heading, and camera recording status are read-only and require the DJI SDK App Key plus supported connected hardware; imported telemetry and simulation remain separate.
- The internal drone and tractor state simulators, imported telemetry/audits, and ISOBUS monitor require Pro or Business. Simulator actions require confirmation and are audited; the API enforces the tier and rejects live mode. Drone logs can be imported as JSON arrays or `{ "samples": [...] }` (up to 30 samples per file). Imported telemetry is recorded flight data, not a live feed. DJI MSDK provides read-only aircraft status when a valid App Key and supported aircraft are configured. The ISOBUS monitor currently exposes a receive-only adapter interface and counts only PGN identifiers confirmed in the checked-in AgIsoStack++ reference; it does not decode signal values or connect to a CAN device. No tractor CAN transport, actuator control, or command transmission is enabled.
- MBC top-ups and cash-outs are initiated through the authenticated backend; provider secrets are never included in the APK. MBC is priced at 1 TND and converted using the backend’s configured TND FX source. Payment completion is confirmed server-side before wallet credit, and cash-outs use provider-supported markets only. See `docs/COIN_PAYMENTS.md` in the repository.
- Tractor plans are saved as tasks and can be exported for operator review; they are not machine control files.
- Pull-to-refresh everywhere, unread badges, dark mode.

## Build

Requirements: Android Studio (or its bundled JDK) and Android SDK 37.

```powershell
$env:JAVA_HOME="C:\Program Files\Android\Android Studio\jbr"
.\gradlew.bat assembleDebug     # app\build\outputs\apk\debug\app-debug.apk
.\gradlew.bat assembleRelease   # app\build\outputs\apk\release\app-release.apk
```

Or open this folder in Android Studio and press **Run**.

The release build is currently signed with the **debug key** so it installs straight away.
Before publishing to Google Play, create your own keystore and add a `signingConfigs { release { … } }` block in `app/build.gradle.kts`.

## Configuration
- API base URL: `buildConfigField("String", "API_BASE", …)` in `app/build.gradle.kts`.
  For a local wrangler dev server from the emulator, use `http://10.0.2.2:8787` (cleartext is already allowed for that host).
- Package id: `com.marcbantu.africa` (debug builds use `com.marcbantu.africa.debug`, so both can be installed side by side).
- DJI MSDK V5.20.1: configure `DJI_API_KEY` and `DJI_DEBUG_API_KEY` in your user Gradle properties or environment, not in source control. The release key must match `com.marcbantu.africa` and its signing certificate; the debug key must match `com.marcbantu.africa.debug` and the debug signing certificate. Registration and live status cannot be verified without the correctly bound key and supported DJI hardware. The current release signing setup uses the debug key and must be replaced before publishing.

## Code layout

```
app/src/main/java/com/marcbantu/africa/
  MainActivity.kt, MarcbantuApp.kt   entry point, image loader
  data/Api.kt          HTTP client, response cache, offline write queue, uploads
  data/Session.kt      token, profile and theme storage
  data/FarmStore.kt    farms cache and active farm
  data/Json.kt         tolerant JSON helpers and formatters
  ui/                  theme, navigation, shared components, root shell
  ui/screens/          one file per feature area
```

## Not yet in the app
- Voice and video calls are **in**, via WebRTC (`CallActivity`), signalling through the
  existing `/api/calls/*` endpoints and Cloudflare TURN. A foreground service
  (`CallService`) keeps audio alive with the screen off, and `CallListenerService` polls
  for incoming calls so the phone rings even when the app is closed. Remaining gap: that
  is polling every 12 s, not push, so calls ring with a delay and the listener shows a
  persistent notification. Firebase Cloud Messaging would remove both.
- Uploading videos to BantuTube: watching works. Uploading goes through Cloudflare Stream direct upload and is still web-only.
- Push notifications: the app checks for new messages and notifications every 30 s while open.
  Notifications when the app is closed need Firebase Cloud Messaging (the backend already has `/api/notifications/register-device`).
