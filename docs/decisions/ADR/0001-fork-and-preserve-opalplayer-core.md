# ADR-0001 — Fork OpalPlayer and preserve the native core

Date: 2026-12-10 · Status: Accepted · Deciders: BananaFlix owner

## Context

BananaFlix needs a real multimedia engine: native playback, torrent streaming,
subtitles, casting, readers and server integrations. Building that engine from
scratch would take years and would duplicate a mature GPL-3.0 codebase. OpalPlayer
already provides a Zig/dvui/libmpv/libtorrent application with a broad media
surface and a real plugin system.

## Decision

1. Fork `OpalPlayer/OpalPlayer` into `salemnopturn/bananaflix`.
2. Preserve the complete upstream Git history and keep an `upstream` remote for
   future synchronization.
3. Treat BananaFlix as the product and OpalPlayer as the credited technological
   core.
4. Add the product layer around the core: identity, pt-BR, brand theme, SDK,
   registry and versioned API. Do not rewrite the playback engine.
5. Keep the GPL-3.0 license and all upstream notices.

## Alternatives considered

| Alternative | Why not |
| --- | --- |
| Rebrand only | Rejected by the product mission; adds no ecosystem layer. |
| Clean-room rewrite | Unjustified duplication and loss of a mature playback core. |
| Build on Electron/Stremio | Replaces a native core with a heavier runtime and changes the product's performance model. |
| Use Jellyfin/Kodi/Plex as the engine | Different architecture; would replace the required core. |

## Consequences

- Upstream updates can be merged through `upstream`.
- Internal module names inherited from upstream (`bananaflix-fmt`, `bananaflix-reflect`,
  `bananaflix-native-c`) remain technical namespace and are documented as such.
- Branding must be changed at the product edges without breaking upstream
  attribution or GPL obligations.
- The first BananaFlix release inherits upstream capabilities but must validate
  them under the new identity and packaging.

## Compliance

- `LICENSE`, `NOTICE`, `THIRD_PARTY_NOTICES.md` and upstream headers are kept.
- The official BananaFlix icon and mascot are separate project assets.
- No upstream copyright notice is removed.

## Migration note (2026-12-10)

The fork was originally created under `salemnopturn/bananaflix`. The official
repository is now `BananaFlix-Media/bananaflix`; the original address is kept
here as historical provenance. Git history and upstream attribution are
unchanged.
