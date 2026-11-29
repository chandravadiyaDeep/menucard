# Current State

**Last updated:** 2026-11-29  
**Project phase:** MVP implementation; CI green; physical-device validation pending  
**Positioning:** AI-powered universal information scanner  
**Working name:** ScanWise (temporary; not final)  
**Initial platforms:** Android + iOS  
**Implementation branch:** `feature/scanwise-mobile-mvp`  
**Draft PR:** https://github.com/chandravadiyaDeep/menucard/pull/4

## Confirmed direction
- Product promise: scan something, understand it, ask questions about it, and listen to the answer.
- Initial platforms: Android and iOS.
- Open-source-first, with proprietary SDK trade-offs documented.
- Keep the camera experience owned by the app and scanner providers replaceable.
- Do not claim a public production AI service exists. AI Q&A currently requires a local self-hosted backend configured at build time.

## Implemented in the mobile MVP branch
- Flutter application shell and branded dark scanner interface.
- Live QR and common barcode scanning using `mobile_scanner`.
- Flashlight and camera switching controls.
- QR payload classification for web, Wi-Fi, contact, email, phone, and text.
- Safe website opening through an explicit user action.
- Wi-Fi QR credentials are fully masked in the UI, not read aloud, not shared by default, and excluded from local history.
- Local scan history with delete and clear controls.
- Copy, share, and native text-to-speech actions.
- Optional, user-consented Open Food Facts lookup for supported retail product barcodes.
- Contextual Ask AI UI and a local Ollama + FastAPI backend using Qwen3 1.7B.
- Android and iOS native project scaffolding generated and committed.
- `pubspec.lock` generated and committed by CI.
- Windows PowerShell and macOS/Linux platform bootstrap scripts retained for regeneration when needed.

## Technology selection
- Flutter is selected for the cross-platform mobile app.
- `mobile_scanner` is selected for the first MVP scanner integration because it exposes a custom app-owned UI across Android and iOS. Its native engines are Android CameraX/ML Kit and iOS AVFoundation/Apple Vision.
- The plugin is BSD-3-Clause. Native ML Kit and Apple Vision are proprietary SDKs; this is a documented pragmatic trade-off, not an all-open-source scanner stack.
- The Material UI is migrated to Flutter's standalone `material_ui` package.
- SharedPreferences is used only for non-critical local history.
- Open Food Facts lookup is opt-in and category-limited.
- Qwen3 1.7B through Ollama is the local AI development model candidate. Model quality and runtime performance have not yet been measured on target hardware.

## Automated validation — passed
GitHub Actions run: https://github.com/chandravadiyaDeep/menucard/actions/runs/46222218757

- Android: dependency resolution, Dart formatting, static analysis, unit tests, and debug APK build all passed.
- iOS: native scaffold generation, dependency resolution, and no-code-sign build passed.
- Backend: Python compilation and backend unit tests passed.
- Android debug APK artifact was uploaded as `scanwise-android-debug` (approximately 178 MiB; debug build, not a store release).
- The CI workflow committed the generated Android/iOS project folders and dependency lockfile to the feature branch.

## Not yet complete
- Physical Android and iPhone camera tests (permissions, lifecycle, torch, focus, low light, damaged codes, rotation, and scan de-duplication).
- AI inference runtime test with Ollama/Qwen3 on a real development machine; quality, latency, and resource use remain unmeasured.
- Secure production AI endpoint with HTTPS, authentication, rate limits, monitoring, and abuse controls.
- Wider category catalogues, including validated India-specific sources.
- Gallery image scanning and manual barcode entry.
- Localizations and language selection.
- App icon, final brand/name, accessibility and UX audit.
- Android release signing, iOS signing, Play Store/App Store assets and submission.
- Complete legal privacy policy and store privacy declarations.

## Repository reset caveat
The previous MenuCard product content was removed from the main branch by a reset commit. Other branches, tags, releases, release assets, and historical Git commits may still contain the old project. Their cleanup was not completed through the available GitHub connection.

## Working rules
1. Do not bring back restaurant, cinema, table, seat, or menu requirements.
2. Do not claim a feature is tested unless an actual test ran.
3. Keep raw decoded data, external catalogue facts, and AI-generated interpretation distinct.
4. Keep camera frames on-device; require user action before sending scan content to a remote AI provider.
5. Ask consent before external product lookup.
6. Never automatically open a URL or act on a QR payload.
7. Keep sensitive Wi-Fi payloads out of history and default share/AI/TTS context.
8. Record software, model, and dataset licenses before adoption.
9. Do not ship secrets in the mobile binary.
10. Record remaining manual steps explicitly.

## Next step
Install the debug APK on a physical Android phone and complete the scanner test matrix. Then test iOS on a physical iPhone. Evaluate the local AI model and only then plan a secured production inference deployment.
