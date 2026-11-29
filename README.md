# ScanWise

> Working product name. Final brand review is still open.

Scan something, understand it, and listen to the result.

ScanWise is a cross-platform mobile scanner MVP for Android and iOS. It uses a branded camera interface and a replaceable barcode-scanning plugin, classifies decoded QR payloads, saves non-sensitive scan history locally, reads results aloud, and offers an optional food-product lookup.

## Current MVP features

- Live camera scanning for QR codes and common 1D/2D barcodes.
- Branded scanner screen with flashlight and camera switching controls.
- QR classification for web links, Wi-Fi payloads, contact cards, email, phone, and plain text.
- Website links are opened only after the user presses the review/open action; no automatic navigation.
- Wi-Fi QR passwords are masked in the result preview and those scans are not saved in local history.
- Local history with reopen, swipe-to-delete, and clear-all controls.
- Copy, share, and device text-to-speech actions.
- Optional Open Food Facts lookup for supported retail product identifiers. The barcode is sent only after the user opts in; the camera image is not uploaded.
- Unit tests for payload classification and scan-record serialization.
- GitHub Actions workflows for Android analysis/tests/APK build and iOS no-code-sign build.

## Technology decisions

- **App framework:** Flutter.
- **Scanner integration:** `mobile_scanner` package, with Android CameraX/ML Kit and iOS AVFoundation/Apple Vision native backends.
- **Camera UI:** owned by the app.
- **Local history:** `shared_preferences` on-device storage.
- **Read aloud:** platform text-to-speech through `flutter_tts`.
- **Product data:** Open Food Facts API v3, opt-in and category-limited.
- **Sharing / links:** platform share sheet and explicit HTTP(S) URL launch.

The Flutter scanner package is BSD-3-Clause, but the underlying Android ML Kit and iOS Apple Vision engines are proprietary platform SDKs. The app source and package being open source does not make those native engines open source. See [OPEN_SOURCE_STACK.md](OPEN_SOURCE_STACK.md).

## Requirements

- Flutter stable with Dart 3.13 or later.
- Android Studio / Android SDK and Java 17 for Android builds.
- macOS with Xcode for iOS builds.
- A physical phone is recommended for camera and TTS validation.

## First-time setup on Windows (PowerShell)

```powershell
git clone https://github.com/chandravadiyaDeep/menucard.git
cd menucard
git checkout feature/scanwise-mobile-mvp
# If this checkout does not contain native platform folders yet, generate them once.
if (!(Test-Path android) -and !(Test-Path ios)) {
    .scriptsootstrap_platforms.ps1
}
flutter pub get
flutter analyze
flutter test
flutter run
```

The bootstrap script creates native Android/iOS scaffolding in a temporary directory and copies only those platform folders into the repository. It does not overwrite the Dart app source. It adds camera permission descriptions and the development-only local networking rules needed for the local AI emulator endpoint. The CI workflow will commit generated native scaffolding and the dependency lockfile after a successful build. Do not run the script if either `android/` or `ios/` already exists.

## Build

### Optional local AI assistant

Start the self-hosted model service from the repository root:

```powershell
docker compose up -d --build
docker compose exec ollama ollama pull qwen3:1.7b
```

Run the Android emulator build with the local backend:

```powershell
flutter run --dart-define=SCANWISE_AI_BASE_URL=http://10.0.2.2:8000
```

For an iOS simulator on macOS, use `http://127.0.0.1:8000`. The included API has no authentication and is intended for local emulator/simulator development only. Do not expose it to a physical device over an untrusted network or to the public internet. A production mobile connection requires HTTPS and authentication, which are not configured yet. See [backend/README.md](backend/README.md).

Android debug APK:

```powershell
flutter build apk --debug
```

Android release APK:

```powershell
flutter build apk --release
```

Android Play Store bundle:

```powershell
flutter build appbundle --release
```

iOS builds require macOS and Xcode. A signed App Store archive also requires your Apple Developer signing setup.

## Product data and privacy

- Camera frames are processed by the device scanner SDK; the app does not upload camera images.
- Scan history is stored locally on the device. It is not synced to an account or cloud.
- Wi-Fi QR payloads are excluded from history to avoid persisting network passwords.
- Product lookup is optional. If the user selects it, only the barcode identifier is sent to Open Food Facts.
- The app does not automatically open URLs, place calls, connect to Wi-Fi, or initiate payments.
- Read-aloud uses the device's installed speech engine.
- See [PRIVACY.md](PRIVACY.md) for the current data-flow summary.

## Build verification

The latest GitHub Actions run passed Android analysis, unit tests, and debug APK build; the iOS no-code-sign build and backend tests also passed. [Open the successful CI run](https://github.com/chandravadiyaDeep/menucard/actions/runs/46222218757) and download the `scanwise-android-debug` artifact from its Artifacts section.

The Android debug APK is approximately 178 MiB. It is intended for device testing, not Play Store distribution.

## Important current limitations

This is an MVP foundation, not yet a public-store release:
- A contextual AI chat UI and self-hosted Ollama/FastAPI backend are included. AI works only when the backend is running and the app is built with its endpoint configured. No public production AI endpoint or authentication has been configured.
- Open Food Facts is a food catalogue, not a universal product database. Many barcodes will not have a match.
- Android and iOS builds must pass CI and then be tested on physical devices before release.
- iOS App Store signing, store listing, privacy declarations, screenshots, and review submission are not configured.
- App icon, final name, localization, accessibility audit, and broader device compatibility still need release work.

## Repository workflow

The mobile MVP is being developed on `feature/scanwise-mobile-mvp`. The main branch remains the discovery baseline until the implementation and tests are reviewed.

- [Product vision](PRODUCT_VISION.md)
- [MVP scope and release gates](MVP_SCOPE.md)
- [Proposed architecture](ARCHITECTURE.md)
- [Feature map](FEATURE_MAP.md)
- [Discovery decisions](DISCOVERY.md)
- [Open-source stack research](OPEN_SOURCE_STACK.md)
- [Privacy summary](PRIVACY.md)
- [Current state](CURRENT_STATE.md)
