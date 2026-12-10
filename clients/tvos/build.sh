#!/bin/sh
# Build an unsigned tvOS .app bundle. Distribution to the App Store requires an
# Apple developer certificate, provisioning and App Store review.
set -eu
cd "$(dirname "$0")"
command -v xcodegen >/dev/null || { echo "xcodegen is required"; exit 1; }
xcodegen generate --spec project.yml
xcodebuild -project BananaFlixTV.xcodeproj -derivedDataPath build -scheme BananaFlixTV -configuration Release \
  -sdk appletvos -destination 'generic/platform=tvOS' CODE_SIGNING_ALLOWED=NO build
APP=$(find build -name 'BananaFlixTV.app' -type d | head -1)
[ -n "$APP" ] || { echo "BananaFlixTV.app not found"; exit 1; }
OUT=$(cd .. && pwd)/BananaFlix-tvos-unsigned.zip
rm -f "$OUT"
ditto -c -k --keepParent "$APP" "$OUT"
echo "built $OUT"
