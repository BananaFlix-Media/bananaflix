"""Manifest contract shared by the core plugin loader and the registry.

The core (``src/services/plugins.zig``) understands the original top-level
fields: ``name``, ``version``, ``description``, ``author``, ``require`` and
``allow_unsafe``. BananaFlix adds a namespaced ``bananaflix`` object so the
registry can describe categories, licensing and provenance without teaching the
core loader new fields or changing its buffers.

A manifest is *not* a permission grant. Installing or approving a plugin is a
separate, explicit user action in the host application.
"""

from __future__ import annotations

from dataclasses import dataclass, field
import json
import re
from pathlib import Path
from typing import Any, Iterable

IDENTIFIER = re.compile(r"^[a-z0-9][a-z0-9]*(?:[._-][a-z0-9]+)*$")
SEMVER = re.compile(r"^\d+\.\d+\.\d+(?:[-+][0-9A-Za-z.-]+)?$")
HEX64 = re.compile(r"^[0-9a-f]{64}$")

CATEGORIES = frozenset(
    {
        "movies",
        "series",
        "anime",
        "live-tv",
        "youtube",
        "music",
        "radio",
        "podcasts",
        "audiobooks",
        "books",
        "manga",
        "comics",
        "novels",
        "subtitles",
        "metadata",
        "libraries",
        "other",
    }
)
CAPABILITIES = frozenset({"search", "resolve", "trending", "catalog"})
REQUIREMENTS = frozenset(
    {"network", "filesystem", "subprocess", "credentials", "device"}
)

# Core-side storage limits (see Plugin struct in src/services/plugins.zig).
MAX_ID = 64
MAX_NAME = 64
MAX_VERSION = 16
MAX_DESCRIPTION = 256
MAX_AUTHOR = 64
MAX_REQUIREMENTS = 16

CORE_MANIFEST_KEYS = frozenset(
    {"name", "version", "description", "author", "require", "allow_unsafe"}
)


class ManifestError(ValueError):
    """Raised when a manifest cannot be parsed or fails validation."""


@dataclass(frozen=True)
class Manifest:
    name: str
    version: str
    description: str
    author: str
    id: str = ""
    license: str = ""
    repository: str = ""
    homepage: str = ""
    categories: tuple[str, ...] = ()
    capabilities: tuple[str, ...] = ("search",)
    requires: tuple[str, ...] = ()
    allow_unsafe: bool = False
    schema_version: int = 1
    raw: dict[str, Any] = field(default_factory=dict, repr=False, compare=False)

    def core_object(self) -> dict[str, Any]:
        """The subset the BananaFlix core reads, with no extra keys required."""
        return {
            "name": self.name,
            "version": self.version,
            "description": self.description,
            "author": self.author,
            "allow_unsafe": self.allow_unsafe,
        }

    def to_object(self) -> dict[str, Any]:
        return {
            **self.core_object(),
            "bananaflix": {
                "schemaVersion": self.schema_version,
                "id": self.id,
                "license": self.license,
                "repository": self.repository,
                "homepage": self.homepage,
                "categories": list(self.categories),
                "capabilities": list(self.capabilities),
                "requires": list(self.requires),
            },
        }


def _as_str(data: dict[str, Any], key: str, *, required: bool = True) -> str:
    value = data.get(key, "")
    if value is None and not required:
        return ""
    if not isinstance(value, str):
        raise ManifestError(f"{key!r} must be a string")
    return value


def _as_list(data: dict[str, Any], key: str) -> list[str]:
    value = data.get(key, [])
    if value is None:
        return []
    if not isinstance(value, list) or not all(isinstance(v, str) for v in value):
        raise ManifestError(f"{key!r} must be an array of strings")
    return value


