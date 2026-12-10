# Release process

## Preconditions

1. `main` is green in every required workflow.
2. `zig build test` passes.
3. Feature, SDK and API contract suites pass.
4. The platform matrix has validation evidence for every advertised target.
5. `docs/quality/BRANDING_AND_DOCUMENTATION_AUDIT.md` and
   `docs/quality/GIT_PROVENANCE_AUDIT.md` are current.
6. `docs/release/RELEASE_READINESS.md` says the simultaneous launch criteria are met.
7. The `release` GitHub Environment has a required reviewer.

## Steps

1. Update `build.zig.zon` version and `CHANGELOG.md` `## vX.Y.Z`.
2. Add `assets/releases/vX.Y.Z/` and `docs/releases/vX.Y.Z/media.json`.
3. Run `python3 scripts/check-release-version.py vX.Y.Z`.
4. Run `python3 scripts/release-media.py vX.Y.Z`.
5. Commit, push `main`, wait for CI.
6. Create the tag `vX.Y.Z` on the validated commit and push it.
7. The `release.yml` workflow builds artifacts; the `publish` job waits for the
   environment approval.
8. Approve only after verifying the workflow inputs, artifacts and checksums.
9. Verify the release page, SHA256SUMS.txt, downloads and installation.
10. Record the release evidence in `docs/release/RELEASE_READINESS.md`.

## Rules

- No force push, no history rewrite.
- No empty or partial package.
- No release without the required audits.
- A blocked platform is documented, not hidden or removed from the matrix.
- A partial distribution must not be presented as the complete launch.

## Required secrets / environments (owner)

| Name | Purpose | State |
| --- | --- | --- |
| `release` Environment | Required reviewer before publish | Configure in GitHub |
| Apple certificate/notarization | macOS/iOS signing | Not configured |
| Android keystore secrets | Release APK signing | Not configured |
| `AUR_SSH_PRIVATE_KEY` | AUR publish | Optional, gated |
| Registry signing key | Production index | Not configured |
