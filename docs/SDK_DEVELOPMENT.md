# SDK development

## Layout

```
sdk/python/
  pyproject.toml
  bananaflix_sdk/
    manifest.py
    digest.py
    runtime.py
    registry.py
    cli.py
  tests/          # maintained in tests/sdk at repo root
```

## Test locally

```sh
python3 -m pip install -e sdk/python
python3 -m unittest tests.sdk.test_sdk -v
python3 -m unittest tests.sdk.test_api_contract -v
bfx validate examples/plugins/bananaflix-hello
bfx test examples/plugins/bananaflix-hello --query bunny
```

## Adding a command

1. Add the parser and handler in `cli.py`.
2. Return an integer exit code; print diagnostics to stderr.
3. Add a unit test that runs the real command.
4. Document the command in `docs/PLUGIN_SOURCE_SDK.md`.
5. Keep the runtime dependency-free; optional signing uses `cryptography`.

## Manifest changes

- Additive fields go under `bananaflix`.
- Core fields remain compatible with the inherited loader.
- A breaking change increments `bananaflix.schemaVersion` and updates the JSON
  Schema plus validation tests.

## Release

The SDK is not yet published to PyPI. The owner must decide the package name,
declare the license classifier and complete a release audit before publishing.
