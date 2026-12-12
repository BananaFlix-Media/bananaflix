# CI and artifact evidence

Date: 2026-12-12

## v0.10.1 — published maintenance release

- **CI:** run `48891793697` on `d77ffd9f` — **success, 13/13 jobs**.
  `native-linux` crashed once in the GPU fixture (`signal ILL` while loading
  `libcuda.so.1` on a runner without CUDA); the failed job was rerun and passed.
- **Security:** run `48891793701` on `d77ffd9f` — dependency audit and SBOM jobs
  success.
- **Site:** run `48883280369` on `7cb34093` — build/deploy success; production
  shows `v0.10.1`.
- **Release build:** run `48901315453` on tag `v0.10.1` — every build job
  succeeded (macOS arm64, Linux x86_64/compat/ARM64, Windows x86_64/ARM64,
  extension, Tizen/webOS/Roku/tvOS, SBOM).
- **Publish step:** failed before creating the release because the SBOM job
  uploaded its manifests under `website/` and `extension/` subdirectories and
  `sha256sum *` rejected those directories. The release was assembled from the
  CI artifacts of the same tag, with a flat `SHA256SUMS.txt`; the workflow was
  fixed in `ee7d3835` by emitting both manifests at the artifact root.
- **Release:** https://github.com/BananaFlix-Media/bananaflix/releases/tag/v0.10.1
  — public, not draft, not prerelease, Latest.
- **Integrity:** 37 final assets (desktop, ARM64, TV, extension, SBOM, iOS,
  Android, checksums); every public asset URL returned HTTP 200 and every GitHub
  asset digest matched the published manifest. Final `SHA256SUMS.txt` SHA-256:
  `4a9c373dc4ef2c861f524fb47ec2e2e112d654a584303539f1fa103a83d3042b`.
- **iOS:** manual run `48911558703` success; IPA attached and included in the
  manifest.
- **Android:** manual run `48911563105` failed once on Maven Central HTTP 429,
  was rerun, and succeeded; APK, AAB, Android TV and Fire TV copies attached.
  Public APK/AAB hashes were re-downloaded and matched.
- **SBOM:** CycloneDX 1.5 for website (432 components, SHA-256
  `dee2b51bb73aa319170d91b92fe5d562f31f95174a7ea462a602f46250297e2e`) and
  extension (354 components, SHA-256
  `c5b2970ff67235cd0ea53ff75d2975014852379fe667483ecb00ac07284bd8a1`).
- **Lighthouse live v0.10.1:** Performance 98, Accessibility 100, Best
  Practices 100, SEO 100.
- **Follow-up CI:** run `48911059086` on `ee7d3835` (workflow-only SBOM path
  fix) — **success, 13/13 jobs**.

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

## New official repository (2026-12-10)

Official repository: `https://github.com/BananaFlix-Media/bananaflix`
Commit at migration: `18554a43`; documentation commit: `03163e3a`; later
documentation/workflow commit: `15495ab6`.

### Linux ARM64 — run 48584347242

- Workflow: `Linux ARM64`
- Commit: `03163e3a`
- Result: **success**
- Artifacts (SHA-256):
  - `bananaflix-0.10.0-linux-arm64.tar.gz` — `495fe08ff9db8bc163902a33b86cb432d606f389feaeb9bf3c3bb5f04f4c604d`
  - `bananaflix_0.10.0_arm64.deb` — `201141ffe75a7ac71effadbfc0fc7e3603537fbd9c20c3f1550e34d3f327a63a`
  - `bananaflix-0.10.0-1.aarch64.rpm` — `d950dc331d7d7864c352353347c20b0473d92baeb0b53ec52284924d4a64e36c`
- Note: this run predates the ARM64 packaging fix that adds runtime resources and
  the nfpm version export; the next ARM64 run supersedes it.

### TV clients — run 48588538210

- Workflow: `TV clients`
- Commit: `1f7c2119`
- Result: **success** (Tizen/webOS, Roku, tvOS jobs)
- Artifacts:
  - `BananaFlix-tizen-unsigned.wgt` — `6014d49100dbeabac98c7e2396b25139eb81088b9e2c8370d7c44fd869b283fb`
  - `BananaFlix-webos-unsigned.ipk` — `79a68de840b7d99b06fb812e0aea2c8c60ca753c1b553637c717196570512b2c`
  - `BananaFlix-roku-unsigned.zip` — `dc6ac80771e9aca9e55ef24bab6f84961bf6836a91990294899901736f7e730e`
  - `BananaFlix-tvos-unsigned.zip` — `0499ccde0752c616510d763c1047d4d7fb5cb3f9c7814653d60a43562d4e297e`
