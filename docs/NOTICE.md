# Upstream NOTICE — OpalPlayer

This file preserves the upstream OpalPlayer attribution. BananaFlix is a fork of
OpalPlayer; the product-level notices are in the repository root `NOTICE`,
`THIRD_PARTY_NOTICES.md` and `LICENSE`.

OpalPlayer ("Play everything"; upstream binary and config directory named
`opal`) is a native, local-first media runtime created by Palash Deb
(@debpalash) and contributors. This file lists the third-party components that
the upstream core links against, bundles, or downloads on demand, along with
their licenses.

## License of OpalPlayer's own source

OpalPlayer's own source code is licensed under **GPL-3.0**. This copyleft choice
is driven primarily by its linkage against **libmpv**, which is distributed
under the GPL by most platforms. BananaFlix preserves that license and all
copyright notices.

## Third-party components

| Component | License | Notes |
| --- | --- | --- |
| mpv (libmpv) | GPLv2+ / LGPLv2.1+ (commonly GPL as distro-built) | Core video/audio playback via `linkSystemLibrary("mpv")`. GPL linkage is the dominant licensing constraint and the reason BananaFlix ships under GPL-3.0. |
| libtorrent-rasterbar | BSD-3-Clause | Magnet/`.torrent` streaming, wrapped by `src/torrent_wrapper.cpp` → `libtorrent_wrapper.so` to isolate the C++ ABI. |
| dvui | MIT | Immediate-mode GUI, vendored as a git dependency in `build.zig.zon`; uses the dvui_sdl2 backend. |
| onnxruntime | MIT | Local ML inference and the `ort/ocr_ort.c` PP-OCR pipeline. |
| libwebp decoder | BSD-3-Clause | In-process still WebP covers, comic pages, and browser frames; statically linked. Full license: `docs/licenses/libwebp.txt`. |
| SDL2 | zlib | Window/input/rendering backend. |
| sqlite3 | Public Domain | Local unified database (watch history, AI memory, config, caches). |
| sqlite-vec | Apache-2.0 OR MIT | Vendored C in `src/core/sqlite/sqlite-vec.c`. |
| libghostty-vt (Ghostty) | MIT | Terminal emulation core for the Agents page. |
| Hack font | MIT, Bitstream Vera terms | Monospace face for the embedded terminal. |
| zig-lib-icons (TVG icons) | MIT | UI icons. |
| whisper.cpp (ggml) | MIT | Optional STT via `whisper-cli` + models downloaded at runtime. |
| sherpa-onnx (k2-fsa) | Apache-2.0 | Optional STT/TTS models downloaded on demand. |
| yt-dlp | Unlicense | Optional extraction tool used via mpv's ytdl-hook. |
| qBittorrent search engine plugins | MIT (some adapted from GPL qBittorrent plugins; original terms preserved) | Bundled Python scrapers in `engines/engines/*.py`. |
| streamlink | BSD-2-Clause | Optional live-stream HLS resolution. |
| Lightpanda | AGPL-3.0-only | Optional separate source renderer used by the macOS build; its source and license are bundled separately and it is not linked into the GPL binary. |

## Attribution

Each component remains under its own license and copyright. Refer to the
upstream projects for full license texts. Nothing in this NOTICE modifies the
terms under which those components are distributed.
