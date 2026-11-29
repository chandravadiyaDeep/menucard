# ScanWise Privacy Summary

**Status:** MVP data-flow disclosure, not legal advice or a substitute for a jurisdiction-specific privacy policy.

## Data processed on the device
- Camera frames are supplied to the native scanner engine for QR/barcode detection.
- Decoded content is displayed in the app.
- Non-Wi-Fi scan history is stored locally using platform preferences.
- Wi-Fi QR payloads are not stored because they may contain network passwords.
- Read-aloud uses the device's installed speech engine.

## External services
### Open Food Facts (optional)
- Product lookup is not automatic.
- The user must press the food catalogue lookup action.
- The barcode identifier is sent to the Open Food Facts API.
- Camera frames, photo library content, and unrelated scan payloads are not sent by this feature.
- Returned catalogue data may be incomplete or incorrect. The package/product label remains the authoritative source.
- Open Food Facts data is community-contributed; review its current terms, API policy, and attribution requirements.

## Sharing and website navigation
- Sharing is initiated by the user through the operating system share sheet.
- Website URLs are never opened automatically.
- The app only offers an external open action for HTTP and HTTPS URLs.
- Scanning a QR code does not initiate calls, connect to Wi-Fi, add contacts, create calendar events, or start payments.

## Accounts, analytics, and cloud sync
- The MVP has no account system.
- The MVP does not sync history to a cloud service.
- No analytics or advertising SDK is intentionally included in the current dependency list.
- AI processing is not yet implemented.

## User controls
- Users can delete individual history items or clear all local history.
- Uninstalling the app removes app-local data according to the platform's storage behavior.

## Before public release
- Publish a complete privacy policy and contact details.
- Review the latest privacy/data collection declarations for every native SDK and dependency.
- Review Open Food Facts' current API and data licensing terms.
- Complete Google Play Data safety and Apple App Privacy declarations accurately.
- Add an explicit AI data disclosure and consent flow before enabling remote AI.


## Optional local AI assistant
- The app can send the current scan preview and the user's question to the AI endpoint explicitly configured in the build.
- The request is made only after the user submits a question in the Ask AI sheet.
- Wi-Fi QR passwords are masked before scan context is sent to the AI endpoint.
- The included self-hosted backend is intended for local development. If a different endpoint is configured, the operator of that endpoint receives the submitted scan context and question.
- Do not configure an untrusted endpoint. Do not send sensitive QR payloads.
