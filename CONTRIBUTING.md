# Contributing to BananaFlix

Thank you for helping. BananaFlix is a GPL-3.0 fork of OpalPlayer. Contributions
must respect upstream attribution and third-party licenses.

## Before you start

- Read `docs/PROJECT_CHARTER.md` and `docs/architecture/MODULE_ARCHITECTURE.md`.
- For a new media category, open a design issue/ADR first.
- Do not copy code from another project without a license audit.
- Do not add telemetry, cloud dependencies or DRM circumvention.

## Development

1. Fork the official repository.
2. Create a topic branch.
3. Make a small, coherent change with tests.
4. Run `zig build test` and the relevant feature tests.
5. Add or update documentation in the same commit.
6. Open a pull request describing the problem, the fix and the evidence.

## Commit messages

Use a clear prefix (`feat:`, `fix:`, `docs:`, `test:`, `build:`, `chore:`) and
describe the behaviour. Do not add AI co-author trailers. Do not rewrite
published history.

## Third-party code

- Record the license and compatibility in `docs/licensing/`.
- Preserve copyright headers.
- Do not vendor code without an ADR and an audit.

## Translations

The interface uses `src/core/locales/en.zig` as the key source. Add a locale file
with every key and register it in `src/core/i18n_pure.zig`. Never change an
English key name without updating every locale.

## Reporting bugs

Include the version, platform, architecture, steps, expected/actual behaviour and
whether the source is local, a server or a plugin. Never include tokens or private
media paths.

## Security

Follow `SECURITY.md`.
