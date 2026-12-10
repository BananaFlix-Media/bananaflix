# Data model

## Local storage

- SQLite database: `bananaflix.db` in the config/profile directory.
- Profile databases: `<config>/profiles/<id>/bananaflix.db`.
- Household/auth database: shared tables in the default database.
- Cache: posters, subtitles, thumbnails and model files under the cache dir.
- API token: owner-readable `<config>/api.token`.
- Setup token: one-time `<config>/setup.token`, removed after first admin.

## Core entities

| Entity | Identity | Notes |
| --- | --- | --- |
| Profile | 16-hex id | Isolated data directory; default profile shares household tables |
| Media item | Domain + stable id | Film/series/anime/book/comic/track/episode |
| Source | Plugin id + version | Installed content/source provider |
| Provider route | Source + media id + episode | Candidate playback/read route |
| Library entry | Item + root | Local or remote library membership |
| History entry | Item + profile | Last position, timestamp, completion |
| Favourite / list | Profile + item | Local, exportable |
| Collection | Profile + name | Ordered item set |
| Playback session | Item + device | Optional cast/party/sync state |
| Plugin trust | Plugin id + tree digest | Content approval |
| Permission grant | Plugin id + sorted requirements | One-time user grant |
| Repository | URL + pinned Ed25519 key | Signed source repository |
| Registry entry | Stable id | Discovery metadata, never install authority |

## Metadata separation

User-supplied metadata, cached remote metadata and provider metadata remain
distinct. A conflict policy chooses precedence; remote data never silently
overwrites a user edit.

## Migrations

- Config/cache/database names migrate from `bananaflix`/`zigzag` once, without
  overwriting an existing BananaFlix tree.
- Schema migrations are applied before the database is opened by workers.
- Destructive migrations require a backup or a documented recovery path.
