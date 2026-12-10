# BananaFlix SDK (Python)

The official Python SDK for building **BananaFlix sources and plugins**. It targets
the executable-plugin protocol that the BananaFlix core already runs: a plugin
directory contains a `manifest.json` plus `search`, `resolve` and optional
`trending` executables that exchange JSON on stdout.

The SDK is deliberately small and dependency-free at runtime. Signing helpers
use `cryptography` only when you ask for them.

```sh
python3 -m pip install -e sdk/python
bfx init ./my-source --id dev.example.my-source --name "My source"
bfx validate ./my-source
bfx digest ./my-source
bfx test ./my-source --query "blender"
```

See `docs/PLUGIN_SOURCE_SDK.md` and `registry/schemas/` for the full contract.

## Status

- Manifest validation: **implemented**
- Executable search/resolve/trending runtime: **implemented**
- Deterministic content digest: **implemented**
- Registry index building and Ed25519 verification: **implemented**
- Official production signing key: **pending owner key ceremony**
- Lua plugin sandbox helpers: **not part of this SDK** (the core owns the Lua gate)
