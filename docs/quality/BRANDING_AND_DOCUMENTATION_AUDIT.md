# Branding and documentation audit

Date: 2026-12-10 · Scope: the full repository at version 0.10.0 (pre-release).

## Method

```sh
grep -rIl 'Opal' --exclude-dir=.git --exclude-dir=.zig-cache .
grep -rIo 'Opal' --exclude-dir=.git .
git diff --stat
```

Occurrences were classified before replacement. No blind global substitution was
applied to legal notices, upstream changelog history or third-party references.

## Totals after the identity pass

| Area | Files with `Opal` | Occurrences | Classification |
| --- | --- | --- | --- |
| `src/` | 14 | 35 | Category C/D: `OpalPlayer` provenance, internal technical namespace |
| `web/` | 0 | 0 | Clean |
| `packaging/` | 1 | 1 | Comment retaining upstream provenance |
| `scripts/` | 0 | 0 | Clean |
| `mobile/` | 7 | 47 | Internal class identifiers (`OpalActivity`) and inherited preview resources |
| `docs/` | 56 | 444 | C/D: upstream history, license/NOTICE, reference projects |
| `site/` | 6 | 14 | C: extension asset names and upstream links |
| `.github/` | 4 | 24 | C: extension submodule, upstream issue references |
| `tests/` | 83 | 243 | Test names/fixtures and upstream provenance checks |
| `README.md` | 1 | 16 | C/D: OpalPlayer core credit and third-party links |

## Category A — product identity replaced

- Window title, macOS menu, SDL app id/WMClass, single-instance marker.
- About page brand, tagline, links and credits.
- Web companion title, headings, manifest, PWA theme colour and icon.
- Desktop entry, package names, binary names, config/cache/data paths.
- Android label/applicationId; iOS display name/bundle id.
- Update endpoint and release asset URLs now target `salemnopturn/bananaflix`.
- README hero, status tables and documentation index.
- Site copy and download links.

## Category B — inherited documentation rewritten

- Config/database path comments and tests now describe BananaFlix.
- API/version docs describe the BananaFlix v1 facade.
- Roadmap, requirements and release readiness are BananaFlix-specific.

## Category C — technical/provenance references preserved

- `OpalPlayer` in credits, notices, ADRs and historical provenance.
- Upstream repository URLs kept where they document the core or a sync source.
- Internal Zig module aliases `opal-fmt`, `opal-reflect`, `opal-repeat`,
  `opal-native-c`, and the `OPAL_*` build/test env aliases.
- The browser extension artifact name `opal-connect-*` because the extension is a
  separately maintained upstream submodule; changing the artifact name would
  break the build without changing the extension itself.
- Android Java class names under the inherited `com.debpalash.opal` namespace.

## Category D — legal credits preserved

- `LICENSE` (GPL-3.0) unchanged.
- `NOTICE`, `THIRD_PARTY_NOTICES.md`, `docs/NOTICE.md`, `assets/Credits.rtf`.
- Upstream author credit (Palash Deb / OpalPlayer contributors).
- Third-party license texts and `engines/LICENSE_NOTICE`.

## Category E — removed or scheduled

- User-facing “Opal” labels in settings, player, web UI and About were replaced.
- Donation links belonging to the upstream author were removed from the product
  About page; upstream attribution remains in Credits/NOTICE.
- Remaining stale marketing copy on the site is classified C and does not affect
  the product binary; it must be reviewed before the site is deployed.

## Metadata and identifiers changed

| Surface | Before | After |
| --- | --- | --- |
| Binary | `opal` | `bananaflix` |
| MCP binary | `opal-mcp` | `bananaflix-mcp` |
| Config | `~/.config/opal` | `~/.config/bananaflix` (migrated) |
| Database | `opal.db` | `bananaflix.db` (migrated) |
| Linux resource root | `/usr/lib/opal` | `/usr/lib/bananaflix` |
| Desktop file | `opal.desktop` | `bananaflix.desktop` |
| Windows installer | `opal.wxs` | `bananaflix.wxs` |
| Homebrew formula | `Formula/opal.rb` | `Formula/bananaflix.rb` |
| AUR | `opal-media-player*` | `bananaflix*` |
| User agent | `Opal/x` | `BananaFlix/x` |
| App id | `com.debpalash.opal` (desktop) | `bananaflix` / `app.bananaflix` (mobile) |

## Official assets

```
6bd6ec050c83f985d6bb17df8dab97c85b1379943cf1fea4931c59139e96e21f  assets/brand/ícone.png
c31e484ff52357f87d76da9c33fba58b7c7c92c97b44b5e1f8bfab6e70ef1d42  assets/brand/mascote.png
```

Both are displayed in the README and preserved unmodified. ASCII aliases are
byte-identical copies.

## Residual risks and pending items

1. The browser extension submodule and its `opal-connect-*` assets remain
   upstream-branded; a separate extension rebrand is required.
2. Android Java package/class names retain the inherited namespace while the
   application id is `app.bananaflix`; this is a technical namespace, not the
   product name.
3. The marketing site has residual upstream references in prose that are not
   user-facing in the app; review before deployment.
4. A second audit must run immediately before the public release, after CI and
   packaging changes.
