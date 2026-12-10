# Store architecture

## Scope

The store discovers and manages sources, plugins, modules and integrations. It
does not sell content and does not bypass provider terms.

## Surfaces

| Surface | Current state |
| --- | --- |
| Inherited Plugins/Sources manager | Implemented (upstream) |
| Signed add-on repositories | Implemented (upstream) |
| BananaFlix registry index | Implemented (empty development index) |
| Registry-aware store UI | Planned |
| Automatic update notifications | Inherited |

## Data flow

```
index (curated, signed)
  -> repository entry (pinned key)
    -> signed catalog (verified bytes)
      -> add-on metadata (name, version, permissions, panel)
        -> user consent
          -> install into user config
            -> content trust approval
              -> permission grant
                -> execution
```

## Rules

1. The store shows publisher, version, license, permissions and provenance.
2. Installation is explicit; no silent dependency installs.
3. Updates re-verify signatures and content digests.
4. A revoked key or entry stops new installs; it does not secretly uninstall.
5. Telemetry about installs is **not** collected by default.
6. A store listing is not an endorsement of content legality.

## Implementation path

1. Serve `registry/index.json` from a documented HTTPS location.
2. Add a store surface that reads the index and displays entries.
3. Reuse the inherited add-on installer for signed repositories.
4. Add an SDK check that a repository's public key matches the index entry.
5. Add end-to-end tests with a local signed repository fixture.
6. Complete the production key ceremony before enabling verified badges.
