# ADR-0002 — Versioned API facade over inherited routes

Date: 2026-12-10 · Status: Accepted

## Context

The inherited core exposes a capable local API (`/api/status`,
`/api/unified_search`, `/api/library`, …) with authentication, rate limits and a
permission matrix. A new ecosystem needs a stable contract that can evolve without
breaking every client and without duplicating the handlers.

## Decision

Add `/api/v1/*` as a **rewrite facade** in
`src/services/remote.zig` + `src/services/api_v1_pure.zig`.

- Exact leaf mappings and domain prefixes map to existing core paths.
- The rewrite happens before `access_pure.allowsRoute`, so permissions, actions
  and validation stay in one implementation.
- `/api/v1/meta` is served by the facade and advertises version, app version,
  core baseline, auth and domains.
- `api/openapi/v1.json` is the published contract.
- `tests/sdk/test_api_contract.py` fails when a documented path has no router entry.

## Alternatives

| Alternative | Why not |
| --- | --- |
| Duplicate handlers under /v1 | Doubles validation and permission logic; drift is inevitable. |
| Break the inherited /api | Breaks the bundled web UI and existing users. |
| GraphQL | No concrete consumer or need; adds complexity. |

## Consequences

- v1 is additive; breaking changes require `/api/v2`.
- The unversioned API remains for the companion and legacy clients.
- The facade must be updated when a new core capability is promoted to v1.
