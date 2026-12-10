# ADR-0003 — Python SDK and signed registry for sources

Date: 2026-12-10 · Status: Accepted

## Context

The core already runs executable plugins (JSON over stdio) and verifies
Ed25519-signed add-on repositories. There was no official authoring SDK, no
versioned manifest superset for categories/licensing, and no BananaFlix registry
with a documented publishing policy.

## Decision

1. Ship a standard-library-first Python SDK under `sdk/python` with `bfx`
   commands for init/validate/digest/test/index/verify.
2. Keep the core's `manifest.json` fields as the compatibility surface and add a
   namespaced `bananaflix` block for registry metadata.
3. Define JSON Schemas under `registry/schemas/` for the manifest, index and
   signed envelope.
4. Add an empty, unsigned development index and a policy requiring a production
   Ed25519 key ceremony before trust is claimed.
5. Verification reuses the core's envelope format: exact manifest bytes + hex
   Ed25519 signature.

## Alternatives

| Alternative | Why not |
| --- | --- |
| Node/TypeScript runtime in the core | Adds a heavy runtime dependency to a native app. |
| No SDK | Pushes every author to reverse-engineer an internal protocol. |
| Automatic installation from an index | Violates explicit trust and least privilege. |

## Consequences

- The SDK is optional for users and does not change playback.
- Executable plugins still run with user privileges; approval remains the control.
- The production registry is blocked on the owner's key ceremony.
