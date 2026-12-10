# Repository migration — BananaFlix-Media

Date: 2026-12-10

## Destinations

| Role | URL |
| --- | --- |
| Official repository | `https://github.com/BananaFlix-Media/bananaflix` |
| Previous origin (historical) | `https://github.com/salemnopturn/bananaflix` |
| Upstream technology | `https://github.com/OpalPlayer/OpalPlayer` |

## Strategy

The migration is a normal Git push of the existing history, not a new-history
copy. `main`, its ancestor commits, authors, dates and tags are preserved. The
the deleted previous repository URL is documented as history; the OpalPlayer
remote is retained as `upstream`. No force push, reset, clean or history rewrite is used.

## Reference updates

Current product, installer, updater, documentation and site URLs point at
`BananaFlix-Media/bananaflix`. Historical provenance documents keep the previous
address where they describe where the fork originally lived. Stable reverse-DNS
bundle identifiers retain their existing values so installed applications can
continue to update.

## External configuration that Git cannot migrate

These must be configured by an organization administrator:

- Repository branch protection and rulesets.
- Actions permissions and workflow access.
- Environments and required reviewers (`release`).
- Secrets for Apple signing/notarization, Android keystore, Tizen, webOS, Roku,
  package registries and API keys.
- GitHub Pages source/custom domain, if used.
- GHCR/package visibility and permissions.
- Homebrew tap repository and AUR package ownership.
- Any webhooks, deploy keys and organization-level policies.

Absence of a secret or approval is documented as an external blocker; it is not
simulated with fake credentials or fabricated artifacts.

## Verification

Initial migration commit: `18554a4362ae086d874d99e69acb29d2a9cc4818`.
The official `main` and all 34 existing tags were pushed without force. The
final follow-up commit is recorded by `git log`; workflow evidence is added to
`docs/quality/CI_EVIDENCE.md` once the new-repository runs finish.

## Availability note (observed during migration)

The previous URL `https://github.com/salemnopturn/bananaflix` stopped resolving
after the migration push (observed 2026-12-10). This session did not delete or
rename it. A local Git bundle was created before the push at
`/tmp/opencode/bananaflix-pre-migration.bundle`, and the new repository contains
the complete commit graph and all 34 tags. The old remote was removed from Git after the repository was deleted; the URL
remains only in this historical document. No GitHub Releases existed before the
migration according to the pre-migration audit.
