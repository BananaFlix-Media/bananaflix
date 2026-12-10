"""Deterministic content digests for plugin directories and registry entries.

The digest is what a future signature covers. It is intentionally independent
of git, file timestamps and locale: only relative paths and bytes participate.
"""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
from typing import Any, Iterable

IGNORED_PARTS = frozenset({".git", "__pycache__", ".mypy_cache", ".pytest_cache"})
IGNORED_NAMES = frozenset({".DS_Store"})


def canonical_json(value: Any) -> str:
    """Canonical JSON used for signing: sorted keys, ASCII, no whitespace."""
    return json.dumps(value, ensure_ascii=True, sort_keys=True, separators=(",", ":"))


def iter_plugin_files(directory: str | Path) -> Iterable[tuple[str, Path]]:
    root = Path(directory).resolve()
    for path in sorted(root.rglob("*")):
        if not path.is_file():
            continue
        rel = path.relative_to(root)
        if any(part in IGNORED_PARTS for part in rel.parts):
            continue
        if rel.name in IGNORED_NAMES:
            continue
        yield rel.as_posix(), path


def digest_tree(directory: str | Path) -> str:
    """Return ``sha256:<hex>`` for a plugin directory.

    Each entry contributes ``path\\0<length>\\0<bytes>``. Paths are POSIX-style
    and sorted, so the result is stable across filesystems.
    """
    root = Path(directory)
    if not root.is_dir():
        raise FileNotFoundError(f"not a plugin directory: {root}")
    digest = hashlib.sha256()
    digest.update(b"bananaflix-tree-v1\0")
    for rel, path in iter_plugin_files(root):
        data = path.read_bytes()
        digest.update(rel.encode("utf-8"))
        digest.update(b"\0")
        digest.update(str(len(data)).encode("ascii"))
        digest.update(b"\0")
        digest.update(data)
    return "sha256:" + digest.hexdigest()
