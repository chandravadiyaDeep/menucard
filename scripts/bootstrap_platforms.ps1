$ErrorActionPreference = "Stop"

# Generate native Flutter platform scaffolding without overwriting app source files.
$RootDir = Split-Path -Parent $PSScriptRoot
$TempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("scanwise-native-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $TempDir | Out-Null

try {
    if ((Test-Path (Join-Path $RootDir "android")) -or (Test-Path (Join-Path $RootDir "ios"))) {
        throw "Android or iOS platform folder already exists. Refusing to overwrite it."
    }

    flutter create --platforms=android,ios --org=com.scanwise --project-name=scanwise (Join-Path $TempDir "native")
    Copy-Item -Recurse (Join-Path $TempDir "native/android") (Join-Path $RootDir "android")
    Copy-Item -Recurse (Join-Path $TempDir "native/ios") (Join-Path $RootDir "ios")

    # Add the iOS camera permission explanation using Python's plist parser.
    $PlistPath = Join-Path $RootDir "ios/Runner/Info.plist"
    @'
import plistlib
import sys

path = sys.argv[1]
with open(path, "rb") as source:
    data = plistlib.load(source)

data["NSCameraUsageDescription"] = "ScanWise uses your camera to scan QR codes and barcodes on your device."

with open(path, "wb") as target:
    plistlib.dump(data, target)
'@ | python - $PlistPath

    Write-Host "Native Android and iOS scaffolding generated."
    Write-Host "Next: flutter pub get; flutter analyze; flutter test"
}
finally {
    Remove-Item -Recurse -Force $TempDir -ErrorAction SilentlyContinue
}
