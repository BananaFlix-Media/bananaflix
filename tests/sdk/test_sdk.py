#!/usr/bin/env python3
"""BananaFlix SDK and registry tests (stdlib unittest, no network)."""

from __future__ import annotations

import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "sdk" / "python"))

from bananaflix_sdk import (  # noqa: E402
    Manifest,
    build_index,
    canonical_json,
    digest_tree,
    load_manifest,
    validate_manifest,
    verify_envelope,
)
from bananaflix_sdk.registry import RegistryEntry, sign_envelope  # noqa: E402


def valid_manifest(**overrides):
    data = {
        "name": "Test Source",
        "version": "1.2.3",
        "description": "A test source",
        "author": "Tester",
        "allow_unsafe": False,
        "bananaflix": {
            "schemaVersion": 1,
            "id": "app.bananaflix.test",
            "license": "GPL-3.0-or-later",
            "categories": ["movies"],
            "capabilities": ["search", "resolve"],
            "requires": ["network"],
        },
    }
    data.update(overrides)
    return data


class ManifestTests(unittest.TestCase):
    def test_example_plugin_is_valid(self):
        manifest = load_manifest(ROOT / "examples" / "plugins" / "bananaflix-hello")
        self.assertEqual(manifest.id, "app.bananaflix.example.hello")
        self.assertIn("search", manifest.capabilities)

    def test_missing_name_is_invalid(self):
        data = valid_manifest()
        del data["name"]
        self.assertTrue(validate_manifest(data))

    def test_bad_semver_is_invalid(self):
        self.assertTrue(validate_manifest(valid_manifest(version="1.0")))

    def test_unknown_category_is_invalid(self):
        data = valid_manifest()
        data["bananaflix"]["categories"] = ["not-a-category"]
        self.assertTrue(validate_manifest(data))

    def test_declared_capability_needs_executable(self):
        self.assertTrue(
            validate_manifest(valid_manifest(), files=["manifest.json", "search"])
        )

    def test_core_subset_has_no_bananaflix_block(self):
        manifest = Manifest("N", "1.0.0", "D", "A", id="app.x")
        self.assertNotIn("bananaflix", manifest.core_object())
        self.assertEqual(manifest.to_object()["bananaflix"]["id"], "app.x")


class DigestTests(unittest.TestCase):
    def test_digest_is_stable_and_content_sensitive(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "manifest.json").write_text("{}")
            (root / "search").write_text("print(1)")
            first = digest_tree(root)
            self.assertEqual(first, digest_tree(root))
            (root / "search").write_text("print(2)")
            self.assertNotEqual(first, digest_tree(root))

    def test_canonical_json_sorts_keys(self):
        self.assertEqual(canonical_json({"b": 1, "a": 2}), '{"a":2,"b":1}')


class RegistryTests(unittest.TestCase):
    def test_index_roundtrip_and_duplicate_rejection(self):
        entry = RegistryEntry(
            id="app.example.repo",
            name="Example",
            url="https://example.invalid/repo.json",
            public_key="00" * 32,
        )
        text = build_index([entry])
        self.assertIn("app.example.repo", text)
        with self.assertRaises(Exception):
            build_index([entry, entry])

    def test_signed_envelope_uses_exact_bytes(self):
        try:
            from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
        except ImportError:
            self.skipTest("cryptography is not installed")
        key = Ed25519PrivateKey.generate()
        private_hex = key.private_bytes_raw().hex()
        public_hex = key.public_key().public_bytes_raw().hex()
        manifest = canonical_json({"version": 1, "repositories": []})
        envelope = sign_envelope(manifest, private_hex)
        self.assertEqual(verify_envelope(envelope, public_hex), manifest)
        with self.assertRaises(Exception):
            verify_envelope(envelope, "11" * 32)


class CliTests(unittest.TestCase):
    def test_cli_init_validate_digest(self):
        with tempfile.TemporaryDirectory() as tmp:
            target = Path(tmp) / "plugin"
            env = {**os.environ, "PYTHONPATH": str(ROOT / "sdk" / "python")}
            commands = [
                [sys.executable, "-m", "bananaflix_sdk.cli", "init", str(target), "--id", "app.test.cli", "--name", "CLI test", "--category", "movies"],
                [sys.executable, "-m", "bananaflix_sdk.cli", "validate", str(target)],
                [sys.executable, "-m", "bananaflix_sdk.cli", "digest", str(target)],
            ]
            for command in commands:
                proc = subprocess.run(command, capture_output=True, text=True, env=env)
                self.assertEqual(proc.returncode, 0, proc.stderr)
            self.assertTrue((target / "manifest.json").exists())
            self.assertTrue(os.access(target / "search", os.X_OK))


class SchemaTests(unittest.TestCase):
    def test_schemas_are_valid_json(self):
        for schema in (ROOT / "registry" / "schemas").glob("*.json"):
            with self.subTest(schema=schema.name):
                data = json.loads(schema.read_text())
                self.assertEqual(data["$schema"], "https://json-schema.org/draft/2020-12/schema")
                self.assertIn("title", data)

    def test_empty_registry_index_is_valid(self):
        index = json.loads((ROOT / "registry" / "index.json").read_text())
        self.assertEqual(index, {"version": 1, "repositories": []})


if __name__ == "__main__":
    unittest.main(verbosity=2)
