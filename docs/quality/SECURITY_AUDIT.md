# Security audit (internal)

Date: 2026-12-10 · Scope: BananaFlix product layer and rebranded core at 0.10.0.

## Reviewed

- `src/services/remote.zig` authentication, rewrite order and permission checks.
- `src/services/access_pure.zig` route capability matrix.
- `src/services/api_v1_pure.zig` (no new data access; rewrite only).
- Plugin trust/permissions (`plugins.zig`, `plugin_permissions_pure.zig`,
  `plugins_trust.zig`).
- Signed repository verification (`addon_repo_pure.zig`).
- Path migration (`paths.zig`): no overwrite of existing BananaFlix data.
- SDK manifest validation and digests (`sdk/python`).
- Update URL/asset matching (`updater*.zig`).
- CI secrets usage and permissions.

## Findings

| ID | Severity | Finding | Status |
| --- | --- | --- | --- |
| S1 | Medium | Executable plugins are not OS-sandboxed; documented limitation. | Accepted, documented |
| S2 | Medium | Registry production key not provisioned; development index is unsigned. | Blocked on owner |
| S3 | Low | Legacy `BANANAFLIX_*` env aliases remain accepted for migration. | Accepted |
| S4 | Low | Some source comments retain upstream `OpalPlayer` references. | Accepted (provenance) |
| S5 | Medium | Release artifacts are not signed by BananaFlix keys yet. | Blocked on owner |
| S6 | Info | v1 facade reuses the core permission matrix; no bypass introduced. | Verified by test |

## Positive controls verified

- `/api/v1` rewrite executes before `allowsRoute`; the contract test asserts the
  order and the router is covered by Zig unit tests.
- The API token remains owner-readable; no token is logged by the new code.
- The SDK never installs or enables a plugin; it only validates and packages.
- Ed25519 verification uses exact manifest bytes and a pinned key.
- Existing BananaFlix data is never overwritten by migration.
- The brand theme passes the compile-time contrast gate.

## Not performed

- External penetration test.
- Fuzzing of third-party parsers.
- Reproducible-build verification.
- Signature verification of every downloaded optional model/tool.
- Real-device network attack testing.

## Recommendation

Complete the owner key ceremonies, enable the release environment reviewer, run
dependency and secret scanning in CI, and schedule an independent review before
calling the project production-ready.

## Migration addendum (2026-12-10)

- Official repository is `BananaFlix-Media/bananaflix`; `origin` uses the
  organization; the deleted historical repository is no longer configured as a remote.
- The `release` Environment was created with `XjonathandebritoX` as required
  reviewer. Publishing still requires the owner's approval.
- No signing secrets were present or fabricated. Android remains debug-signed
  without a keystore; Apple/Tizen/webOS/Roku signing remains external.
- GitHub Pages was enabled for the site workflow; the canonical URL is
  `https://bananaflix-media.github.io/bananaflix/`.
- Actions default token permissions remain `read`; jobs that need write access
  declare it explicitly.
- The previous repository's disappearance was not caused by this session; the
  new repository contains the full commit graph and tags.
