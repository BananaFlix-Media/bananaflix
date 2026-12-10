# Testing strategy

## Layers

| Layer | Tooling | Scope | Gate |
| --- | --- | --- | --- |
| Zig unit tests | `zig build test` | Pure logic, parsing, security helpers, UI token checks | Blocking |
| Feature contracts | `python3 tests/test_features.py` | Source-level behavioral contracts across domains | Blocking in CI |
| Native fixtures | `zig build test-native-*` | Real SDL/mpv/HTTP/torrent behaviour on a desktop runner | Blocking where supported |
| SDK/API | `python3 -m unittest tests.sdk.*` | Manifest, digest, signature, CLI, router/OpenAPI parity | Blocking |
| i18n parity | feature suite + i18n Zig tests | Every locale resolves every key; no missing glyphs | Blocking |
| Security | log redaction, permission matrix, token/auth tests | No secret leakage, least privilege | Blocking |
| Packaging | AppImage/DEB/RPM/MSI/DMG validation | Artifact exists, runs, checksum matches | Blocking per platform |
| Platform validation | Real device/clean VM | Install, launch, navigate, play/read, exit | Release gate |

## Rules

1. A test must execute the real behaviour or inspect the shipped source, not a copy.
2. A skipped test is reported as skipped; it is not a pass.
3. Do not disable a failing job or add `continue-on-error` to hide a failure.
4. Do not change a test to accept incorrect behaviour. When a product contract
   changes intentionally, update the test and the documentation in the same commit.
5. Every release artifact gets a SHA-256 and, where applicable, a signature.
6. Evidence records the command, environment, tool version, exit code and result.

## Local commands

```sh
zig build test
zig test src/services/api_v1_pure.zig
python3 -m unittest tests.sdk.test_sdk -v
python3 -m unittest tests.sdk.test_api_contract -v
python3 tests/test_features.py
python3 scripts/release-media.py v0.10.0
python3 scripts/check-release-version.py v0.10.0
```

Desktop native tests require SDL2, libmpv, libtorrent, SQLite, X11 and PulseAudio
development headers. A minimal workstation may not have them; CI installs the
full set.

## Evidence location

- `docs/quality/TEST_REPORT.md` — latest executed results.
- `docs/quality/PLATFORM_MATRIX.md` — per-target validation state.
- `tests/results.json` — machine-readable feature-suite output.
- GitHub Actions run logs — per-commit CI evidence.