def validate_manifest(
    data: dict[str, Any], *, files: Iterable[str] | None = None
) -> list[str]:
    """Return a list of human-readable validation errors (empty means valid).

    ``files`` is the set of relative file names present in the plugin directory.
    When provided, declared capabilities must have their executable entrypoint.
    """
    errors: list[str] = []
    if not isinstance(data, dict):
        return ["manifest root must be a JSON object"]

    for key in ("name", "version", "description", "author"):
        try:
            value = _as_str(data, key)
        except ManifestError as exc:
            errors.append(str(exc))
            continue
        if not value.strip():
            errors.append(f"{key!r} must not be empty")
    for key, limit in (
        ("name", MAX_NAME),
        ("version", MAX_VERSION),
        ("description", MAX_DESCRIPTION),
        ("author", MAX_AUTHOR),
    ):
        value = data.get(key)
        if isinstance(value, str) and len(value) > limit:
            errors.append(f"{key!r} exceeds the core limit of {limit} bytes")

    version = data.get("version")
    if isinstance(version, str) and version and not SEMVER.match(version):
        errors.append("'version' must be semantic versioning (MAJOR.MINOR.PATCH)")
    allow_unsafe = data.get("allow_unsafe", False)
    if not isinstance(allow_unsafe, bool):
        errors.append("'allow_unsafe' must be a boolean")

    # Core Lua allow-list. Present for compatibility; harmless for executable
    # plugins, which the host does not run inside the Lua sandbox.
    core_requires = _as_list(data, "require")
    if len(core_requires) > MAX_REQUIREMENTS:
        errors.append(f"'require' exceeds {MAX_REQUIREMENTS} entries")
    for module in core_requires:
        if not module or module.split(".")[0] in {"debug", "package", "ffi", "jit", "io", "os", "_G"}:
            errors.append(f"'require' entry {module!r} is reserved or empty")

    block = data.get("bananaflix", {})
    if block is None:
        block = {}
    if not isinstance(block, dict):
        return errors + ["'bananaflix' must be an object"]
    plugin_id = _as_str(block, "id", required=False)
    if plugin_id:
        if len(plugin_id) > MAX_ID or not IDENTIFIER.match(plugin_id):
            errors.append("'bananaflix.id' must be a lowercase identifier (dot/dash/underscore allowed)")
    elif files is not None:
        errors.append("'bananaflix.id' is required for registry publication")

    schema_version = block.get("schemaVersion", 1)
    if schema_version != 1:
        errors.append("unsupported 'bananaflix.schemaVersion' (expected 1)")

    for key in ("license", "repository", "homepage"):
        try:
            _as_str(block, key, required=False)
        except ManifestError as exc:
            errors.append(str(exc))
    for key in ("repository", "homepage"):
        url = block.get(key, "")
        if url and not (isinstance(url, str) and url.startswith(("https://", "http://"))):
            errors.append(f"'bananaflix.{key}' must be an http(s) URL")

    categories = _as_list(block, "categories")
    unknown_categories = [c for c in categories if c not in CATEGORIES]
    if unknown_categories:
        errors.append("unknown categories: " + ", ".join(sorted(unknown_categories)))
    capabilities = _as_list(block, "capabilities") or ["search"]
    unknown_capabilities = [c for c in capabilities if c not in CAPABILITIES]
    if unknown_capabilities:
        errors.append("unknown capabilities: " + ", ".join(sorted(unknown_capabilities)))
    requires = _as_list(block, "requires")
    unknown_requires = [r for r in requires if r not in REQUIREMENTS]
    if unknown_requires:
        errors.append("unknown requirements: " + ", ".join(sorted(unknown_requires)))
    if len(requires) > MAX_REQUIREMENTS:
        errors.append(f"'bananaflix.requires' exceeds {MAX_REQUIREMENTS} entries")

    if files is not None:
        present = set(files)
        for capability in capabilities:
            if capability == "catalog":
                continue
            if capability not in present:
                errors.append(f"capability {capability!r} requires an executable named {capability!r}")
        if not ({"manifest.json"} <= present):
            errors.append("manifest.json is missing from the plugin directory")
        if not capabilities:
            errors.append("at least one capability is required")
    return errors


def load_manifest(path: str | Path) -> Manifest:
    directory = Path(path)
    if directory.is_file():
        directory = directory.parent
    manifest_path = directory / "manifest.json"
    try:
        data = json.loads(manifest_path.read_text(encoding="utf-8"))
    except FileNotFoundError as exc:
        raise ManifestError(f"{manifest_path} does not exist") from exc
    except json.JSONDecodeError as exc:
        raise ManifestError(f"{manifest_path} is not valid JSON: {exc}") from exc
    files = [
        str(p.relative_to(directory))
        for p in directory.rglob("*")
        if p.is_file() and ".git" not in p.parts and "__pycache__" not in p.parts
    ]
    errors = validate_manifest(data, files=files)
    if errors:
        raise ManifestError("; ".join(errors))
    block = data.get("bananaflix") or {}
    return Manifest(
        name=data["name"],
        version=data["version"],
        description=data["description"],
        author=data["author"],
        id=block.get("id", ""),
        license=block.get("license", ""),
        repository=block.get("repository", ""),
        homepage=block.get("homepage", ""),
        categories=tuple(block.get("categories", [])),
        capabilities=tuple(block.get("capabilities", ["search"])),
        requires=tuple(block.get("requires", [])),
        allow_unsafe=bool(data.get("allow_unsafe", False)),
        schema_version=int(block.get("schemaVersion", 1)),
        raw=data,
    )
