# Licensing and attribution

## Decision

BananaFlix is distributed under **GPL-3.0-only**, matching the OpalPlayer core.
The final compatibility audit is recorded in
`docs/licensing/THIRD_PARTY_AUDIT.md`. No component is relicensed and no
third-party notice is removed.

The upstream prefork license was GPL-3.0. A permissive license is not defensible
for a binary that links GPL-built mpv. AGPL was not adopted automatically.

## Copyright

- Upstream code: OpalPlayer contributors, GPL-3.0.
- New BananaFlix code: BananaFlix contributors, GPL-3.0-only.
- Icon and mascot: official BananaFlix project assets.
- Dependencies: their respective copyright holders.

See `NOTICE`, `LICENSE`, `THIRD_PARTY_NOTICES.md` and `docs/NOTICE.md`.

## Compatibility notes

| Component | License | Distribution mode | Compatible? |
| --- | --- | --- | --- |
| OpalPlayer | GPL-3.0 | source fork | Yes |
| libmpv (GPL build) | GPL-2.0-or-later | linked | Yes (GPL-3.0 combined work) |
| libtorrent-rasterbar | BSD-3-Clause | linked wrapper | Yes |
| dvui | MIT | linked | Yes |
| SDL2 | zlib | linked | Yes |
| SQLite | Public Domain | linked | Yes |
| sqlite-vec | Apache-2.0 OR MIT | compiled | Yes |
| ONNX Runtime | MIT | linked/downloaded | Yes |
| libwebp | BSD-3-Clause | linked | Yes |
| Ghostty/libghostty-vt | MIT | linked | Yes |
| Hack font | MIT/Bitstream Vera | bundled | Yes, notice kept |
| zig-lib-icons | MIT | compiled | Yes |
| whisper.cpp/ggml | MIT | external tool/models | Yes |
| sherpa-onnx | Apache-2.0 | external models | Yes |
| yt-dlp | Unlicense | external tool | Yes |
| streamlink | BSD-2-Clause | external tool | Yes |
| Lightpanda | AGPL-3.0-only | separate source renderer, not linked | Kept separate; source and license bundled |

## Source and API references

Stremio, Jellyfin, Audiobookshelf, Kavita, Komga, Calibre, Komikku, Suwayomi,
SCANCORE, AList, Metaflux, TMDB and Harbor are **references and optional
integrations**, not bundled code. Their licenses and terms apply to their own
software and APIs. No code was copied from them in this release.

## Obligations

1. Ship `LICENSE`, `NOTICE` and `THIRD_PARTY_NOTICES.md` with every binary.
2. Keep upstream copyright and license headers.
3. Provide source for the GPL binary, including modifications.
4. Do not add a dependency without recording its license and compatibility.
5. Do not call a dependency GPL merely because BananaFlix is GPL.

## Artifact obligations

- AppImage/DEB/RPM: include `/usr/share/doc/bananaflix/LICENSE` and notices.
- macOS bundle: include `Credits.rtf` and the license.
- Windows installer: include the license page/notices.
- Android/iOS: include an in-app licenses screen or bundled notice file.
- Source releases: include the exact build scripts and patches.
