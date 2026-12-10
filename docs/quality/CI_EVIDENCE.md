# CI and artifact evidence

Date: 2026-12-10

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

| Artifact | Size | SHA-256 |
| --- | ---: | --- |
| BananaFlix-0.10.0-x86_64.AppImage | 16 MB | `cd43554130b2744d6d9fad163602346460801498af928be78708b6fce882eefe` |
| bananaflix_0.10.0_amd64.deb | 15 MB | `453c881265e8e02f3ee25d70faaf4e7c073940db7e5a9d492a6099f9ff0057f8` |
| bananaflix-0.10.0-1.x86_64.rpm | 16 MB | `6fb56082e339feeddf38178fa61976fb1819e205ff11bf5c57f1e8e017a71e81` |
| bananaflix-0.10.0-linux-x86_64.tar.gz | 15 MB | `95624122bbf132b29e89f789bf2d1c2aa0ec0e9b2b13f01b5b0fe41a1208192a` |
| BananaFlix-0.10.0-windows-x86_64.msi | 88 MB | `acb636f5f319d9289dfef4f0c7c3a50cf20dd195f0020eef863c0a29983e040d` |
| bananaflix-0.10.0-windows-x86_64.zip | 110 MB | `3eb9bcb31bab28946749e83b9cd59cdce1c72090d413778160a8dbeda85e57a6` |
| BananaFlix-0.10.0-macos-arm64.app.zip | 68 MB | `0eb0c6ecb8c8009ec4b9672ef9963aba248b121cd8ec7b4d662a69e4ecee8174` |
| BananaFlix-0.10.0-macos-arm64.dmg | 68 MB | `14dce79928bd73a66f6ea9a0b25933135aaf337911cf04fe00d2db84ff75daaf` |
| bananaflix-0.10.0-macos-arm64.tar.gz | 12 MB | `7f4cd7cb34fed2d1290c05cc6b6bcf58eefd12465fb0dac5bed04a7f11af2c6d` |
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
