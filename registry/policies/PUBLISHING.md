# Registry publishing policy

The BananaFlix registry is a **curated, signed index of source repositories**.
It is not a content catalog and it is not a trust shortcut.

## What the index may contain

- A stable entry `id` (lowercase, dot/dash/underscore, 2–64 chars).
- A human name and a short description.
- An HTTPS repository URL.
- The publisher's Ed25519 public key (64 lowercase hex chars).
- Optional version, content digest (`sha256:`), categories, tags, license and
  upstream repository.

## Rules

1. **No review bypass.** Being listed means the entry is discoverable. The app
   still verifies the signed repository with the pinned key, and the user still
   approves every executable plugin's content and permissions.
2. **No silent installation.** An index entry cannot install, enable or update
   anything by itself.
3. **No credential collection.** Entries must not ask for BananaFlix, GitHub or
   platform credentials. Service credentials belong to the user, in the app's
   credential store.
4. **No DRM circumvention, paywall bypass or unauthorized content.** Entries
   that do so are rejected.
5. **Licensing.** The referenced repository must declare a license compatible
   with the code it distributes. GPL-3.0-or-later is the BananaFlix default.
6. **Key hygiene.** A publisher key is pinned on first add. Rotation requires a
   new entry id and a transparent migration note.
7. **Removal.** An entry can be delisted at any time. Delisting never deletes a
   user's installed plugin; it only stops new discovery.

## Production key ceremony (pending)

`registry/index.json` is currently an **empty unsigned development index**. The
production index must be signed with an Ed25519 key held by the project owner:

1. Generate the key offline: `bfx` accepts a 32-byte hex private key.
2. Store the private key only in the protected `REGISTRY_SIGNING_KEY` GitHub
   Environment secret.
3. Publish the public key in `registry/keys/official.pub` and in the app's
   pinned configuration.
4. Sign `registry/index.json` into `registry/index.signed.json` in CI, verify it
   with `bfx verify` before upload, and never commit the private key.

Until that ceremony is complete, the store must treat the registry as
**development-only** and must not claim verified publisher status.
