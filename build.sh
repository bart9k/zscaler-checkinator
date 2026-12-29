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

# Always ad-hoc: a developer certificate embeds its owner's name and e-mail
# in the signature, and this app is distributed publicly.
codesign --force --deep --sign - "$APP"

# Standalone single-file binary for sharing (no .app bundle needed)
cp .build/release/ZscalerCheckinator ./ZscalerCheckinator
codesign --force --sign - ./ZscalerCheckinator

# Fail if any certificate ended up in the output.
for item in "$APP" ./ZscalerCheckinator; do
    info=$(codesign -dvv "$item" 2>&1)
    if grep -q '^Authority=' <<<"$info" || ! grep -q '^Signature=adhoc' <<<"$info"; then
        echo "$item is not ad-hoc signed, refusing to continue." >&2
        exit 1
    fi
done

echo "Built $APP and standalone ./ZscalerCheckinator (ad-hoc signed)"
