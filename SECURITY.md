# Security policy

## Supported versions

Security fixes target the latest `main` and the latest stable release. Pre-release
foundation builds are provided as-is.

## Reporting a vulnerability

Please **do not open a public issue**. Use GitHub's private vulnerability
reporting for `BananaFlix-Media/bananaflix` if enabled, or contact the owner through
GitHub with:

- Affected version and platform.
- A description of the issue and its impact.
- Reproduction steps or a minimal proof of concept.
- Whether the issue is in the core, a plugin, a source, packaging or CI.

Do not include API tokens, credentials, personal media paths or other sensitive
data. You will receive an acknowledgement and a remediation plan when possible.

## Scope

In scope:

- Authentication/authorization flaws in the local API.
- Path traversal, arbitrary file write/read, command injection.
- Plugin trust or signature verification bypass.
- Token/credential exposure in logs or artifacts.
- Update signature/checksum bypass.
- Supply-chain issues in the build.

Out of scope:

- Issues requiring an already-compromised OS account.
- Third-party services’ own vulnerabilities.
- Content the user chose to access.
- Social engineering.

## Disclosure

Coordinate disclosure. Do not publish details before a fix or a mutually agreed
date. The project will credit reporters unless they prefer otherwise.
