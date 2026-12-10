<div align="center">

<img src="assets/brand/ícone.png" width="132" alt="BananaFlix icon: a banana wearing 3D glasses" />

# BananaFlix

### One app for films, series, anime, live TV, music, podcasts, audiobooks, books, manga and comics.

**Universal · modular · local-first · open source · multiplatform**

[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-FFD60A?style=flat-square)](LICENSE)
[![Core: OpalPlayer](https://img.shields.io/badge/core-OpalPlayer%200.9.10-8B5CF6?style=flat-square)](https://github.com/OpalPlayer/OpalPlayer)
[![Platforms](https://img.shields.io/badge/platforms-Windows%20%7C%20macOS%20%7C%20Linux%20%7C%20Android%20%7C%20iOS%20%7C%20TV-00A8E8?style=flat-square)](#platforms)
[![Status](https://img.shields.io/badge/status-pre--release-FF4D4D?style=flat-square)](docs/release/RELEASE_READINESS.md)

[Vision](#vision) · [What works today](#what-works-today) · [Platforms](#platforms) · [Install](#install) · [Build](#build-from-source) · [API and SDK](#api-and-sdk) · [Docs](#documentation) · [Credits](#credits-and-license)

</div>

<div align="center">
<img src="assets/brand/mascote.png" width="360" alt="BananaFlix mascot: a banana in a red cinema chair with popcorn, 3D glasses and a neon ring" />
<br />
<sub><b>The BananaFlix mascot.</b> Cinema chair, popcorn, 3D glasses and the blue/purple neon ring are part of the official identity.</sub>
</div>

## Vision

BananaFlix is a **universal media ecosystem**, not a single-purpose video player. It
brings four families of media into one coherent, local-first application:

| Family | Domains |
| --- | --- |
| **Watch** | Films, series, anime, documentaries, personal videos, IPTV/live TV, authorized online video |
| **Listen** | Music libraries, radio, podcasts, audiobooks |
| **Read** | EPUB/PDF books, novels, manga, comics, webcomics |
| **Connect** | Local libraries, network shares, Audiobookshelf, Kavita, Komga, Jellyfin, Plex, OPDS |

One search, one library, one history, one set of profiles and one settings surface.
Each domain keeps the controls its medium actually needs: a player for video, a
reader for books and comics, a queue and sleep timer for audio.

The product is **local-first**. No BananaFlix account, server or subscription is
required for the core experience. Optional integrations and synchronization are
explicit opt-ins.

## Built on OpalPlayer

BananaFlix is a **fork of [OpalPlayer](https://github.com/OpalPlayer/OpalPlayer)**, a
native GPL-3.0 media application written in Zig with dvui, libmpv, SDL2, libtorrent
and SQLite. The fork preserves the upstream Git history and the native playback
core. BananaFlix is the product identity; OpalPlayer is the technological core.

- Upstream baseline: **OpalPlayer v0.9.10**, commit `a56c777f`.
- Full upstream history is preserved; `upstream` remains configured for future sync.
- Attribution, copyright and third-party notices are preserved in
  [`NOTICE`](NOTICE), [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) and
  [`docs/licensing/LICENSING_AND_ATTRIBUTION.md`](docs/licensing/LICENSING_AND_ATTRIBUTION.md).

See [ADR-0001](docs/decisions/ADR/0001-fork-and-preserve-opalplayer-core.md) for the fork
decision and [docs/quality/GIT_PROVENANCE_AUDIT.md](docs/quality/GIT_PROVENANCE_AUDIT.md)
for the authorship audit.

## What works today

The status vocabulary is strict: **implemented** means code exists and is wired;
**tested** means the relevant suite passed in the recorded environment; **validated**
means it was exercised on the target platform. Plans are never listed as shipped.

| Area | State | Evidence |
| --- | --- | --- |
| Native playback core (mpv, torrents, subtitles, casting) | **Inherited / tested upstream** | `src/player/`, upstream CI |
| Universal search, library, history, queue, profiles | **Inherited / tested upstream** | `src/services/`, `src/core/` |
| Films, series, anime, live TV, YouTube, music, podcasts, audiobooks, books, manga, comics | **Inherited** | Domain modules under `src/services/`, `engines/` |
| Audiobookshelf, Kavita, Komga, Jellyfin, Plex, OPDS adapters | **Inherited** | `src/services/*_pure.zig`, connection UI |
| Plugin engine (executable + Lua, content trust, permission grants) | **Inherited** | `src/services/plugins.zig`, `plugin_permissions_pure.zig` |
| Signed add-on repositories (Ed25519) | **Inherited** | `addon_repo_pure.zig` |
| **BananaFlix identity** (icon, mascot, window, About, packaging) | **Implemented** | `assets/brand/`, `src/main.zig` |
| **Brazilian Portuguese UI** | **Implemented** | `src/core/locales/pt_br.zig` |
| **Python source/plugin SDK + `bfx` CLI** | **Implemented, tested** | `sdk/python/`, `tests/sdk/` |
| **Registry schemas, index and publishing policy** | **Implemented** | `registry/` |
| **Versioned `/api/v1` facade + OpenAPI** | **Implemented, smoke-tested** | `src/services/api_v1_pure.zig`, `api/openapi/v1.json` |
| Desktop packages | **Built in CI; signing/notarization external** | `.github/workflows/` |
| Android, iOS and TV clients | **Implemented; unsigned/preview packages; device validation external** | `mobile/`, `clients/` |

> **Pre-release honesty.** This repository is the foundation release of a new
> product and v0.10.0 is marked as a pre-release because signing/store/hardware
> validation remains external. The inherited media surface is broad, but BananaFlix has not yet
> validated every platform, signed every package, or completed an external
> security review. Read
> [docs/release/RELEASE_READINESS.md](docs/release/RELEASE_READINESS.md) before
> installing or distributing a build.

## Categories and features

- **Universal search and catalog:** query every enabled source, rank results,
  preserve source labels and open details without losing context.
- **Playback:** libmpv video/audio, torrent streaming, subtitles, audio tracks,
  casting, watch parties and resume state.
- **Reading:** EPUB/PDF, manga, comics and webcomics with dedicated readers.
- **Live TV:** IPTV playlists, EPG, recording hooks and source validation.
- **Music and audio:** local libraries, radio, podcasts, audiobooks and queues.
- **Libraries and servers:** Jellyfin, Plex, Audiobookshelf, Kavita, Komga and OPDS.
- **Extensibility:** executable source/plugin protocol, Lua plugin path,
  permission grants, signed registries and a Python SDK.
- **Local AI:** optional on-device assistant, voice control, captions and
  recommendations; no mandatory cloud dependency.
- **Web companion:** LAN/loopback web UI, PWA install, browser extension and
  device pairing.
- **TV clients:** Tizen, webOS, Roku and tvOS shells around the TV-mode UI.
- **Privacy:** no telemetry, no BananaFlix account and local SQLite state.

## Architecture

```
┌────────────────────────────────────────────────────────────────────┐
│ Clients: desktop (Zig/dvui) · web companion · Android · iOS · TV  │
├────────────────────────────────────────────────────────────────────┤
│ BananaFlix product layer                                           │
│  identity · pt-BR i18n · API v1 facade · registry · SDK · docs     │
├────────────────────────────────────────────────────────────────────┤
│ Universal services (inherited, preserved)                          │
│  catalog · sources · resolver · plugins · libraries · metadata     │
│  playback · reading · localization · updates · device/sync         │
├────────────────────────────────────────────────────────────────────┤
│ OpalPlayer core: libmpv · libtorrent · SQLite · SDL2 · dvui        │
└────────────────────────────────────────────────────────────────────┘
```

The BananaFlix layer never replaces the playback core. Readers for books/comics
are separate adapters; music and audio use the core's audio paths. Details:
[`docs/architecture/TECHNICAL_ARCHITECTURE.md`](docs/architecture/TECHNICAL_ARCHITECTURE.md)
and [`docs/architecture/MODULE_ARCHITECTURE.md`](docs/architecture/MODULE_ARCHITECTURE.md).

## Platforms

| Platform | Architectures | State |
| --- | --- | --- |
| Linux | x86_64, arm64 | AppImage/DEB/RPM/tar; x86_64 and arm64 workflows |
| Windows | x86_64; arm64 experimental | MSI/portable zip; ARM64 workflow experimental |
| macOS | Apple Silicon; Intel workflow experimental | App zip/DMG; signing/notarization pending |
| Android / tablets (preview) | arm64-v8a | APK/AAB; debug-signed unless keystore secrets exist |
| Android TV / Google TV / Fire TV | arm64-v8a | Leanback-enabled APK; D-pad/device validation pending |
| iOS / iPadOS | arm64 | Unsigned IPA; Apple signing required |
| Samsung Tizen | web app package | `.wgt` built; Samsung certificate/store pending |
| LG webOS | web app package | `.ipk` built; LG certificate/store pending |
| Apple tvOS | arm64 | Unsigned app zip; Apple signing required |
| Roku | SceneGraph channel | unsigned zip; Roku signing/device pending |
| Raspberry Pi | arm64 (64-bit OS) | Linux ARM64 tarball/DEB/RPM path; hardware validation pending |

The full evidence matrix is [`docs/quality/PLATFORM_MATRIX.md`](docs/quality/PLATFORM_MATRIX.md).
No platform is called "supported" only because code exists. Store publication is a
separate step from a GitHub Release asset.

## Install

A **v0.10.0 unsigned validation pre-release** is published with the platform
artifacts built in this cycle. Download the asset for your platform from
[GitHub Releases](https://github.com/BananaFlix-Media/bananaflix/releases) and
verify it against `SHA256SUMS.txt`.

```sh
# Linux: AppImage, DEB or RPM (x86_64/arm64)
chmod +x BananaFlix-*.AppImage && ./BananaFlix-*.AppImage
sudo apt install ./bananaflix_*_amd64.deb

# macOS: app zip or DMG
unzip BananaFlix-*-macos-*.app.zip
open BananaFlix.app

# Windows: MSI or portable zip
# Android: sideload the APK; allow unknown sources for that installer only.
# iOS: unsigned IPA requires your own sideloading/signing tool.
# TV: see docs/platforms/ for each vendor's unsigned package procedure.
```

Platform guides: [Windows](docs/installation/windows/README.md) ·
[Linux](docs/installation/linux/README.md) ·
[macOS](docs/installation/macos/README.md) ·
[Android](docs/installation/android/README.md) ·
[iOS](docs/installation/ios/README.md) ·
[TV](docs/installation/tv/README.md).

## Runtime floors

The inherited core is tested against libmpv **0.34** or newer, glibc 2.38 for
standard Linux builds (the compatibility package targets glibc 2.31+), and
libtorrent-rasterbar **2.0.22** or newer. Older hosts should use the
compatibility package or build from source.

## Build from source

Requirements:

- **Zig 0.17.0**
- Linux desktop: SDL2, libmpv, libtorrent-rasterbar, SQLite, X11/Xext, PulseAudio development headers
- macOS: Xcode command line tools + Homebrew dependencies
- Windows: MSYS2/MINGW64 with SQLite, libmpv, libtorrent

```sh
git clone https://github.com/BananaFlix-Media/bananaflix
cd bananaflix
zig build -Doptimize=ReleaseFast        # desktop
zig build -Dheadless=true              # server / web UI, no GUI link
zig build test                         # unit and feature tests
```

Packaging scripts live in `packaging/`; release automation is in
`.github/workflows/release.yml`. The Ubuntu CI image installs the full development
set, which a minimal workstation may not have.

## API and SDK

The local automation API is served on loopback with a bearer token stored at
`<config>/api.token` (owner-readable). The stable versioned facade is `/api/v1`:

```sh
curl -H "Authorization: Bearer $(cat ~/.config/bananaflix/api.token)" \
  http://127.0.0.1:41595/api/v1/meta
```

The OpenAPI contract is [`api/openapi/v1.json`](api/openapi/v1.json); versioning
rules are in [`docs/api/API_VERSIONING.md`](docs/api/API_VERSIONING.md). API
reference, authentication and error guides are in [`docs/api/`](docs/api/).

The Python SDK validates manifests, computes deterministic digests, builds registry
indexes and verifies Ed25519-signed envelopes:

```sh
python3 -m pip install -e sdk/python
bfx init ./my-source --id app.example.my-source --name "My source" --category movies
bfx validate ./my-source
bfx test ./my-source --query bunny
```

- SDK: [`sdk/python/`](sdk/python/)
- Working example: [`examples/plugins/bananaflix-hello/`](examples/plugins/bananaflix-hello/)
- Schemas: [`registry/schemas/`](registry/schemas/)
- Contract: [`docs/PLUGIN_SOURCE_SDK.md`](docs/PLUGIN_SOURCE_SDK.md)
- Publishing policy: [`registry/policies/PUBLISHING.md`](registry/policies/PUBLISHING.md)

Plugins are **not** implicitly trusted. The host requires content approval and
explicit permission grants; registry listing is discovery, not endorsement.

## From your phone

Set **Settings → Web UI → Network** to **LAN**, then scan the QR code shown in
Settings → Web UI. It opens the web companion and carries a one-time setup code
in the URL fragment. The code never appears in the server's request log.

## Documentation

Start at [docs/index.md](docs/index.md). Highlights:

- [Getting started](docs/getting-started/README.md) · [User guide](docs/user-guide/README.md)
- [Architecture](docs/architecture/TECHNICAL_ARCHITECTURE.md) · [ADRs](docs/decisions/ADR/)
- [API](docs/api/README.md) · [SDK](docs/sdk/README.md) · [Plugins](docs/plugins/README.md)
- [Security model](docs/security/SECURITY_MODEL.md) · [Threat model](docs/security/THREAT_MODEL.md) · [Privacy](docs/security/PRIVACY_POLICY.md)
- [Licensing](docs/licensing/LICENSING_AND_ATTRIBUTION.md) · [Third-party audit](docs/licensing/THIRD_PARTY_AUDIT.md)
- [Distribution](docs/distribution/README.md) · [Release matrix](docs/release/RELEASE_MATRIX.md)
- [Testing](docs/quality/TESTING_STRATEGY.md) · [Platform matrix](docs/quality/PLATFORM_MATRIX.md) · [Release readiness](docs/release/RELEASE_READINESS.md)
- [Contributing](CONTRIBUTING.md) · [Development](DEVELOPMENT.md) · [Code of conduct](CODE_OF_CONDUCT.md) · [Security policy](SECURITY.md)

## Credits and license

BananaFlix is distributed under **GPL-3.0-only**, the same license as the OpalPlayer
core it builds on. The fork does not remove or relicense upstream code.

- **OpalPlayer** — the native media core. Copyright its contributors; GPL-3.0.
  <https://github.com/OpalPlayer/OpalPlayer>
- **dvui**, **mpv**, **SDL2**, **libtorrent**, **SQLite**, **Ghostty**, **ONNX Runtime**,
  **whisper.cpp** and other dependencies retain their own licenses. See
  [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
- The BananaFlix icon and mascot are official project assets and are preserved
  byte-for-byte in `assets/brand/`.

BananaFlix is an independent project. It is not affiliated with, endorsed by, or
sponsored by Netflix, Spotify, Crunchyroll, Plex, Jellyfin, Emby or any content
provider. It ships no catalog and no DRM circumvention; users are responsible for
the sources they configure and the content they access.
