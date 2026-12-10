#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
VERSION=${VERSION:-$(sed -n 's/.*\.version = "\([^"]*\)".*/\1/p' build.zig.zon | head -1)}
export VERSION
# Native x86_64 builder required; Docker can emulate it on other hosts.
docker buildx build --platform linux/amd64 --progress=plain \
    --file packaging/linux-compat/Dockerfile --target artifacts \
    --build-arg "BANANAFLIX_BUILD_CACHE_KEY=local-$(date +%s)" \
    --secret id=bananaflix_tmdb,env=BANANAFLIX_TMDB_TOKEN --secret id=bananaflix_omdb,env=BANANAFLIX_OMDB_KEY \
    --output type=local,dest=compat-artifacts .
if [ ! -x ./nfpm ]; then
    curl -fL --retry 3 https://github.com/goreleaser/nfpm/releases/download/v2.41.3/nfpm_2.41.3_Linux_x86_64.tar.gz -o /tmp/bananaflix-nfpm.tar.gz
    tar -xzf /tmp/bananaflix-nfpm.tar.gz nfpm
fi
./nfpm package -f packaging/linux-compat/nfpm.yaml -p deb -t "bananaflix_${VERSION}_compat_amd64.deb"
# Complete corresponding source: upstream archives, app source and recipe.
mkdir -p compat-artifacts/sources/bananaflix
# Exclude output, native objects and local/VCS configuration from app sources.
git archive HEAD | tar -x -C compat-artifacts/sources/bananaflix
cp -R packaging/linux-compat compat-artifacts/sources/bananaflix/packaging/
tar -C compat-artifacts/sources -czf "bananaflix-${VERSION}-linux-compat-sources.tar.gz" .
