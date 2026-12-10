#!/bin/sh
# Build the unsigned Roku channel package (zip). Store signing requires a Roku
# developer account and signing key and is intentionally outside this script.
set -eu
cd "$(dirname "$0")"
OUT=$(cd .. && pwd)/BananaFlix-roku-unsigned.zip
rm -f "$OUT"
zip -q -r "$OUT" manifest source components icon.png
echo "built $OUT"