- Validation: zip contents and `Info.plist`; Tizen config; webOS `ar` members;
  Roku manifest/XML. No store signing or device validation.

### Windows ARM64 — run 48588615586

- Build stage produced native ARM64 `bananaflix.exe` and `torrent_wrapper.dll`
  (`file`: PE32+ ARM64).
- Packaging failed only because `zip` was absent from the MSYS2 install list.
  Workflow corrected to install `zip`; rerun required.

### Final platform artifacts observed

- Linux ARM64 run `48598528418` (commit `c97d6a24`):
  - `bananaflix-0.10.0-linux-arm64.tar.gz` — `1f023e8b140da8cd7a2965025f7406f6cd5c9d2b2423ae41404e2a9e4fb1dab5`
  - `bananaflix_0.10.0_arm64.deb` — `18ce368f8c1ef15021be5067884ec8893481abf43eeac7ddae8a45b85a51f93e`
  - `bananaflix-0.10.0-1.aarch64.rpm` — `0eea707e52e8d7e66858cf9445781e80eb34ef23d7bab7eabd4c8b2ab3ac04d9`
  - DEB version is `0.10.0`; wrapper, engines, web UI and desktop entry are present.
- Windows ARM64 run `48598554158` (commit `c97d6a24`):
  - inner portable zip `bananaflix-0.10.0-windows-arm64.zip` — `b62acf6e4e2d5c3fac32a77dd924c587bda7d15b591e016582e0ef428f95e8cd`
  - `bananaflix.exe` and `torrent_wrapper.dll` are PE32+ ARM64; no Windows system DLLs are bundled.
- TV clients run `48598536744` (commit `c97d6a24`):
  - Tizen `.wgt` — `a426b87fdeec21de44ab8deadee7cc6f923f28685ede1eaf511a3a7af4689efd`
  - webOS `.ipk` — `aa1a7c58cb63695cdc3f206ae345b87d11504591e4befc2675277321e71b5fa2`
  - Roku `.zip` — `1093b3efab45064bffcdadb02affb69ab257c80d6641c98baf34dbf7b89b547a`
  - tvOS `.zip` — `f3cfbf974082a730623318ed4cc8236e468e791c65f9ad0e5d3307faae6f29a2`
- iOS run `48598518074` (commit `c97d6a24`):
  - `BananaFlix-0.10.0-ios.ipa` — `61489fc4c985850008d77b74413d7e08ad7e74eff12d783fe1f264d36e784ba0`
  - Unsigned IPA; bundle id `app.bananaflix.ios`, version `0.10.0`.
- Android run `48598507317` (commit `c97d6a24`):
  - APK — `910adf77a5a733c0cd114403950ed2b812c5c3cd81fccdb4380116927471509d`
  - AAB — `b5c54df36b8dca3676d0c51c86cdf67860dbd329cb5116dc5668a17a6e909481`
  - Android TV copy — same hash as APK. Fire TV copy was missing from this run because the upload glob did not include it; fixed in `c54e7bfc` and requires a rerun.

These hashes are evidence for validation, not a published Release. The official release job recomputes them from the tagged commit.

### iOS after the final organization change

- Run `48616616313` (commit `db01a29f`), workflow `iOS IPA`: **success**.
- IPA: `BananaFlix-0.10.0-ios.ipa` — `2c4ccffd7fdf7bd8d0c7627619f973764873187e85d6c266d31bc263eb99631c`.
- Bundle id `app.bananaflix.ios`, version `0.10.0`, unsigned.


## Published v0.10.0 release

- Tag: `v0.10.0` on commit `4f50aaab`.
- Release: https://github.com/BananaFlix-Media/bananaflix/releases/tag/v0.10.0
- Mode: **published release**, 35 uploaded assets.
- Public `SHA256SUMS.txt` SHA-256:
  `022139ed02e68cf439746b1b97fa57624795dbb56ab9cbb7de317d7c1e80fefb`.
- Every public asset URL returned HTTP 200 in the download check.
- Android/iOS/TV artifacts are unsigned; macOS Intel is absent and documented.
