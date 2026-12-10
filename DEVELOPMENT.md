# Development

## Toolchain

- **Zig 0.17.0** (`mise install` reads `mise.toml`).
- SQLite, libmpv, libtorrent-rasterbar, SDL2 and FFmpeg development packages.
- Linux desktop also needs X11/Xext, PulseAudio and GL headers.
- macOS: Xcode command line tools, Homebrew dependencies from
  `scripts/install-macos-deps.sh`.
- Windows: MSYS2/MINGW64 with SQLite, libmpv and libtorrent.
- Python 3.10+ for the SDK and feature tests.

## Build

```sh
zig build                     # desktop binary at zig-out/bin/bananaflix
zig build -Dheadless=true     # server/web UI
zig build test                # unit + feature-level Zig tests
zig build bananaflix-mcp      # MCP bridge only (no GUI)
```

The desktop build needs the native development headers. If you have them in a
non-standard prefix, pass `-Dnative-prefix=/path` and `--search-prefix`.

## Run

```sh
./zig-out/bin/bananaflix
```

First launch: open a file or browse the sources you enable. No BananaFlix account
is required.

## SDK

```sh
python3 -m pip install -e sdk/python
bfx validate examples/plugins/bananaflix-hello
bfx test examples/plugins/bananaflix-hello --query bunny
python3 -m unittest tests.sdk.test_sdk -v
python3 -m unittest tests.sdk.test_api_contract -v
```

## Feature suite

```sh
python3 tests/test_features.py
```

The suite is source-contract heavy and runs on macOS in CI because some tests
build native fixtures. `tests/results.json` contains the last machine-readable
result.

## Release

```sh
python3 scripts/check-release-version.py v0.10.0
python3 scripts/release-media.py v0.10.0
```

Then follow `docs/release/RELEASE_PROCESS.md` and the approval gate in the
`release` GitHub Environment. Do not tag before CI and the platform matrix are
green.

## Code layout

See `docs/architecture/MODULE_ARCHITECTURE.md`. Keep new business logic out of UI
modules and new presentation imports out of services; the architecture check
enforces this with a baseline exception list.
