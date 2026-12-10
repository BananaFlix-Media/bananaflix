# Implementation report

Date: 2026-12-10 · Version: 0.10.0 (pre-release)

## What was built

### Identity and assets

- Official icon and mascot copied byte-for-byte to `assets/brand/ícone.png` and
  `assets/brand/mascote.png`, with ASCII aliases and generated sizes.
- README displays both images with relative paths.
- App window/title, macOS menu, SDL app id, About page, web companion, PWA
  manifest, desktop entry, Windows resource/manifest, Android label, iOS display
  name and package identities changed to BananaFlix.
- Brand theme preset (`bananaflix`) with yellow accent and violet/blue dark
  surfaces; compile-time contrast gate passes.
- Data migration from `bananaflix`/`zigzag` config, cache and database names.

### Localization

- Complete Brazilian Portuguese table (`src/core/locales/pt_br.zig`), 116 keys,
  with fallback to `pt` then `en`.
- Selected automatically from the system locale; manual picker retained.

### API

- `/api/v1` facade with 20+ leaf routes and domain prefixes.
- `/api/v1/meta` discovery document.
- OpenAPI 3.1 contract at `api/openapi/v1.json`.
- Contract parity tests.

### Extensibility

- Python SDK (`sdk/python`) with manifest validation, deterministic digest,
  runtime helpers, registry index builder, Ed25519 signing/verification and the
  `bfx` CLI.
- JSON Schemas for manifest/index/signed envelope.
- Example source plugin using the real stdio protocol.
- Registry publishing policy and empty development index.

### Engineering

- CI workflows rebranded (Linux, macOS, Windows, Android, iOS, Docker, release).
- Packaging rebranded (nfpm, AppImage, desktop, MSI authoring, Homebrew, AUR,
  snap, Linux compatibility runtime).
- Release workflow targets the official repository and asset names; a `release`
  environment gate is prepared for owner approval.
- Documentation, ADRs, quality matrices and audits.

## Where it lives

| Area | Path |
| --- | --- |
| Identity | `src/main.zig`, `src/core/app_meta.zig`, `src/ui/settings/about.zig`, `web/`, `assets/brand/` |
| Paths/migration | `src/core/paths.zig` |
| Theme | `src/ui/theme.zig`, `web/styles/app.css` |
| i18n | `src/core/locales/pt_br.zig`, `src/core/i18n_pure.zig` |
| API v1 | `src/services/api_v1_pure.zig`, `src/services/remote.zig`, `api/openapi/v1.json` |
| SDK | `sdk/python/` |
| Registry | `registry/`, `examples/plugins/bananaflix-hello/` |
| Docs/audits | `docs/` |

## What is inherited

The playback core, catalogue, source adapters, readers, plugin engine, server
integrations, profiles, sync and platform host projects come from OpalPlayer
v0.9.10 (commit `a56c777f`). They were not rewritten.

## Tests

See `docs/quality/TEST_REPORT.md`. Local `zig build test` passes; SDK and API
contract tests pass. Full CI/platform validation is the next gate.

## Limitations

- No release artifacts are published from this tree yet.
- Apple/Android/Windows signing keys and TV platform accounts are owner-controlled.
- The store UI does not yet consume the BananaFlix registry; the inherited add-on
  manager remains the installation surface.
- Light theme and physical TV navigation are not validated in this release.
- The browser extension submodule remains upstream-branded.

## Migration and documentation completion (2026-12-10)

- Official repository moved to `https://github.com/BananaFlix-Media/bananaflix`
  with full history (1,052 commits) and 34 tags; the deleted historical repository
  URL is documented but no longer configured as a remote. `upstream` remains OpalPlayer.
- Browser extension converted from an upstream submodule to a vendored GPL-3.0
  component and rebranded as BananaFlix Connect.
- Institutional documentation added under `docs/`: index, getting started, user
  guide, installation, platforms, API, SDK, plugins, sources, integrations,
  development, security, privacy, licensing, distribution, releases and
  troubleshooting.
- Release matrix extended with Linux ARM64, Tizen, webOS, Roku, tvOS, Android TV,
  Fire TV, macOS Intel and Windows ARM64 workflows.
- Android TV and Fire TV packages are explicit copies of the leanback APK, not a
  fabricated separate binary.
- The release workflow now gates on Linux ARM64, TV clients and the experimental
  desktop targets, and includes their artifacts/checksums.
- Site deployment workflow added for GitHub Pages.

## Still external

Apple/Android/Tizen/webOS/Roku signing, store accounts, physical devices,
repository secrets and the `release` environment remain owner-controlled. The
release is not declared complete until those are configured and the final
workflow matrix is green.
