# Quality standards

## Code

- Small, coherent changes; no blind rewrites.
- Shared business logic outside UI modules.
- Bounded buffers, explicit timeouts, checked allocations.
- No secrets in logs, URLs, tests or fixtures.
- Comments explain why, not what.
- Public contracts versioned.

## Tests

- Every fix has a regression test where practical.
- Tests execute real behaviour or inspect the shipped source; no mock-only proof.
- A skipped test is reported as skipped.
- Flaky tests are fixed or quarantined with an issue; they are not called green.

## Documentation

- Distinguish implemented, tested, validated, planned and blocked.
- Link to files that exist.
- Keep install, upgrade and uninstall instructions accurate.
- Update the changelog before a tag.

## Releases

- No empty or partial artifacts.
- SHA-256 for every artifact; signatures where the platform requires them.
- Artifact source commit must equal the tag commit.
- Platform matrix evidence before announcing support.
- Simultaneous launch or an explicit documented block.

## Reviews

- Security-sensitive changes (auth, plugins, updates, filesystem) need an
  explicit threat review.
- License-affecting changes need a licensing audit update.
- A new public API route needs an OpenAPI entry and a contract test.
