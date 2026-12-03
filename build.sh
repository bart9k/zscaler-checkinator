#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release

APP="ZscalerCheckinator.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$APP/Contents/Library/LaunchAgents"
cp .build/release/ZscalerCheckinator "$APP/Contents/MacOS/ZscalerCheckinator"
cp Info.plist "$APP/Contents/Info.plist"
cp icon/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
cp LaunchAgent/io.github.bart9k.zscalercheckinator.plist "$APP/Contents/Library/LaunchAgents/"

# SMAppService (autostart) needs a signature with a real Team Identifier —
# ad-hoc signing ("-") makes launchd refuse to spawn the job (EX_CONFIG).
# A free, unpaid Apple Developer account is enough: Xcode's "Apple
# Development" certificate already carries a Team ID. Falls back to ad-hoc
# if no such certificate is found (app still works, just without autostart).
SIGN_IDENTITY=$(security find-identity -v -p codesigning 2>/dev/null | grep -m1 "Apple Development" | awk '{print $2}')
SIGN_IDENTITY="${SIGN_IDENTITY:--}"
codesign --force --deep --sign "$SIGN_IDENTITY" "$APP"

# Standalone single-file binary for sharing (no .app bundle needed)
cp .build/release/ZscalerCheckinator ./ZscalerCheckinator
codesign --force --sign "$SIGN_IDENTITY" ./ZscalerCheckinator

echo "Built $APP and standalone ./ZscalerCheckinator (signed: $SIGN_IDENTITY)"
