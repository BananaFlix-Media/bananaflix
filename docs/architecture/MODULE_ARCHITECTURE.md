# Module architecture

## Inventory and ownership

| Area | Location | Responsibility | State |
| --- | --- | --- | --- |
| App shell | `src/main.zig`, `src/ui/` | Window, navigation, settings, player chrome | Inherited, rebranded |
| Core services | `src/services/` | Search, catalog, sources, plugins, libraries, servers, updates, sync | Inherited |
| Playback | `src/player/` | libmpv integration, tracks, subtitles, queue | Inherited |
| Data | `src/core/` | SQLite, paths, config, i18n, HTTP, logging | Inherited; paths/i18n changed |
| Extension engines | `engines/`, `src/services/plugins*` | Python search engines and executable plugin lifecycle | Inherited |
| API | `src/services/remote*.zig`, `api/` | Local HTTP API, web companion, v1 facade | Inherited + v1 |
| Brand assets | `assets/brand/` | Official icon/mascot and derived sizes | New |
| SDK | `sdk/python/` | Manifest/runtime/registry tooling | New |
| Registry | `registry/` | Schemas, index, policy | New |
| Mobile | `mobile/` | Android/iOS host projects | Inherited preview |
| Site | `website/` | Astro institutional site, docs hub, downloads and status | Rebranded; GitHub Pages live |
| Packaging | `packaging/` | DEB/RPM/AppImage/snap/MSI/bundle | Inherited, rebranded |
| CI | `.github/workflows/` | Build, test, package, release | Inherited, rebranded |

## Rules

1. Shared business rules stay in `src/` and are called by all clients. The web
   companion and mobile hosts do not reimplement search, library or playback
   policy.
2. UI code may depend on services; services must not depend on UI. The feature
   suite enforces the presentation import boundary.
3. A module that needs a new external API gets an adapter with explicit timeouts,
   authentication handling and tests.
4. Product identity lives at the edges (window, packaging, API meta, docs). The
   playback core does not learn about BananaFlix branding.
5. Any new category must ship a data model, UI, source interface, tests and
   acceptance criteria. A directory alone is not a module.

## Adding a source

1. Create a plugin directory with a core-compatible `manifest.json`.
2. Add `search` and `resolve` executables (or a Lua plugin using the sandbox).
3. Validate with `bfx validate` and `bfx test`.
4. Compute the digest with `bfx digest`.
5. Publish through a signed repository; pin the publisher key.
6. Submit the repository to the registry (policy in `registry/policies/`).

## Adding a media category

1. Write an ADR describing the data model, source kinds and reader/player needs.
2. Add the catalog types and migration.
3. Add source interfaces and a fixture source.
4. Add UI and search integration.
5. Add unit, contract and UI tests.
6. Update the requirements and platform matrices.

## Forbidden shortcuts

- Copying code from a reference project without license review.
- Reading provider credentials from a URL or log.
- Registering a source that silently installs another.
- Hiding a failure behind `continue-on-error`.
- Shipping an empty package to fill a matrix row.
