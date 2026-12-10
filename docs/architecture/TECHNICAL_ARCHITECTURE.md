# Technical architecture

## Baseline

- Upstream: OpalPlayer v0.9.10, commit `a56c777f`.
- Language: Zig 0.17 with C/C++ interop.
- UI: dvui (SDL2 backend).
- Playback: libmpv; torrents: libtorrent-rasterbar; storage: SQLite +
  sqlite-vec; terminal: libghostty-vt; optional ML: ONNX Runtime, whisper.cpp,
  sherpa-onnx.
- One binary with a compile-time headless entry (`-Dheadless=true`) for the
  server/web-UI flavor. There is no second codebase.

## Layers

```
┌─────────────────────────────────────────────────────────────┐
│ Clients                                                     │
│  Desktop (Zig/dvui) · Web companion · Android/iOS (preview) │
├─────────────────────────────────────────────────────────────┤
│ BananaFlix product layer (this fork)                        │
│  identity · pt-BR · brand theme · /api/v1 facade            │
│  SDK · registry schemas · audits · release engineering      │
├─────────────────────────────────────────────────────────────┤
│ Universal services (inherited, preserved)                   │
│  catalog · sources · route resolver · plugins · libraries   │
│  metadata · localization · playback · reading · updates     │
│  profiles · device pairing · optional sync                  │
├─────────────────────────────────────────────────────────────┤
│ OpalPlayer core                                             │
│  libmpv · libtorrent · SQLite · SDL2 · dvui · platform glue │
└─────────────────────────────────────────────────────────────┘
```

## Identity boundaries

- `src/core/paths.zig` owns config/cache/data paths. BananaFlix uses
  `bananaflix`; a one-time migration copies `bananaflix`/`zigzag` data when the new
  directory does not already have it.
- `src/core/app_meta.zig` owns version, User-Agent and repository URL.
- `src/ui/theme.zig` owns the brand preset and the compile-time contrast gate.
- Packaging and CI own the external slug: `bananaflix`, `app.bananaflix`.
- Internal module aliases such as `bananaflix-native-c` and `bananaflix-fmt` remain as
  technical namespace inherited from upstream; they are not product names.

## API facade

`src/services/api_v1_pure.zig` maps `/api/v1/*` to existing handlers. The rewrite
happens in `src/services/remote.zig` before `access_pure.allowsRoute`, preserving
the permission matrix. `/api/v1/meta` is served by the facade itself.

## Extension boundaries

- Executable plugins: JSON over stdio; content approval bound to a tree digest;
  optional Lua sandbox with a module allow-list.
- Signed repositories: Ed25519 over exact manifest bytes.
- BananaFlix SDK: validates manifests, computes digests, builds indexes and
  verifies envelopes. It does not grant trust.

## Reading and audio

Books/comics use reader adapters; audio uses the core's audio paths. Neither
replaces libmpv for audiovisual playback.

## Failure isolation

- Network calls have deadlines; UI work runs off the frame thread where possible.
- Playback and torrent sessions are owned by the core.
- Plugins fail closed when approvals or permissions are missing.
- Updates are checked and downloaded but installation respects platform rules.

## Distribution

The Rust-free toolchain means the release workflow is the canonical build
environment: Ubuntu 24.04 for Linux packages, macOS for the app bundle, MSYS2 for
Windows, Gradle for Android and Xcode for iOS. Local desktop builds require the
system development headers listed in `DEVELOPMENT.md`.

## Non-decisions

- No microservices. Modules are internal.
- No Electron shell.
- No mandatory BananaFlix server.
- No replacement playback engine.
