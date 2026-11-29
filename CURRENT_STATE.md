# Current State

**Last updated:** 2026-11-29  
**Project phase:** Mobile MVP implementation and CI validation  
**Positioning:** AI-powered universal information scanner  
**Working name:** ScanWise (temporary; not final)  
**Initial platforms:** Android + iOS  
**Implementation branch:** `feature/scanwise-mobile-mvp`

## Confirmed direction
- Product promise: scan something, understand it, ask questions about it, and listen to the answer.
- Initial platforms: Android and iOS.
- Open-source-first, with proprietary SDK trade-offs documented.
- Keep the camera experience owned by the app and scanner providers replaceable.
- Do not claim AI Q&A is available until a real model service is implemented and deployed.

## Implemented in the mobile MVP branch
- Flutter application shell and branded dark scanner interface.
- Live QR and common barcode scanning using `mobile_scanner`.
- Flashlight and camera switching controls.
- QR payload classification for web, Wi-Fi, contact, email, phone, and text.
- Safe website opening through an explicit user action.
- Wi-Fi password masking; Wi-Fi QR scans are not persisted in history.
- Local scan history with delete and clear controls.
- Copy, share, and native text-to-speech actions.
- Optional, user-consented Open Food Facts lookup for supported retail product barcodes.
- Contextual Ask AI UI and a local Ollama + FastAPI backend using Qwen3 1.7B.
- Unit tests for the classifier and scan-record serialization.
- Android/iOS CI workflows and platform bootstrap scripts.

## Technology selection
- Flutter is selected for the cross-platform mobile app.
- `mobile_scanner` is selected for the first MVP scanner integration because it exposes a custom app-owned UI across Android and iOS. Its native engines are Android CameraX/ML Kit and iOS AVFoundation/Apple Vision.
- The plugin is BSD-3-Clause. Native ML Kit and Apple Vision are proprietary SDKs; this is a documented pragmatic trade-off, not an all-open-source scanner stack.
- The package supports image analysis, scan overlays, torch, and common code formats; actual device performance remains to be validated.
- SharedPreferences is used only for non-critical local history.
- Open Food Facts lookup is opt-in and category-limited.

## Validation status
- Source files and CI workflow committed to the feature branch.
- CI run has been triggered for Android analysis/test/APK build and iOS no-code-sign build.
- No successful build or test result is claimed yet; CI is still being checked.
- No physical Android or iPhone camera test has been performed.
- No release APK or IPA has been published.

## Not yet complete
- Validate local AI backend on a real machine and evaluate answer quality/latency.
- Secure production AI inference endpoint with authentication, HTTPS, rate limits, and monitoring.
- Gallery image scanning and manual barcode entry.
- Wider category catalogues, including validated India-specific sources.
- Localizations and language selection.
- App icon, final brand/name, accessibility and UX audit.
- Device matrix tests for camera lifecycle, focus, low light, damaged codes, and multiple codes.
- Secure production backend, auth, rate limits, monitoring, and privacy/legal review if AI is deployed.
- Android release signing, iOS signing, Play Store/App Store assets and submission.

## Repository reset caveat
The previous MenuCard product content was removed from the main branch by a reset commit. Other branches, tags, releases, release assets, and historical Git commits may still contain the old project. Their cleanup was not completed through the available GitHub connection.

## Working rules
1. Do not bring back restaurant, cinema, table, seat, or menu requirements.
2. Do not claim a feature is tested unless an actual test ran.
3. Keep raw decoded data, external catalogue facts, and AI-generated interpretation distinct.
4. Keep camera frames on-device; require user action before sending scan content to a remote AI provider.
5. Ask consent before external product lookup.
6. Never automatically open a URL or act on a QR payload.
7. Keep sensitive Wi-Fi payloads out of history.
8. Record software, model, and dataset licenses before adoption.
9. Do not ship secrets in the mobile binary.
10. Record remaining manual steps explicitly.

## Next step
Resolve CI findings, obtain a successful Android APK build and iOS no-code-sign build, then test the APK on physical Android devices. After the scanner MVP is stable, implement and secure the AI question-answering service.
