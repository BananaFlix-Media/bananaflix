# Third-party notices

BananaFlix is built on **OpalPlayer** and on the components below. Each component
remains under its own license and copyright; this file does not relicense any of
them. The full GPL-3.0 text is in `LICENSE`.

## The core

| Component | License | Notes |
| --- | --- | --- |
| **OpalPlayer** | GPL-3.0 | Upstream native media core. History preserved; `upstream` remote configured. <https://github.com/OpalPlayer/OpalPlayer> |
| mpv (libmpv) | GPL-2.0-or-later / LGPL-2.1-or-later (distro-dependent) | Playback. The GPL build is the dominant licensing constraint for the combined binary. |
| libtorrent-rasterbar | BSD-3-Clause | Torrent streaming through `src/torrent_wrapper.cpp` → `libtorrent_wrapper.so`. |
| dvui | MIT | Immediate-mode GUI. |
| SDL2 | zlib | Window, input, rendering. |
| SQLite | Public Domain | Local database at `~/.config/bananaflix/bananaflix.db`. |
| sqlite-vec | Apache-2.0 OR MIT | Vector search for local AI memory. |
| ONNX Runtime | MIT | Local inference/OCR. |
| libwebp | BSD-3-Clause | Still-image decoding; license text in `docs/licenses/libwebp.txt`. |
| libghostty-vt (Ghostty) | MIT | Embedded terminal core. |
| zig-lib-icons | MIT | UI icon set. |
| Hack font | MIT / Bitstream Vera terms | Terminal font; license in `src/assets/fonts/LICENSE-HACK.txt`. |
| whisper.cpp / ggml | MIT | Optional local speech-to-text; models downloaded on demand. |
| sherpa-onnx | Apache-2.0 | Optional speech models, downloaded on demand. |
| yt-dlp | Unlicense | Optional extraction tool invoked by mpv. |
| streamlink | BSD-2-Clause | Optional live-stream resolver. |
| qBittorrent search engines | MIT and GPL-compatible notices | Bundled Python search engines; see `engines/LICENSE_NOTICE`. |
| Lightpanda | AGPL-3.0-only | Optional separate browser renderer used by the macOS build from `vendor/lightpanda/revision`; its source and license are bundled separately, not linked into the GPL binary. |

## Python SDK

The `sdk/python` package is original BananaFlix code, GPL-3.0-or-later. Its
optional signing extra uses `cryptography` (Apache-2.0 OR BSD-3-Clause). Tests
may use `pytest` (MIT).

## Asset provenance

- `assets/brand/ícone.png` and `assets/brand/mascote.png`: official BananaFlix
  assets supplied by the project owner. SHA-256 values are recorded in
  `assets/brand/SHA256SUMS`.
- Derived icons in `assets/brand/generated/` are resized copies of the official
  icon, generated without altering the originals.
- Demo media referenced by examples (Big Buck Bunny) is © Blender Foundation,
  CC BY 3.0.

## Registries and external services

The app can connect to third-party servers and services chosen by the user
(Audiobookshelf, Kavita, Komga, Jellyfin, Plex, TMDB, and others). Their code is
not distributed here; their APIs, terms and licenses apply to those integrations.
BananaFlix is not affiliated with or endorsed by them.
