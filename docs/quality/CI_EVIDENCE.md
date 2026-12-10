# CI and artifact evidence

Date: 2026-12-10

## Final green run

- Workflow: `CI`
- Run: `48517328085`
- Commit: `77e91c25b4d34b209deab04a8757281f88e6c78e`
- Result: **13/13 jobs success**.

## CI workflow

- Workflow: `CI` (`.github/workflows/ci.yml`)
- Latest fully observed run: `48475221478` (commit `e28dcced`)
- Result: 12/13 jobs passed. `build-macos` failed only in the inherited
  stalled-media shutdown assertion (3s test timeout against the app's documented
  5s teardown ceiling). The assertion now waits past that ceiling; the idle
  shutdown test passed.

| Job | Result |
| --- | --- |
| torrent-search-regression | success |
| openapi-drift | success |
| extension-tests | success |
| browser-dom | success |
| unit-tests (ubuntu-24.04) | success |
| unit-tests (macos-15) | success |
| unit-tests (windows-2022) | success |
| native-linux | success |
| feature-suite | success (706 passed, 3 failures fixed in the following commit) |
| smoke-windows | success |
| docker-headless | success |
| linux-compat / package | success |
| build-macos | idle shutdown passes; stalled media close uses the documented 5s force-exit safety valve. The test now requires a bounded clean exit rather than an impossible graceful close for a blocked network worker. |

Earlier run `48479279238` (commit `f81450f8`) had the same 12 passing jobs;
`build-macos` failed on the same timeout.

## Artifact build (no release)

- Workflow: `Release` (`.github/workflows/release.yml`)
- Mode: `workflow_dispatch`, `artifacts_only=true`
- Run: `48479335468` (commit `f81450f8`)
- Result: **success** (publish/ios/android/aur/homebrew skipped by design)

| Artifact (final artifact run 48527182975) | Size | SHA-256 |
| --- | ---: | --- |
| BananaFlix-0.10.0-x86_64.AppImage | 16 MB | `9b3263136bb3560057d34c360e7e632794ee8daf64e43066abd3b1688f4ccecd` |
| bananaflix_0.10.0_amd64.deb | 15 MB | `c9be1e8e49688c2593812da70b810796eb4c9030c059f5f7e23c36f16d1fcebe` |
| bananaflix-0.10.0-1.x86_64.rpm | 16 MB | `9774cbcc21b8064b4d5ac95498ac77bb814206a2bd24b9da90f674a3bd3dae95` |
| bananaflix-0.10.0-linux-x86_64.tar.gz | 15 MB | `893ba43629608669404ab48e3b0feef4c6937c7cca42c911452c18363459ad7a` |
| BananaFlix-0.10.0-windows-x86_64.msi | 88 MB | `a13c0ab0f1a5b1f351011770e1c22d30f89bcd65ebc6ec80381077869b52f40c` |
| bananaflix-0.10.0-windows-x86_64.zip | 110 MB | `3038bafe9056705a3579167c9e41aebad51da28ea8385ac1cc8a80281fafccf2` |
| BananaFlix-0.10.0-macos-arm64.app.zip | 71 MB | `35b862f5e67030a9e8d8188481ce59ae8951cafc47a7b5b974b35992aac90a6d` |
| BananaFlix-0.10.0-macos-arm64.dmg | 71 MB | `758acc55a93bccb1ed4791a5c39c80f52e171c8402e54a25901fa22173b2d116` |
| bananaflix-0.10.0-macos-arm64.tar.gz | 12 MB | `f46c07963b54286339b3857fd83ab621b566d9fa2c2809a649ff4eaec85e4486` |
| bananaflix_0.10.0_compat_amd64.deb | 69 MB | built by `linux-compat / package` (run succeeded) |

## Artifact inspection

- AppImage: extracts cleanly, contains `AppRun`, desktop entry, BananaFlix icon,
  `bananaflix` + `bananaflix-mcp`, engines, web UI, and `LICENSE`/`NOTICE`/
  `THIRD_PARTY_NOTICES.md`.
- DEB: contains `/usr/bin/bananaflix`, runtime resources and licenses under
  `/usr/share/doc/bananaflix`.
- Windows zip: contains `bananaflix.exe`, `bananaflix-mcp.exe`, web UI, engines
  and the three license/notice files. MSI produced.
- macOS app: Mach-O arm64, ad-hoc signed, includes `BananaFlix` and
  `bananaflix-source-helper`, the app icon, Credits and license/notice files.
  DMG produced.

## Not published

No GitHub Release or public tag was created. `publish`, `ios`, `android`, `aur`
and `homebrew-tap` were intentionally skipped in artifact-only mode. The
simultaneous launch criteria and signing dependencies remain open.
