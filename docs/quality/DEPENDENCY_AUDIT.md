# Dependency audit

Date: 2026-12-10 · Method: manifest review, build graph inspection, CI install
lists, license review. No network vulnerability scanner was available locally.

## Direct build dependencies

See `docs/licensing/THIRD_PARTY_AUDIT.md` for the full license matrix.

| Dependency | Pin | Integrity | Risk |
| --- | --- | --- | --- |
| Zig | 0.17.0 | Official tarball | Toolchain; CI pins version |
| dvui | git archive `4ed19f8` | `build.zig.zon` hash | Low |
| ghostty | git `a7e8e4d` | hash | Low |
| zig-lib-icons | git `b7299b1` | hash | Low |
| translate-c | git `02ff0c5` | hash | Low |
| SDL2 | system/bundled | distro | Low |
| libmpv | system | distro | GPL linkage |
| libtorrent-rasterbar | system | distro | BSD |
| SQLite | system | distro | Public domain |
| libwebp | static/system | distro | BSD |
| ONNX Runtime | CI download | checksum in workflow | Medium |
| Lightpanda | pinned source | separate artifact | AGPL separation |

## Python SDK

- Runtime: standard library only.
- Optional: `cryptography` (Apache-2.0/BSD).
- Tests: `pytest` optional.

## Findings

1. GitHub Actions use version tags (`actions/checkout@v4`, etc.). For a hardened
   release channel, pin actions by commit SHA.
2. Several optional tools/models are downloaded at runtime (yt-dlp, whisper,
   sherpa). Their integrity is not centrally pinned; this is inherited behavior
   and is documented as a residual risk.
3. The release workflow downloads `nfpm`, `linuxdeploy`, `appimagetool` and
   `makeself` from upstream releases. Version variables are pinned; checksums are
   not verified by the workflow in every case. Add checksum verification before
   production release.
4. No dependency vulnerability scan (e.g. `osv-scanner`) runs in this tree yet.
5. `zig-pkg` is a local cache and is gitignored.

## Actions

- [ ] Pin every GitHub Action by SHA.
- [ ] Add checksum verification for release tooling downloads.
- [ ] Run `osv-scanner`/`trivy` in CI.
- [ ] Generate an SBOM per release.
- [ ] Re-audit after the first CI run reveals the actual runner dependency set.

## Migration addendum (2026-12-10)

- Windows ARM64 uses MSYS2 CLANGARM64 and native aarch64 packages; OCR is
  disabled because the pinned x86_64 ONNX Runtime package is not used.
- Android remains arm64-v8a only; armv7/x86_64 are not claimed.
- macOS Intel and Windows ARM64 are experimental release gates until green runs
  and device validation.
- The site now deploys via GitHub Pages; `website/scripts/prefix-base.mjs` rewrites
  root-relative URLs for the `/bananaflix` base path.
- No new third-party license was introduced by the migration.
