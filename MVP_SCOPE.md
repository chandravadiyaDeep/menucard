# MVP Scope and Release Gates

## Product promise
Scan something, understand it, and listen to the result.

## MVP included
- Android and iOS Flutter application.
- Branded live camera scanner.
- QR and common retail barcode decoding.
- Local QR payload classification.
- Explicit user-controlled HTTP(S) website opening.
- Local scan history with delete and clear controls.
- Wi-Fi payload password masking and history exclusion.
- Copy, share, and device read-aloud.
- Opt-in Open Food Facts lookup for food product identifiers.
- Automated unit tests and Android/iOS CI build workflows.

## Deliberately excluded from this first build
- Public production AI hosting, authentication, and AI usage billing. The MVP includes a contextual chat UI and a local self-hosted development backend.
- General product catalogue coverage across all categories.
- Product authenticity, safety, or medical claims.
- Login, cloud history, and account synchronization.
- Ads, subscriptions, and payments.
- Gallery image scanning and manual barcode entry.
- Store publication and release signing.

## Release gates

### Gate 1 — Build integrity
- [x] Android CI: dependency resolution, format, analyze, unit tests, debug APK.
- [x] iOS CI: dependency resolution and no-code-sign build.
- [x] Resolve all warnings and failures found by the latest CI run.
- [x] Commit generated Android/iOS native scaffolding and dependency lockfile.

### Gate 2 — Physical device validation
- [ ] Android phone: permission denial/grant, camera lifecycle, flashlight, camera switch.
- [ ] iPhone: camera permission, preview, lifecycle, flashlight, navigation.
- [ ] QR samples: HTTPS, HTTP, plain text, Wi-Fi, vCard, email, phone, malformed content.
- [ ] Barcodes: EAN-13, EAN-8, UPC-A, UPC-E, Code 128, Data Matrix, PDF417, Aztec.
- [ ] Difficult conditions: glare, low light, blur, rotation, damaged print, close/far distance.
- [ ] Verify scan de-duplication and history behavior.

### Gate 3 — Data and privacy
- [ ] Confirm Open Food Facts lookup is opt-in and only transmits the barcode identifier.
- [ ] Confirm no camera frames are uploaded.
- [ ] Confirm Wi-Fi QR data is not persisted or read aloud unmasked.
- [ ] Verify source attribution and current data/API license requirements.

### Gate 4 — AI product capability
- [x] Add a self-hostable Ollama + FastAPI inference service.
- [x] Add contextual Ask AI UI with explicit user submission.
- [x] Treat scanned content as untrusted data in the system prompt.
- [x] Select Qwen3 1.7B as the initial local model candidate (Apache-2.0 model card).
- [ ] Run the model and measure answer quality, latency, and resource use on the target development machine.
- [ ] Add authentication, rate limits, HTTPS, monitoring, and secure deployment before any public endpoint.
- [ ] Never embed provider secrets in the mobile app.

### Gate 5 — Store release
- [ ] Final product name, logo, app icon, and screenshots.
- [ ] Accessibility and localization review.
- [ ] Android signing configuration and release AAB.
- [ ] Apple Developer account, signing, and App Store archive.
- [ ] Privacy policy, store declarations, support contact, and store listing.
- [ ] Beta test on a representative device matrix.

A release is not "ready" until all required gates for the chosen release channel are completed. Passing CI alone does not prove camera behavior on physical devices.
