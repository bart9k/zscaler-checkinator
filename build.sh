#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release

APP="ZscalerCheckinator.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp .build/release/ZscalerCheckinator "$APP/Contents/MacOS/ZscalerCheckinator"
cp Info.plist "$APP/Contents/Info.plist"
cp icon/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

codesign --force --deep --sign - "$APP"

# Standalone single-file binary for sharing (no .app bundle needed)
cp .build/release/ZscalerCheckinator ./ZscalerCheckinator
codesign --force --sign - ./ZscalerCheckinator

echo "Built $APP and standalone ./ZscalerCheckinator"
