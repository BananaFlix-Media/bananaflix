# Source registry

## Files

| Path | Purpose |
| --- | --- |
| `registry/index.json` | Development index (empty, unsigned) |
| `registry/schemas/plugin-manifest.schema.json` | Manifest contract |
| `registry/schemas/registry-index.schema.json` | Index contract |
| `registry/schemas/signed-envelope.schema.json` | Ed25519 envelope |
| `registry/policies/PUBLISHING.md` | Curation and trust policy |

## Trust chain

```
registry index (signed, optional)
  -> repository entry (URL + pinned public key)
    -> signed repository manifest (Ed25519 over exact bytes)
      -> add-on/plugin bundle (content digest)
        -> user approval + permission grant
          -> execution
```

At every step the next step is a *suggestion*, not automatic trust. Listing in
the index does not install or enable anything.

## Production ceremony

The official index is **unsigned** in this release. Before claiming verified
publishers:

1. Generate an Ed25519 key offline.
2. Store the private key in the protected `REGISTRY_SIGNING_KEY` environment.
3. Publish the public key at `registry/keys/official.pub`.
4. Sign `registry/index.json` into `index.signed.json` in CI.
5. Verify with `bfx verify` before upload.
6. Never commit the private key.

## Adding an entry

1. Publish a signed repository with a stable publisher key.
2. Add an entry with HTTPS URL, 64-hex key, categories and license.
3. Validate with `bfx index` and the JSON schemas.
4. Sign the index (production) and verify the signature.
5. Submit a pull request; a maintainer reviews the policy, not the content's
   legality for every jurisdiction.

## Removal

Delisting stops discovery. It does not uninstall a user's plugin or revoke an
already granted permission. Security removals are documented with an advisory.
