# Test report

Date: 2026-12-10 · Environment: Linux (Ubuntu 24.04 base), 8 cores, 7.5 GiB RAM,
Zig 0.17.0 downloaded from ziglang.org. Local native development headers were
provisioned into a private sysroot because the host lacks system `-dev` packages.

## Executed

| Command | Result | Evidence |
| --- | --- | --- |
| `zig build test` (with private sysroot) | **PASS** (exit 0) | 5,300+ tests, 2 skipped; only failure before the OpenAPI refresh was the committed spec, regenerated from `bananaflix-mcp --openapi` |
| `zig test src/services/api_v1_pure.zig` | **PASS** 5/5 | exact/prefix rewrite, unknown routes, meta, meta detection |
| `python3 -m unittest tests.sdk.test_sdk -v` | **PASS** 13/13 | manifest, digest, index, Ed25519 envelope, CLI, schemas |
| `python3 -m unittest tests.sdk.test_api_contract -v` | **PASS** 5/5 | OpenAPI/router parity, version, permission-order check |
| `python3 scripts/release-media.py v0.10.0` | **PASS** | 1 release visual verified |
| `python3 tests/test_features.py` | **645 passed, 66 failed, 2 warnings, 37 skipped** | Local environment lacks SDL/Pulse/libtorrent dev headers and some native fixtures; failures are split below |

## Live headless smoke test

The rebranded headless binary was built locally with the private sysroot and run
against an isolated `XDG_CONFIG_HOME`:

```
zig-out/bin/bananaflix (19,038,896 bytes, ReleaseFast, -Dheadless=true)
GET /health                              -> 200
GET /api/v1/meta (Bearer token)          -> 200, apiVersion=1, appVersion=0.10.0
GET /api/v1/status (Bearer token)        -> 200
GET /api/v1/nope (Bearer token)          -> 404 with apiVersion=1
```

This exercises the real HTTP server, token file, v1 rewrite and permission path.

`python3 scripts/validate-headless-deploy.py --binary zig-out/bin/bananaflix`
reported **9/9 non-failing steps** (Caddy TLS step skipped because Caddy is not
installed locally): startup, first-admin bootstrap, Range/seek, media identity,
SSE, reconnect, restart persistence and session expiry all passed.

## Feature-suite failure classification (local run)

| Class | Count (approx.) | Examples | Action |
| --- | --- | --- | --- |
| Missing local native headers/tools | 20 | `zig build`, `zig build test`, torrent FFI, deploy binary | Expected to pass on CI runners with the documented dependency set |
| Rebranded expectations not yet updated | 25 | old `packaging/windows/bananaflix.wxs`, `BananaFlix` labels, old paths | Being updated in the rebrand commit |
| Workflow/package tests pending new names | 12 | AUR, Homebrew, release tag env, extension asset naming | Being updated with the rebranded workflows |
| Repository submodule not initialized locally | 5 | `extension/manifest.json` absent | CI checks out submodules |
| Documentation/release artifacts | 4 | missing ADR/quality docs, release visual | Docs added; visual added |
| Genuine follow-up | 0 known at report time | — | Re-run in CI |

## Baseline facts

- Upstream baseline: OpalPlayer v0.9.10, commit `a56c777f`.
- Fork history preserved; `upstream` remote retained.
- Official assets verified byte-for-byte:

```
6bd6ec050c83f985d6bb17df8dab97c85b1379943cf1fea4931c59139e96e21f  assets/brand/ícone.png
c31e484ff52357f87d76da9c33fba58b7c7c92c97b44b5e1f8bfab6e70ef1d42  assets/brand/mascote.png
```

## Not executed locally

- Desktop GUI build (missing SDL2/Pulse/X11 dev packages).
- AppImage/DEB/RPM boot smoke test (CI).
- macOS/Windows/Android/iOS builds (wrong host OS).
- Real-device TV validation (no hardware).

Every unexecuted item is marked in `PLATFORM_MATRIX.md`; none is claimed as
validated.

## Latest local run after migration (2026-12-10)

| Command | Result | Notes |
| --- | --- | --- |
| `zig build test --summary all` (private sysroot for SQLite headers) | **PASS** | 638/638 build steps, 108/108 tests |
| `zig build test-agentic --summary all` | **PASS** | exit 0 |
| `python3 tests/test_features.py` | **704 passed, 6 failed, 2 warnings, 38 skipped** | all 6 failures are missing local native dependencies: `libtorrent/version.hpp`, `sqlite3.h`, `xextproto.pc` |
| OpenAPI regeneration | **PASS** | `x-bananaflix-tier`; 114 operations |
| TV packages | **PASS** | run `48588538210`: Tizen `.wgt`, webOS `.ipk`, Roku zip, tvOS app zip |
| Linux ARM64 | **PASS** | run `48584347242`; artifact contents/hashes inspected |

The local host does not have full SDL/libtorrent/X11 development packages. CI
runners provision them; local missing-dependency failures are not counted as
source failures. Final CI/Android/iOS/experimental runs must be recorded by ID
before this report is used as release evidence.
