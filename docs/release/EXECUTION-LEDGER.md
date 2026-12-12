# Execution ledger — BananaFlix release

Last updated: 2026-12-12 02:00 UTC
Repository: `https://github.com/BananaFlix-Media/bananaflix`
Branch: `main`
Latest pushed commit: `ee7d3835` (flatten release SBOM artifact paths)
Product version: `0.10.1`

## Mission

Consolidate the existing BananaFlix fork, preserve OpalPlayer provenance, finish
the product/site/documentation, run the platform matrix in GitHub Actions, fix
solvable failures, and publish only artifacts that are genuinely built and
validated. External signing/store/hardware requirements are documented, never
simulated.

## State

| ID | Area | Task | State | Evidence | Next action |
| --- | --- | --- | --- | --- | --- |
| M1 | Migration | Move to BananaFlix-Media/bananaflix | Concluído | `origin` points to org; history + 34 tags pushed | — |
| M2 | Migration | Preserve old history | Concluído | 1,052 commits; old repo deleted externally; no remote configured | documented |
| B1 | Branding | Product identity and source rename | Concluído | audit docs; scans | residual legal/history only |
| B2 | Branding | Official icon/mascot | Concluído | SHA-256 recorded | — |
| D1 | Docs | Institutional docs and README | Concluído | `docs/index.md` and guides | keep synchronized |
| D2 | Docs | Original/rebranding audits | Concluído | `COMPLETE_SOFTWARE_REBRANDING_AUDIT.md`, `ORIGINAL_DOCUMENTATION_AUDIT.md` | final link check |
| W1 | CI | General CI | Testado | run `48891793697` (d77ffd9f) success 13/13; one native-linux GPU crash reran green | — |
| W2 | Linux | x86_64 + compat + ARM64 packages | Testado | release run `48901315453`: all Linux jobs success | — |
| W3 | Windows | x86_64 MSI/ZIP + ARM64 ZIP | Testado | release run `48901315453`: both jobs success | hardware pending |
| W4 | Android | APK/AAB + TV/Fire copies | Testado | manual run `48911563105` hit Maven Central HTTP 429, reran green; attached to v0.10.1 | signing external |
| W5 | iOS | Unsigned IPA | Testado | manual run `48911558703` success; attached to v0.10.1 | signing external |
| W6 | TV | Tizen/webOS/Roku/tvOS | Testado | release run `48901315453`: all TV packages success | device/store pending |
| W7 | macOS | Apple Silicon | Testado | release run `48901315453`: macos-arm64 success | — |
| W8 | macOS | Intel | Bloqueado de ambiente | runner timeout in native dependency install; no artifact claimed | owner/runner follow-up |
| W9 | Site | GitHub Pages | Testado | run `48883280369` (7cb34093) success; live `v0.10.1`, zero `<img>` elements | — |
| R1 | Release | Tag and GitHub Release | Concluído | tag `v0.10.1` (d77ffd9f); public Latest release; 37 assets; all URLs and digests verified | — |
| R2 | Release | SBOM | Concluído | website/extension CycloneDX attached and checksummed | native Zig SBOM pending |
| S1 | Signing | Apple/Android/TV/Roku certificates | Bloqueado externo | no secrets/certs | owner action |
| S2 | Stores | Store publication | Bloqueado externo | accounts/approvals absent | owner action |

## Workflow log

