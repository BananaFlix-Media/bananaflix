# Security model

## Assets

- User media files and library paths.
- Account tokens for external servers and services.
- The local API bearer token and browser session cookies.
- Plugin content and permission grants.
- Personal history, progress and profiles.
- Release artifacts and update metadata.

## Trust boundaries

| Boundary | Default posture |
| --- | --- |
| Network → local API | Loopback only; bearer token or host session required |
| Web companion → host | Same-origin page, token in memory/session storage; no secrets in URLs |
| Plugin → host | Explicit content approval; permission grant; executable runs as the user |
| Repository → app | Pinned Ed25519 key; exact-byte verification; no automatic install |
| App → external service | User-supplied credentials; TLS; no credential logging |
| Update server → app | HTTPS + SHA-256; signature when the platform provides it |
| LAN remote → host | Explicit opt-in; authentication; documented TLS limitations |

## Controls implemented or inherited

- Owner-readable `api.token` (0600) under the config directory.
- Rate limiting and route capability checks in the core API.
- Credential redaction in logs (`log_redact_pure.zig`).
- Plugin content trust bound to a SHA-256 tree digest.
- Lua allow-list sandbox; executable plugins are explicitly *not* sandboxed.
- Signed add-on repositories with pinned keys.
- Update selection validates URL origin, tag and checksum; platform installers
  enforce signatures where available.
- Compile-time and test-enforced theme contrast.

## Known limitations

1. Executable plugins run with user privileges. There is no OS-level sandbox for
   arbitrary Python/shell plugins; approval is the control.
2. The production registry key is not yet provisioned; the official index is
   empty and unsigned.
3. Release signing depends on owner-controlled certificates (Apple, Android,
   Windows) that are not in the repository.
4. The inherited app includes a built-in browser with WebKit surfaces; browser
   sandboxing follows the platform, not a BananaFlix-specific sandbox.
5. The local API is powerful by design. Do not enable LAN access on untrusted
   networks; LAN sessions may travel over plain HTTP unless a TLS proxy is used.

## Reporting

Do not open a public issue for a vulnerability. Follow `SECURITY.md`. Include the
version, platform, reproduction steps and impact. Never include tokens or
personal media paths.
