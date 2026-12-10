# Integration architecture

## Patterns

| Integration | Protocol | Auth | Direction | Failure handling |
| --- | --- | --- | --- | --- |
| Audiobookshelf | REST | Token/JWT per current docs | Pull | Timeout + reconnect state |
| Kavita | REST/OpenAPI | API key / login per docs | Pull | Bounded retries |
| Komga | REST/OpenAPI + OPDS | Basic/API auth | Pull | Timeout |
| Jellyfin | REST | Access token | Pull/play | Reconnect |
| Plex | REST | Plex token | Pull/play | Reconnect + restore |
| OPDS | Atom/OPDS | Per catalogue | Pull | Timeout |
| TMDB | REST | Read token | Metadata | Cache + fallback |
| Podcasts | RSS/Atom | None | Pull | Conditional fetch |
| IPTV | M3U/XMLTV | Optional | Pull | Parse diagnostics |
| Stremio add-ons | HTTP JSON | Optional | Pull | Source status surfaced |
| Add-on repositories | HTTP + Ed25519 | Pinned key | Pull | Signature failure = reject |

## Rules

1. Every outbound module has a timeout, a size cap and cancellation.
2. Credentials come from the user or the credential store, never from source
   code or URLs.
3. An integration is optional; local files must work without it.
4. A server API version is recorded in diagnostics; unsupported versions fail
   with a clear message.
5. Response data is treated as untrusted.
6. No integration may silently install code or enable a source.
7. Compatibility is validated per server release; docs link to current official
   API documentation.

## Reference projects

Stremio, Jellyfin, Audiobookshelf, Kavita, Komga, Calibre, Komikku, Suwayomi,
SCANCORE, AList, Metaflux, TMDB and Harbor are references or external services,
not bundled code. Their licenses and terms apply.
