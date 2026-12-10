# API versioning

## Surfaces

| Surface | Prefix | Contract | Status |
| --- | --- | --- | --- |
| Public automation API | `/api/v1` | OpenAPI 3.1, additive within v1 | Implemented |
| Inherited core API | `/api` | Used by the bundled web UI and existing integrations | Preserved |
| MCP | stdio via `bananaflix-mcp` | Tool registry with its own OpenAPI | Inherited |
| Webhooks/WebSocket | — | Not implemented as a public v1 contract | Planned |

The v1 facade rewrites to the inherited handlers before the permission check, so
authentication, rate limiting, input validation and audit logging remain in one
implementation. See `src/services/api_v1_pure.zig` for the exact mapping and
`api/openapi/v1.json` for the published contract.

## Rules

1. **Additive changes only within v1.** New optional fields and endpoints are
   allowed. Removing or renaming a field, changing its type, or changing an
   error code requires v2.
2. **Path version is part of the contract.** `/api/v1/catalog/search` is stable;
   `/api/unified_search` is the inherited implementation and may evolve with the
   core.
3. **No silent method changes.** A `GET` that becomes a `POST` is a breaking
   change.
4. **Errors stay machine-readable.** Error bodies contain `error`; v1 adds
   `apiVersion` on unknown-route responses.
5. **Auth is not optional.** Every v1 route except the documented health endpoint
   requires the bearer token or a valid host session, inherited from the core.
6. **Local by default.** The API binds loopback unless the user explicitly
   enables LAN access.
7. **Deprecation window.** A deprecated route remains for at least one minor
   release and is documented in the changelog.
8. **Contract tests.** `tests/sdk/test_api_contract.py` fails when an OpenAPI
   path has no router entry.

## Version discovery

```sh
curl -H "Authorization: Bearer $(cat ~/.config/bananaflix/api.token)" \
  http://127.0.0.1:41595/api/v1/meta
```

The response contains `apiVersion`, `appVersion`, the preserved core baseline,
auth scheme and supported domains.

## Token storage

The token is generated on first launch and stored owner-readable at:

```
<config>/api.token
```

On Linux/macOS `<config>` is `~/.config/bananaflix`; on Windows it is
`%APPDATA%\bananaflix`. Do not paste tokens into issue reports. Rotate from
Settings → Web UI.

## Compatibility with BananaFlix clients

The unversioned `/api` prefix remains served. A client written for the upstream
core continues to work, but new integrations should target `/api/v1` and the
OpenAPI document. The BananaFlix web companion uses the inherited endpoints
because it ships with the binary; that does not make them the public v1 contract.
