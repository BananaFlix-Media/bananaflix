# Integrations, compliance and legal boundaries

Date: 2026-12-11 · Product: BananaFlix · Repository:
`BananaFlix-Media/bananaflix`

## Principle

BananaFlix is a player and aggregation framework. It ships with **no content
sources enabled** and hosts no content. A source being publicly reachable does
not make it authorized for use or redistribution.

## Implemented legitimate integrations

These are implemented through official APIs, user-supplied servers or
user-configurable adapters:

- Metadata/catalogs: TMDB, TVDB, TVmaze, AniList, Jikan, Kitsu, MusicBrainz,
  OpenLibrary, LibriVox, Radio Browser.
- Media servers: Jellyfin, Plex, Emby, Kavita, Komga, Audiobookshelf, OPDS.
- Tracking: Trakt, Simkl, ListenBrainz, scrobbling and history sync where the
  user authorizes it.
- Torrent search/management: the existing engine/plugin interface and
  user-configured indexers; no indexer is enabled by default.
- Reading: MangaDex and user-installed extension sources through the permission
  model; the app does not endorse the content hosted by third parties.
- Local playback, subtitles supplied by the user, IPTV playlists supplied by the
  user, and RSS/podcast feeds.

## Not implemented: gray-area/piracy ecosystems

The following categories from the source survey are deliberately **not
implemented or enabled** because they depend on unauthorized content,
circumvention, unstable scraping of pirate sites or redistribution without
rights:

- CloudStream extension repositories and third-party streaming scrapers.
- Mihon/Tachiyomi/Paperback extensions that point at unauthorized manga hosts.
- Consumet/Anify/Gogoanime/AllAnime/Miruro-type scrapers.
- Third-party Stremio/Kodi addons that resolve unauthorized streams.
- AudioBookBay and indexers whose primary purpose is unauthorized copies.
- Subtitle scrapers of sites without clear authorization (Legendas.tv,
  Addic7ed, YIFY Subtitles, Subtitle Cat, Podnapisi).
- Any DRM, paywall, authentication or access-control bypass.

No code was added to circumvent those controls. No source is enabled by default.

## User-installed extensions

The extension protocol is a capability, not an endorsement. A user can install a
source/plugin only after content approval and explicit permissions. The host
validates manifests, bounds execution, applies timeouts and isolates failures.
A registry listing does not grant trust or legality.

## Audit evidence

- `npm audit --audit-level=high --omit=dev` for the site and extension.
- High/critical website findings were resolved by updating Astro/Vite/devalue
  within the compatible major range; remaining findings are moderate transitive
  issues from `svgo`/`css-select`.
- The `Security` workflow runs npm audits and emits CycloneDX SBOMs.
- `SECURITY.md`, `SECURITY_MODEL.md` and `THREAT_MODEL.md` cover the local API,
  plugins, credentials and update integrity.

## External actions

Production Ed25519 registry keys, store signing certificates and legal review of
individual third-party sources remain owner responsibilities. No legal opinion is
claimed by this technical audit.