| Workflow | Run | Commit | State | Note |
| --- | --- | --- | --- | --- |
| CI | 48891793697 | d77ffd9f | success | 13/13 after rerunning a GPU-fixture crash |
| Security | 48891793701 | d77ffd9f | success | dependency audits + SBOM artifacts |
| Site | 48883280369 | 7cb34093 | success | GitHub Pages live with v0.10.1 |
| Release | 48901315453 | v0.10.1 | build success / publish fail | SBOM subdirectories broke `sha256sum`; release assembled from same-tag CI artifacts |
| iOS IPA | 48911558703 | v0.10.1 | success | unsigned IPA attached |
| Android APK | 48911563105 | v0.10.1 | success | rerun after Maven Central HTTP 429; four APKs/AAB attached |
| CI | 48911059086 | ee7d3835 | success | 13/13 after the workflow-only SBOM path fix |
| CI | 48655346591 | 9262fc37 | success | final CI for v0.10.0 |
| CI | 48635898773 | 4f50aaab | success | release commit CI |
| macOS Intel | 48616622878 | db01a29f | cancelled | 90-minute timeout in native deps |
| iOS IPA | 48616616313 | db01a29f | success | unsigned IPA |
| Linux ARM64 | 48598528418 | c97d6a24 | success | tar/DEB/RPM |
| Windows ARM64 | 48598554158 | c97d6a24 | success | portable zip |
| Android APK | 48598507317 | c97d6a24 | success | APK/AAB; Fire copy fixed later |
| TV clients | 48598536744 | c97d6a24 | success | four packages |
| Release | 48636030808 | 4f50aaab | failure | tvOS artifact upload failed; release assembled manually |
| Site | 48612747366 | c54e7bfc | success | Pages live |

## Known blockers

- macOS Intel runner dependency installation is slow/stuck; no terminal result yet.
- Apple signing/notarization, Android release keystore, Tizen/webOS/Roku
  certificates, store accounts and physical devices are external.
- The v0.10.1 release environment was approved and exercised for the first time.
- Android build retry depends on Maven Central rate limiting (HTTP 429), not on
  project code.
- Native Zig SBOM and signed build provenance still require additional tooling.
- Four moderate npm advisories remain in transitive `svgo`/`css-select`; no
  compatible upstream fix was available when audited.

## Resume procedure

```sh
gh auth switch -u XjonathandebritoX
gh run list -R BananaFlix-Media/bananaflix --limit 20
gh run view <run-id> -R BananaFlix-Media/bananaflix --log-failed
git status --short --branch
git log --oneline -5
```

Do not force-push, reset, clean, or reuse an artifact from a different commit
without recording its provenance.


## Final release checkpoint — v0.10.1

- Tag: `v0.10.1` at `d77ffd9f`.
- Release: https://github.com/BananaFlix-Media/bananaflix/releases/tag/v0.10.1
- Published release (Latest), not draft, not prerelease.
- Built from the tag by release run `48901315453`; every platform build succeeded.
- The workflow's publish step failed only while flattening SBOM artifact paths.
  The public release was assembled from that run's CI artifacts and the same
  tag. The workflow bug is fixed on `main` in `ee7d3835`.
- Final public integrity: 37 assets (desktop, ARM64, TV, extension, two
  CycloneDX SBOMs, iOS, Android and checksums), all URLs HTTP 200. Every GitHub
  asset digest matched the final `SHA256SUMS.txt`; final manifest SHA-256:
  `4a9c373dc4ef2c861f524fb47ec2e2e112d654a584303539f1fa103a83d3042b`.
- iOS IPA attached by run `48911558703`; Android APK/AAB/TV/Fire copies attached
  by run `48911563105` after a Maven Central 429 retry.
- macOS Intel absent; documented as environment blocker.
- Live site: https://bananaflix-media.github.io/bananaflix/ — `v0.10.1`, one
  mascot image, Lighthouse 98/100/100/100.
- External blockers: signing/notarization, Android keystore, TV/Roku certificates,
  store accounts, physical devices, native SBOM/provenance and the universal
  error contract's remaining module coverage.

## Historical checkpoint — v0.10.0

- Tag: `v0.10.0` at `4f50aaab`;
  https://github.com/BananaFlix-Media/bananaflix/releases/tag/v0.10.0
- Published (Latest at the time), 35 assets, all public URLs HTTP 200.
- Final CI run `48655346591` on `9262fc37`: success.
