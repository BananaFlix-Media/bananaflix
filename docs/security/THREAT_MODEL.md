# Threat model

Method: STRIDE-style review of the local app, its extension system, its update
path and its optional network services.

| Threat | Vector | Impact | Current mitigation | Residual risk |
| --- | --- | --- | --- | --- |
| Malicious source | User installs a plugin that exfiltrates data | High | Content digest approval, explicit permissions, repository signatures, source review | Executable plugins share user privileges |
| Compromised repository key | Attacker signs a malicious repository | High | Key pinned on first add; registry index is discovery-only; rotation creates a new id | A stolen key can serve malicious updates until revoked |
| Adulterated update | MITM or compromised release asset | High | HTTPS, expected asset name/tag, SHA-256; platform signatures | No BananaFlix-owned signing key yet |
| Local API exposure | LAN binding enabled by the user | High | Loopback default, bearer token, rate limits, explicit LAN opt-in | Plain HTTP on LAN unless proxied |
| Token theft | Malware or another local user reads config | High | 0600 permissions, no token logging | Same-user malware can read it |
| Path traversal | Crafted plugin id or media path | Medium | Identifier validation, absolute-path checks, bounded buffers | Third-party parsers may have bugs |
| SSRF | Plugin or source requests internal endpoints | Medium | User-installed plugins are trusted code; inherited HTTP policy | No universal egress allow-list |
| Supply chain | Compromised dependency or action | High | Pinned Zig dependencies, lockfile hashes, CI audits | Action tags are mutable unless SHA-pinned |
| DoS | Expensive search/transcode | Medium | Rate limits, deadlines, bounded queues | Local user can still exhaust resources |
| Credential leak in logs | Debug logging of URLs/headers | High | Redaction helpers; review checklist | New code may bypass redaction |
| Malicious media | Decoder exploit in mpv/ffmpeg | High | Platform sandboxing where available; keep dependencies updated | Decoder bugs are external |
| Registry impersonation | Fake store entry | Medium | Pinned publisher key, signed index, provenance fields | Unsigned development index must not be trusted |

## Out of scope for this release

- Multi-tenant server isolation.
- DRM or protected-content handling.
- Cryptographic verification of every third-party binary downloaded at runtime
  (yt-dlp, models); those are optional tools with their own update paths.
- Formal penetration testing.

## Review triggers

Re-run this model when adding: a public network listener, a new credential type,
a new executable runtime, a store that installs without review, or a cloud sync
service.
