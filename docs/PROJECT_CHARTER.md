# BananaFlix project charter

## Identity

- **Product:** BananaFlix
- **Repository:** https://github.com/BananaFlix-Media/bananaflix
- **Owner:** BananaFlix-Media
- **License:** GPL-3.0-only (pending final compatibility audit; see `docs/licensing/`)
- **Core:** OpalPlayer, preserved as a fork with full upstream history
- **Version at charter:** 0.10.0 (pre-release foundation)

## Mission

Build a universal, local-first, open-source media ecosystem: one application for
films, series, anime, live TV, music, radio, podcasts, audiobooks, books, manga
and comics, extensible through documented sources and plugins, with a stable
automation API and a sustainable path to multiplatform distribution.

## Non-goals

- A DRM-circumvention tool, paywall bypass, or catalogue of unlicensed content.
- A thin rename of OpalPlayer with no product layer of its own.
- A collection of unrelated apps that share a window.
- A cloud service that the core experience depends on.
- Claiming platform support from the existence of code alone.

## Principles

1. Local-first: core functionality works without an account or a BananaFlix server.
2. Preserve the core: the OpalPlayer playback path is not rewritten without a documented reason.
3. One product: shared contracts, profiles, history, library and search across domains.
4. Explicit trust: sources and plugins require user approval; registry listing is discovery, not trust.
5. Evidence over claims: implemented, tested, compiled and validated are distinct states.
6. Legibility: APIs, manifests, permissions and updates are documented and versioned.
7. Licensing hygiene: upstream notices and third-party terms are preserved.
8. Accessibility: keyboard, remote, contrast, scaling and reduced motion are requirements, not extras.

## Authority and change control

Architectural decisions are recorded in `docs/decisions/ADR/`. A decision that
replaces the playback core, changes the license, or breaks a public v1 contract
requires a new ADR and owner approval. Routine engineering changes follow the
normal review and CI process.

## Success criteria for the first public release

The first release is simultaneous across every platform that passes the matrix in
`docs/quality/PLATFORM_MATRIX.md`, with validated artifacts, completed audits,
and an honest scope statement. A partial distribution must not be presented as the
complete multiplatform launch.
