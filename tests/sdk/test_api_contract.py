#!/usr/bin/env python3
"""Contract checks between the Zig v1 router, OpenAPI and the docs."""

from __future__ import annotations

import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ZIG = (ROOT / "src" / "services" / "api_v1_pure.zig").read_text()
OPENAPI = json.loads((ROOT / "api" / "openapi" / "v1.json").read_text())


def mappings(block: str) -> list[tuple[str, str]]:
    section = ZIG.split(block, 1)[1].split("};", 1)[0]
    return re.findall(r'\.v1 = "([^"]+)",\s*\.core = "([^"]+)"', section)


class ApiContractTests(unittest.TestCase):
    def test_openapi_is_valid_json_and_versioned(self):
        self.assertEqual(OPENAPI["openapi"], "3.1.0")
        self.assertTrue(OPENAPI["info"]["version"].startswith("1."))
        self.assertIn("/meta", OPENAPI["paths"])

    def test_every_openapi_path_has_a_router_entry(self):
        exact = dict(mappings("pub const exact = [_]Mapping{"))
        prefixes = [p for p, _ in mappings("pub const prefixes = [_]Mapping{")]
        missing = []
        for path in OPENAPI["paths"]:
            if path == "/meta":
                continue
            if path in exact:
                continue
            if any(path.startswith(p) for p in prefixes):
                continue
            missing.append(path)
        self.assertEqual(missing, [], f"OpenAPI paths without a v1 router entry: {missing}")

    def test_router_does_not_expose_meta_twice(self):
        self.assertNotIn("/meta", dict(mappings("pub const exact = [_]Mapping{")))
        self.assertIn("isMeta", ZIG)

    def test_api_version_is_one(self):
        self.assertIn('pub const version = "1";', ZIG)
        meta = OPENAPI["components"]["schemas"]["Meta"]["properties"]["apiVersion"]
        self.assertEqual(meta["type"], "string")

    def test_remote_mounts_the_facade_before_permission_check(self):
        remote = (ROOT / "src" / "services" / "remote.zig").read_text()
        rewrite_at = remote.index("v1.rewrite(")
        allow_at = remote.index("allowsRoute(principal, api_path", rewrite_at)
        self.assertLess(rewrite_at, allow_at, "v1 rewrite must run before the permission check")


if __name__ == "__main__":
    unittest.main(verbosity=2)
