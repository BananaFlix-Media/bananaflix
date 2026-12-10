# Plugin and source SDK

BananaFlix inherits OpalPlayer's two extension paths and adds an official SDK
around the executable path.

## 1. Executable plugin contract (stable)

A plugin is a directory containing:

```
manifest.json
search        # executable: search <query> -> JSON array
resolve       # executable: resolve <id> [episode] -> JSON object
trending      # optional: trending -> JSON array
```

The host runs one executable and reads exactly one JSON value from stdout.
Diagnostics go to stderr; a non-zero exit is a failure.

### Search result

```json
{
  "id": "show-1",
  "title": "My show",
  "type": "video",
  "episodes": 2,
  "year": "2026",
  "overview": "...",
  "poster_url": "https://...",
  "stream_url": "https://... (optional direct play)"
}
```

### Resolve result

```json
{
  "url": "https://media.example/episode-1.m3u8",
  "quality": "1080p",
  "language": "en",
  "headers": { "Referer": "https://player.example/", "Origin": "https://player.example" }
}
```

Only `Referer`, `Origin` and `User-Agent` headers are forwarded. Do not put
secrets in a URL. A magnet/`infoHash` is a torrent source, not a direct URL.

### Manifest

The core reads `name`, `version`, `description`, `author`, `require` and
`allow_unsafe`. BananaFlix adds a namespaced block:

```json
{
  "name": "My source",
  "version": "1.0.0",
  "description": "What it provides",
  "author": "You",
  "allow_unsafe": false,
  "bananaflix": {
    "schemaVersion": 1,
    "id": "app.example.my-source",
    "license": "GPL-3.0-or-later",
    "categories": ["movies"],
    "capabilities": ["search", "resolve"],
    "requires": ["network"]
  }
}
```

`requires` is descriptive: the host does not sandbox arbitrary executables. The
content approval is bound to a SHA-256 digest of the complete plugin tree, and a
Lua plugin additionally gets the core's allow-list sandbox. An executable plugin
runs with the user's privileges; install only code you trust.

## 2. Python SDK

```sh
python3 -m pip install -e sdk/python
bfx init ./my-source --id app.example.my-source --name "My source" --category movies
bfx validate ./my-source
bfx digest ./my-source
bfx test ./my-source --query "bunny"
```

Package contents:

| Module | Purpose |
| --- | --- |
| `manifest.py` | Dataclass, limits, category/capability/requirement validation |
| `digest.py` | Deterministic `sha256:` tree digest and canonical JSON |
| `runtime.py` | `Source` base class and stdio dispatch helpers |
| `registry.py` | Index entries, canonical index, Ed25519 sign/verify |
| `cli.py` | `bfx` commands |

The SDK is GPL-3.0-or-later and depends only on the Python standard library at
runtime. Signing uses `cryptography` when installed.

## 3. Registry

- `registry/schemas/plugin-manifest.schema.json`
- `registry/schemas/registry-index.schema.json`
- `registry/schemas/signed-envelope.schema.json`
- `registry/index.json` — currently empty and unsigned (development).
- `registry/policies/PUBLISHING.md` — curation, trust and key ceremony.

An index entry is a suggestion. The host still verifies the repository's Ed25519
signature with the pinned key and asks the user to approve executable content.

## 4. Versioning

- Manifest `bananaflix.schemaVersion`: integer, currently `1`.
- SDK package version: semantic.
- Registry index `version`: `1`.
- Signed envelope: `{"manifest": "<exact utf-8>", "signature": "<128 hex>"}`.

Breaking the executable protocol or manifest meaning requires a new schema
version and a migration window.

## 5. What is not implemented

- A production signing key is not present in the repository.
- The app's store UI does not yet consume the BananaFlix registry; it uses the
  inherited add-on/plugin manager.
- JavaScript/TypeScript and Lua SDK helpers are not part of this package; Lua
  plugins use the core's documented sandbox instead.
