#!/usr/bin/env bash
set -euo pipefail

# Generate native Flutter platform scaffolding without overwriting app source files.
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TEMP_DIR"' EXIT

if [[ -e "$ROOT_DIR/android" || -e "$ROOT_DIR/ios" ]]; then
  echo "Android or iOS platform folder already exists. Refusing to overwrite it."
  exit 1
fi

flutter create \
  --platforms=android,ios \
  --org=com.scanwise \
  --project-name=scanwise \
  "$TEMP_DIR/native"

cp -R "$TEMP_DIR/native/android" "$ROOT_DIR/android"
cp -R "$TEMP_DIR/native/ios" "$ROOT_DIR/ios"

# Permit cleartext only to the Android emulator host bridge for local AI development.
# Production endpoints must use HTTPS.
python3 - "$ROOT_DIR/android/app/src/main/AndroidManifest.xml" "$ROOT_DIR/android/app/src/main/res/xml/network_security_config.xml" <<'PY'
import pathlib
import sys

manifest_path = pathlib.Path(sys.argv[1])
manifest = manifest_path.read_text(encoding="utf-8")
manifest = manifest.replace(
    "<application",
    '<application android:networkSecurityConfig="@xml/network_security_config"',
    1,
)
manifest_path.write_text(manifest, encoding="utf-8")

config_path = pathlib.Path(sys.argv[2])
config_path.parent.mkdir(parents=True, exist_ok=True)
config_path.write_text("""<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <domain-config cleartextTrafficPermitted="true">
        <domain includeSubdomains="false">10.0.2.2</domain>
    </domain-config>
</network-security-config>
""", encoding="utf-8")
PY

# Add a clear iOS camera permission explanation to the generated app plist.
python3 - "$ROOT_DIR/ios/Runner/Info.plist" <<'PY'
import plistlib
import sys

path = sys.argv[1]
with open(path, "rb") as source:
    data = plistlib.load(source)

data["NSCameraUsageDescription"] = (
    "ScanWise uses your camera to scan QR codes and barcodes on your device."
)
data.setdefault("NSAppTransportSecurity", {})["NSAllowsLocalNetworking"] = True
data["NSLocalNetworkUsageDescription"] = (
    "ScanWise can connect to a self-hosted AI service on your local network when you configure one."
)

with open(path, "wb") as target:
    plistlib.dump(data, target)

print("Added iOS camera permission description.")
PY

echo "Native Android and iOS scaffolding generated."
echo "Next: flutter pub get && flutter analyze && flutter test"
