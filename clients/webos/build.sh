#!/bin/sh
# Build an unsigned webOS .ipk (ar archive). Store signing requires an LG
# developer certificate and is intentionally outside this script.
set -eu
cd "$(dirname "$0")"
python3 ../tv_setup.py . webos
OUT=$(cd .. && pwd)/BananaFlix-webos-unsigned.ipk
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/control" "$work/data"
printf 'Package: org.bananaflix.app\nVersion: 0.10.1\nArchitecture: all\nMaintainer: BananaFlix contributors\nDescription: BananaFlix universal media ecosystem for LG webOS\n' > "$work/control/control"
( cd "$work/control" && tar -czf ../control.tar.gz . )
cp appinfo.json index.html icon.png largeIcon.png "$work/data/"
( cd "$work/data" && tar -czf ../data.tar.gz . )
printf '2.0\n' > "$work/debian-binary"
rm -f "$OUT"
( cd "$work" && ar rcs "$OUT" debian-binary control.tar.gz data.tar.gz )
echo "built $OUT"
