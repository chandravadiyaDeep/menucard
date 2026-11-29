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

with open(path, "wb") as target:
    plistlib.dump(data, target)

print("Added iOS camera permission description.")
PY

echo "Native Android and iOS scaffolding generated."
echo "Next: flutter pub get && flutter analyze && flutter test"
