# API specification

The authoritative machine-readable contract is
[`api/openapi/v1.json`](../../api/openapi/v1.json). This page explains the
shape; it does not replace the OpenAPI document.

## Base URL

```
http://127.0.0.1:41595/api/v1
```

Loopback by default. LAN binding is an explicit user setting.

## Authentication

`Authorization: Bearer <token>`, where the token is `<config>/api.token`.
Browser sessions use an HttpOnly cookie. See `docs/api/API_VERSIONING.md`.

## Response conventions

- JSON, UTF-8.
- Successful collections return the core's existing shape (arrays/objects).
- Errors: `{"error": "..."}`; unknown v1 routes also include `apiVersion`.
- No envelope is imposed on inherited payloads; the version is in the path and
  `/meta`.

## Domains

| Prefix | Purpose |
| --- | --- |
| `/meta`, `/status` | Discovery and host state |
| `/catalog/*` | Search, home, recommendations, calendar |
| `/library`, `/history`, `/queue`, `/collections` | User state |
| `/live-tv`, `/anime`, `/music`, `/podcasts` | Domain operations |
| `/sources`, `/plugins` | Source/plugin inventory and lifecycle |
| `/profiles`, `/localization` | Household and language state |

## Error codes

| HTTP | Meaning |
| --- | --- |
| 400 | Malformed request/query |
| 401 | Missing/invalid credential |
| 403 | Permission denied by the route matrix |
| 404 | Unknown resource or v1 route |
| 409 | Conflict / already exists |
| 429 | Rate limited |
| 500 | Internal failure (no secrets in body) |

## Contract tests

`tests/sdk/test_api_contract.py` verifies that every documented path has a v1
router entry and that the rewrite happens before the permission check.
