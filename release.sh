#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" Info.plist)
TAG="v${VERSION}"

if git rev-parse "$TAG" >/dev/null 2>&1; then
    echo "Tag $TAG already exists. Bump CFBundleShortVersionString in Info.plist first." >&2
    exit 1
fi

echo "Releasing $TAG..."

./build.sh

rm -rf dist
mkdir -p dist
ditto -c -k --sequesterRsrc --keepParent ZscalerCheckinator.app "dist/ZscalerCheckinator-${VERSION}-macOS.zip"
cp ZscalerCheckinator "dist/ZscalerCheckinator"

git tag -a "$TAG" -m "$TAG"
git push origin "$TAG"

NOTES_FILE=$(mktemp)
trap 'rm -f "$NOTES_FILE"' EXIT

cat > "$NOTES_FILE" <<EOF
## Stažení

- **ZscalerCheckinator-${VERSION}-macOS.zip** – appka (\`.app\`), rozzipuj a spusť
- **ZscalerCheckinator** – samostatný jednosouborový binary, bez zipu

Jen Apple Silicon (arm64). Appka je ad-hoc podepsaná, ne notarizovaná – při prvním spuštění pravým klikem → Open → Open Anyway (Gatekeeper varování).
EOF

gh release create "$TAG" \
    "dist/ZscalerCheckinator-${VERSION}-macOS.zip" \
    "dist/ZscalerCheckinator" \
    --title "$TAG" \
    --notes-file "$NOTES_FILE" \
    < /dev/null

echo "Released $TAG: https://github.com/bart9k/zscaler-checkinator/releases/tag/${TAG}"
