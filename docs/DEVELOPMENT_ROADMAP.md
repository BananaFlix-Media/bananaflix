# Development roadmap

The roadmap is evidence-driven. Dates are intentionally absent until the
platform matrix and owner-controlled signing steps are resolved.

## Stage A — Foundation (current)

- [x] Fork OpalPlayer with full history and upstream remote.
- [x] Official icon and mascot preserved and displayed.
- [x] Product identity in window, About, web UI and packaging.
- [x] Complete pt-BR locale.
- [x] Brand theme preset.
- [x] Python source/plugin SDK, schemas and registry index.
- [x] Versioned `/api/v1` facade and OpenAPI contract.
- [ ] Branding/documentation audit completed.
- [ ] CI green on the rebranded tree.

## Stage B — Core product slice

- [ ] First-run flow under the BananaFlix identity validated on each desktop OS.
- [ ] Local library → metadata → playback path validated end-to-end.
- [ ] Universal search validated across at least four domains.
- [ ] History, resume and profiles validated.
- [ ] Light theme validated for contrast and readability.

## Stage C — API and SDK

- [x] v1 facade and OpenAPI.
- [ ] Publish the SDK to a package index (owner decision; not required for local use).
- [ ] End-to-end plugin test through the host approval flow.
- [ ] Automation examples for MCP clients.

## Stage D — Extension ecosystem

- [ ] Store surface for the BananaFlix registry.
- [ ] Production Ed25519 registry key ceremony (owner).
- [ ] Signed index published from CI.
- [ ] Plugin permission UX validated for every declared requirement.

## Stage E — Media categories

- [ ] Per-domain acceptance suites with real fixtures.
- [ ] Music, podcasts, audiobooks and reading validated on desktop.
- [ ] Live TV/EPG and subtitle workflows validated.
- [ ] Server integrations validated against current Audiobookshelf, Kavita, Komga, Jellyfin and Plex versions.

## Stage F — Platforms

- [ ] Linux x86_64 AppImage/DEB/RPM validated on a clean machine.
- [ ] Linux ARM64 packaging.
- [ ] Windows x86_64 MSI/portable validated.
- [ ] macOS Apple Silicon signed/notarized DMG; Intel source build.
- [ ] Android phone/tablet APK validated.
- [ ] Android TV / Google TV / Fire TV D-pad validation.
- [ ] iOS/iPadOS signed build on device.
- [ ] Tizen, webOS, tvOS and Roku clients (not implemented).
- [ ] Raspberry Pi ARM64 validation.

## Stage G — Launch

- [ ] Security, dependency, license and provenance audits signed off.
- [ ] Simultaneous release criteria met or blockers documented.
- [ ] Tag, release notes, checksums and artifacts verified.
- [ ] Post-release update path validated.

## Blocking external dependencies

| Area | Dependency | Owner |
| --- | --- | --- |
| macOS signing | Apple Developer certificate and notarization credentials | Owner |
| iOS | Signing certificate, provisioning profile, device | Owner |
| Android release | Keystore and secrets | Owner |
| Tizen | Samsung certificate and SDK | Owner |
| webOS | LG developer account and CLI | Owner |
| Roku | Roku developer account and signing | Owner |
| Registry trust | Production Ed25519 private key ceremony | Owner |
| Release approval | GitHub Environment reviewer | Owner |
