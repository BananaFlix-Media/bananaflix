# ADR-0004 — BananaFlix brand identity and official assets

Date: 2026-12-10 · Status: Accepted

## Context

The fork needs a distinct product identity while preserving upstream attribution.
Two official images were supplied: a banana with 3D glasses (icon) and a banana in
a cinema chair with popcorn and a neon ring (mascot).

## Decision

1. Preserve `assets/brand/ícone.png` and `assets/brand/mascote.png` byte-for-byte.
   Record their SHA-256 values in `assets/brand/SHA256SUMS`.
2. Keep ASCII-safe copies (`icon.png`, `mascot.png`) for build tools that cannot
   handle Unicode names. Copies must remain byte-identical to the originals.
3. Generate derived sizes into `assets/brand/generated/`; never edit the originals.
4. Use the icon for the app, window, web UI, installer and package identity.
5. Use the mascot in the README, About surface and release materials.
6. Keep the dark/yellow/red/blue-purple palette; preserve upstream credits and
   license notices separately.

## Alternatives

| Alternative | Why not |
| --- | --- |
| Generate new art | Forbidden by the product brief; the supplied art is official. |
| Rename or convert the originals | Loses provenance and may break exact-asset checks. |
| Use the upstream gem logo | Would erase the new product identity. |

## Consequences

- Build tooling consumes the ASCII copies or generated PNGs.
- Any future icon change requires a new decision and new checksums.
- Branding audits can prove the originals were not modified.
