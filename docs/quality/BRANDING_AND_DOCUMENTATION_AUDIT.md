# Branding and documentation audit

Date: 2026-12-10 · Product: BananaFlix · Official repository:
`https://github.com/BananaFlix-Media/bananaflix`

## Scope

This audit covers the complete working tree: application source, native
bridges, tests, build scripts, installers, package metadata, CI/CD, the web
companion, the Astro site, the browser extension, the TV clients, examples,
assets, and every documentation file. Tracked, untracked and generated files
were inspected; build caches and third-party checkouts were excluded.

## Method

1. Inventoried `Opal`, `opal`, `OpalPlayer` and `salemnopturn` across text and
   source files.
2. Classified each occurrence as product identity, technical namespace,
   upstream provenance, legal attribution, or historical release record.
3. Renamed product-facing identifiers and file names, then ran a second scan.
4. Compiled the Zig tree and ran the static feature suite.
5. Regenerated generated documentation (`docs/openapi.json`) from the renamed
   operation registry.
6. Re-ran the scans and recorded every remaining occurrence below.

No legal notice, upstream changelog entry, or third-party license was rewritten.

## Product identity changes

| Surface | Before | After |
| --- | --- | --- |
| Application/binary | `opal` | `bananaflix` |
| MCP bridge | `opal-mcp` | `bananaflix-mcp` |
| Config directory | `~/.config/opal` | `~/.config/bananaflix` (migration supported) |
| Database | `opal.db` | `bananaflix.db` (migration supported) |
| Linux resource root | `/usr/lib/opal` | `/usr/lib/bananaflix` |
| Desktop entry | `opal.desktop` | `bananaflix.desktop` |
| Windows installer | `opal.wxs` | `bananaflix.wxs` |
| Homebrew formula | `Formula/opal.rb` | `Formula/bananaflix.rb` |
| AUR | `opal-media-player*` | `bananaflix*` |
| Android application id | `com.debpalash.opal` | `app.bananaflix` |
| Android Java package | `com.debpalash.opal` | `app.bananaflix` |
| Android activity/service | `OpalActivity` / `OpalTorrentService` | `BananaFlixActivity` / `BananaFlixTorrentService` |
| iOS/tvOS bundle ids | upstream-derived ids | `app.bananaflix.ios` / `app.bananaflix.tv` |
| Tizen application | upstream id | `org.bananaflix.tv` |
| webOS application | upstream id | `org.bananaflix.app` |
| User agent | `Opal/x` | `BananaFlix/x` |
| Agent action | `play_on_opal` | `play_on_bananaflix` |
| MCP tool prefix | `mcp__opal` | `mcp__bananaflix` |
| Environment variables | `OPAL_*` | `BANANAFLIX_*` |
| Zig module aliases | `opal-fmt`, `opal-reflect`, `opal-repeat`, `opal-native-c`, `opal-windows-c` | `bananaflix-*` equivalents |
| Native bridge symbols | `opal_*` C/JNI symbols | `bananaflix_*` symbols |
| Browser extension | `Opal Connect` / `opal-connect` | `BananaFlix Connect` / `bananaflix-connect` |

The browser extension was an upstream Git submodule. It is now vendored as a
GPL-3.0 component so its user-facing identity and source can be maintained with
the product. Its upstream commit and license are recorded in
`extension/UPSTREAM.md`.

## Files and assets

- Removed upstream-only logos (`opal_logo.png`, `opal-connect-logo.png`) and
  regenerated platform icons from the official BananaFlix icon.
- Preserved the official assets byte-for-byte:
  - `assets/brand/ícone.png` — `6bd6ec050c83f985d6bb17df8dab97c85b1379943cf1fea4931c59139e96e21f`
  - `assets/brand/mascote.png` — `c31e484ff52357f87d76da9c33fba58b7c7c92c97b44b5e1f8bfab6e70ef1d42`
- Replaced stale Opal-era marketing screenshots with official brand artwork on
  the site. Legacy captures are retained only under
  `docs/upstream/legacy-visuals/` as generator input and visual provenance; they
  are not shipped or presented as current product screenshots.
- Replaced the site's upstream donation links with project GitHub links.
- Updated `README`, installer scripts, package metadata, site canonical URLs,
  updater endpoints and release documentation to the new organization.

## Validation

- `zig build test --summary all`: **638/638 steps, 108/108 tests passed**.
- `docs/openapi.json` regenerated; `x-opal-tier` is now `x-bananaflix-tier`.
- Static feature suite: **704 passed, 6 failed, 2 warnings, 38 skipped** in the
  local environment. All six failures are missing local native dependencies
  (`libtorrent/version.hpp`, `sqlite3.h`, `xextproto.pc`), not source failures;
  CI installs those dependencies.
- Android/iOS/TV packaging is validated by CI on the final commit; local SDKs
  and signing material are not present.

## Residual occurrences and justification

A second scan reports the following. Counts are text occurrences, not files.

| Term | Count | Classification and justification |
| --- | ---: | --- |
| `OpalPlayer` | 104 | Legitimate upstream core attribution, copyright, license, historical provenance, upstream plugin URLs and tests that guard provenance. |
| `Opal` (outside `OpalPlayer`) | 91 | Historical `CHANGELOG.md` entries (65), historical v0.9 release notes/media metadata (19), and this audit's own classification text (7). No current product surface. |
| `opal` (lowercase) | 38 | Upstream repository path `OpalPlayer/opal-plugins` in source comments/tests, upstream NOTICE text, historical changelog, and this audit. No current product identifier. |
| `salemnopturn` | 25 | Stable reverse-DNS bundle identifiers (`com.salemnopturn.bananaflix*`) kept to avoid breaking installed-app updates, the historical provenance audit, the historical fork ADR, the Homebrew tap maintainer identity, the AUR maintainer line, and update/install test fixtures. The official repository URLs no longer use this account. |

Historical release notes under `docs/releases/v0.9.*` and pre-0.10.0 changelog
entries intentionally retain the upstream name. They describe what upstream
shipped and are not current branding.

## Pending external validation

- CI must run on the new repository for Android, iOS, TV clients, Linux ARM64,
  release packaging and the full feature matrix.
- Apple/Android/Tizen/webOS/Roku signing credentials and physical-device
  validation remain external blockers.
- GitHub organization settings, Actions permissions, environments, secrets,
  Pages and package permissions are audited separately in
  `docs/quality/REPOSITORY_MIGRATION.md`.
