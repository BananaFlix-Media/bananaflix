# Update and distribution

## Channels

- GitHub Releases: official binaries and source.
- Package managers: Homebrew (macOS), AUR (Arch), distro packages where built.
- Optional future stores; no submission without owner acceptance.

## Update flow

1. Fetch release metadata from `api.github.com/repos/salemnopturn/bananaflix`.
2. Reject tags that do not match the semantic version and platform.
3. Select an asset by exact expected name and origin.
4. Download, verify size and SHA-256 from `SHA256SUMS.txt`.
5. Verify the platform signature where one exists.
6. Check compatibility and version monotonicity.
7. Install atomically; keep the previous version for rollback when possible.
8. Migrate data only after successful installation.

## Platform rules

| Platform | Mechanism | Notes |
| --- | --- | --- |
| Linux AppImage | Replace AppImage atomically | User-initiated |
| Linux DEB/RPM | Package manager | App does not self-update |
| Snap/Flatpak | Store | Sandbox rules |
| Windows MSI | Installer | Signature required for release |
| macOS DMG/zip | In-app updater for app bundle | Apple signing/notarization |
| Android | APK/AAB | OS installer / store |
| iOS | App Store or signed IPA | No silent self-update |
| TV | Platform store or sideload | Per platform |

## Artifact requirements

Every release provides: version, platform, architecture, changelog, install and
upgrade instructions, compatibility, SHA-256, signatures where applicable, and
provenance. Artifacts must come from the tagged commit.

## Rollback

Keep the previous known-good package. A failed migration must leave the old
database and config readable; no destructive migration without a backup path.

## Current state

No public release has been published from this tree. The AppImage and platform
packages are CI-prepared; validation and signing are pending.
