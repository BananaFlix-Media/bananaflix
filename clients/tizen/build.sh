#!/bin/sh
# Build an unsigned Tizen .wgt (zip) for sideloading. Store signing requires a
# Samsung author certificate and is intentionally outside this script.
set -eu
cd "$(dirname "$0")"
python3 ../tv_setup.py . tizen
rm -f ../BananaFlix-tizen-unsigned.wgt
zip -q -r ../BananaFlix-tizen-unsigned.wgt config.xml index.html icon.png
echo "built $(cd .. && pwd)/BananaFlix-tizen-unsigned.wgt"
