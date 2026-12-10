# Third-party audit

Date: 2026-12-10. Baseline: OpalPlayer v0.9.10 (`a56c777f`), GPL-3.0.

## Method

- Parsed `build.zig.zon`, `Cargo`-free dependency graph is not applicable; the
  project is Zig/C/C++.
- Reviewed `docs/NOTICE.md`, `docs/licenses/`, `assets/Credits.rtf`,
  `engines/LICENSE_NOTICE`, vendored source headers and CI install lists.
- Checked the licenses published by the reference projects through the GitHub API
  on 2026-12-09.
- Did not copy code from reference projects.

## Direct dependencies

| Dependency | Version/revision | License | Use | Risk |
| --- | --- | --- | --- | --- |
| dvui | 0.6.0-dev @ `4ed19f8` | MIT | GUI | Low |
| ghostty | 1.4.1-dev @ `a7e8e4d` | MIT | terminal core | Low |
| zig-lib-icons | pinned `b7299b1` | MIT | icons | Low |
| translate-c | 2.0.0 @ `02ff0c5` | MIT | bindings generation | Low |
| libtorrent-rasterbar | distro 2.0.10 | BSD-3-Clause | torrents | Low |
| mpv | distro 0.37 | GPL/LGPL | playback | **GPL linkage** |
| SDL2 | distro/bundled | zlib | windowing | Low |
| SQLite | distro | Public Domain | storage | Low |
| sqlite-vec | vendored C | Apache-2.0 OR MIT | vectors | Low |
| libwebp | static | BSD-3-Clause | images | Low |
| ONNX Runtime | CI-downloaded | MIT | AI | Medium (binary provenance) |
| Lightpanda | pinned source | AGPL-3.0-only | separate optional renderer | **AGPL separation must be preserved** |

## Reference projects (not bundled)

| Project | License | Decision |
| --- | --- | --- |
| Stremio Addon SDK | MIT | Reference for add-on interoperability; no code copied |
| Jellyfin | GPL-2.0 | External integration only |
| Audiobookshelf | GPL-3.0 | External integration only |
| Kavita | GPL-3.0 | External integration only |
| Calibre | GPL-3.0 | Reference; no code copied |
| Komga | MIT | External REST/OPDS integration |
| Komikku | Apache-2.0 | Reference only (Android source model) |
| Suwayomi Server | MPL-2.0 | Optional external server |
| SCANCORE | MIT | Reference only |
| AList Registry | MIT | Reference for registry presentation |
| Metaflux | MIT | Reference for metadata aggregation |
| Harbor | MIT | Reference only; not the core |
| TMDB API | service terms | Optional metadata; key required, no key in repo |

## Findings

1. GPL-3.0-only is compatible with the linked GPL mpv build. Vendored MIT/BSD/
   Apache components are compatible.
2. Lightpanda is AGPL-3.0. It must remain a separate source/binary artifact and
   must not be linked into the GPL binary. The macOS bundle already ships its
   source separately; this must be verified per release.
3. ONNX Runtime and model binaries are downloaded from third parties; their
   provenance and checksums must be verified by the download code and documented
   per release.
4. The Python SDK's optional `cryptography` dependency is Apache-2.0/BSD and
   compatible.
5. No reference project code was copied in this release.

## Pending

- Generate a machine-readable SPDX/SBOM for each release.
- Verify every bundled dylib's license text is present in the artifact.
- Independent legal review before a commercial distribution.
- Confirm the final choice of GPL-3.0-only vs GPL-3.0-or-later with the owner.
