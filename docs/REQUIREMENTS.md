# Requirements

Status vocabulary: **implemented**, **tested**, **validated**, **planned**,
**blocked**. A requirement is not complete because a directory exists.

## R1. Product identity

| ID | Requirement | State |
| --- | --- | --- |
| R1.1 | Repository `salemnopturn/bananaflix` is the only official destination | Implemented |
| R1.2 | Official icon and mascot preserved byte-for-byte in `assets/brand/` | Implemented |
| R1.3 | README displays both official images with working relative paths | Implemented |
| R1.4 | App window, About, web UI, packaging and store use BananaFlix identity | Implemented |
| R1.5 | Dark, light and system themes with accessible contrast | Brand dark + light presets implemented and contrast-gated; system-follow mode planned |
| R1.6 | Brazilian Portuguese interface | Implemented (complete string table) |

## R2. Core preservation

| ID | Requirement | State |
| --- | --- | --- |
| R2.1 | Fork preserves upstream Git history | Implemented |
| R2.2 | `upstream` remote remains available | Implemented |
| R2.3 | Playback remains the OpalPlayer native core | Implemented |
| R2.4 | Upstream license, notices and attribution preserved | Implemented |
| R2.5 | Updates point at BananaFlix releases, not upstream | Implemented |

## R3. Universal media experience

| ID | Requirement | State |
| --- | --- | --- |
| R3.1 | Unified search, library, history, queue and profiles | Inherited/tested upstream |
| R3.2 | Films, series, anime, live TV, YouTube, music, podcasts, audiobooks, books, manga, comics | Inherited |
| R3.3 | Dedicated readers for books, manga and comics | Inherited |
| R3.4 | Audiobookshelf, Kavita, Komga, Jellyfin, Plex and OPDS adapters | Inherited |
| R3.5 | First-run experience without an account or BananaFlix server | Inherited |
| R3.6 | Domain acceptance tests | Partially inherited; per-domain validation matrix pending |

## R4. Extension system

| ID | Requirement | State |
| --- | --- | --- |
| R4.1 | Executable plugin protocol with JSON search/resolve/trending | Inherited |
| R4.2 | Content approval bound to a digest, explicit permission grants | Inherited |
| R4.3 | Ed25519-signed source repositories | Inherited |
| R4.4 | Python Source/Plugin SDK with manifest validation and CLI | Implemented, tested |
| R4.5 | Versioned manifest/index/envelope schemas | Implemented |
| R4.6 | Registry index with an unsigned development state and a documented key ceremony | Implemented; production signing blocked on owner key |
| R4.7 | Store UI for discovery and installation | Inherited add-on/plugin manager; BananaFlix registry integration planned |

## R5. API and automation

| ID | Requirement | State |
| --- | --- | --- |
| R5.1 | Loopback API with bearer token | Inherited |
| R5.2 | Stable `/api/v1` facade | Implemented, unit-tested |
| R5.3 | OpenAPI 3.1 contract | Implemented |
| R5.4 | Contract parity test between router and OpenAPI | Implemented, passing |
| R5.5 | MCP bridge | Inherited; binary renamed `bananaflix-mcp` |
| R5.6 | API rate limiting, auth and error model | Inherited; v1 inherits the core checks |

## R6. Security and privacy

| ID | Requirement | State |
| --- | --- | --- |
| R6.1 | Local-first defaults, no mandatory telemetry | Inherited |
| R6.2 | Token stored owner-readable, loopback by default | Inherited |
| R6.3 | Plugin least privilege and content trust | Inherited |
| R6.4 | Threat model and security audit | Documented; independent review pending |
| R6.5 | Signed release artifacts | Blocked on owner signing keys |

## R7. Distribution

| ID | Requirement | State |
| --- | --- | --- |
| R7.1 | Reproducible Linux AppImage | CI workflow inherited; validation pending |
| R7.2 | DEB, RPM, Flatpak | DEB/RPM inherited; Flatpak manifest not yet implemented |
| R7.3 | Windows MSI/portable | Inherited; validation pending |
| R7.4 | macOS DMG/app bundle | Inherited; signing/notarization blocked on Apple credentials |
| R7.5 | Android APK/AAB and TV variants | Inherited preview; validation pending |
| R7.6 | iOS IPA | Inherited preview; signing blocked |
| R7.7 | Tizen, webOS, tvOS, Roku | Planned; not implemented |
| R7.8 | Raspberry Pi | Source build path; validation pending |
| R7.9 | Simultaneous public launch | Not yet satisfied; see release readiness |

## R8. Quality

| ID | Requirement | State |
| --- | --- | --- |
| R8.1 | `zig build test` passes | Tested locally (2,076 tests; 2 skipped) |
| R8.2 | SDK and API contract tests pass | Tested locally |
| R8.3 | Feature suite passes in CI | Pending CI |
| R8.4 | No unclassified upstream branding in user-facing surfaces | Audit in progress |
| R8.5 | Documentation matches reality | In progress |
