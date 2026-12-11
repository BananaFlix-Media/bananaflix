# Execution ledger — BananaFlix release

Last updated: 2026-12-10 22:37 UTC
Repository: `https://github.com/BananaFlix-Media/bananaflix`
Branch: `main`
Latest pushed commit: `9262fc37` (release evidence/docs)
Product version: `0.10.0`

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
| W1 | CI | General CI | Testado | run `48655346591` (9262fc37) success; all jobs terminal | — |
| W2 | Linux | ARM64 packages | Testado | run `48598528418` success | release rebuild |
| W3 | Windows | ARM64 portable | Testado | run `48598554158` success; no system DLLs | release rebuild |
| W4 | Android | APK/AAB + TV/Fire copies | Parcial | run `48598507317` APK/AAB/TV success; Fire copy glob fixed | release/tag rebuild |
| W5 | iOS | Unsigned IPA | Testado | run `48616616313` success; SHA-256 recorded | release/tag rebuild |
| W6 | TV | Tizen/webOS/Roku/tvOS | Testado | run `48598536744` success | release/tag rebuild |
| W7 | macOS | Apple Silicon | Testado | release run `48605740408` macos-arm64 success | release/tag rebuild |
| W8 | macOS | Intel | Bloqueado de ambiente | run `48616622878` cancelled after 90 min in native dependency install; no artifact claimed | owner/runner follow-up |
| W9 | Site | GitHub Pages | Testado | run `48612747366` success; https://bananaflix-media.github.io/bananaflix/ | dynamic downloads use release API |
| R1 | Release | Tag and GitHub Release | Concluído | tag `v0.10.0`; published release with 35 assets; all URLs HTTP 200 | verify site/checksums |
| S1 | Signing | Apple/Android/TV/Roku certificates | Bloqueado externo | no secrets/certs | owner action |
| S2 | Stores | Store publication | Bloqueado externo | accounts/approvals absent | owner action |

## Workflow log

| Workflow | Run | Commit | State | Note |
| --- | --- | --- | --- | --- |
| CI | 48655346591 | 9262fc37 | success | final CI |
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
- No release environment approval has been exercised yet.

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


## Final release checkpoint

- Tag: `v0.10.0` at `4f50aaab`.
- Release: https://github.com/BananaFlix-Media/bananaflix/releases/tag/v0.10.0
- Published release (Latest), 35 assets, all public URLs HTTP 200.
- Public SHA256SUMS manifest verified byte-for-byte against the local manifest.
- Android APK, macOS DMG, iOS IPA and Roku zip hashes verified after public
  download.
- macOS Intel absent; documented as environment blocker.
- Final CI run `48655346591` on `9262fc37`: **success** (all jobs terminal).
- External blockers: signing/notarization, Android keystore, TV/Roku certificates,
  store accounts, physical devices, SBOM/provenance and the universal error
  contract's remaining module coverage.
