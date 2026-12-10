"""Registry primitives: canonical entries, indexes and signed envelopes.

The core's add-on repository format is an Ed25519-signed envelope whose
``manifest`` field is the exact UTF-8 JSON bytes that were signed:

    {"manifest": "<canonical json string>", "signature": "<hex>"}

BananaFlix reuses that wire format for its source registry, so the same
verification rules apply: pin a public key, verify the exact bytes, then parse.
An entry in an index is a *suggestion*; installing it remains a user decision.
"""

from __future__ import annotations

import json
import re
from dataclasses import dataclass, field
from typing import Any, Iterable

from .digest import canonical_json

HEX64 = re.compile(r"^[0-9a-f]{64}$")
MAX_INDEX_ENTRIES = 512


class RegistryError(ValueError):
    pass


@dataclass(frozen=True)
class RegistryEntry:
    id: str
    name: str
    url: str
    public_key: str
    version: str = ""
    description: str = ""
    digest: str = ""
    categories: tuple[str, ...] = ()
    tags: tuple[str, ...] = ()
    license: str = ""
    repository: str = ""

    def validate(self) -> list[str]:
        errors: list[str] = []
        if not self.id or not re.match(r"^[a-z0-9][a-z0-9._-]{1,63}$", self.id):
            errors.append(f"{self.id!r}: invalid entry id")
        if not self.name.strip():
            errors.append(f"{self.id!r}: name is required")
        if not self.url.startswith(("https://", "http://")):
            errors.append(f"{self.id!r}: url must be http(s)")
        if not HEX64.match(self.public_key):
            errors.append(f"{self.id!r}: public key must be 64 lowercase hex characters")
        if self.digest and not re.match(r"^sha256:[0-9a-f]{64}$", self.digest):
            errors.append(f"{self.id!r}: digest must be sha256:<hex>")
        return errors

    def to_object(self) -> dict[str, Any]:
        return {
            "id": self.id,
            "name": self.name,
            "url": self.url,
            "publicKey": self.public_key,
            "version": self.version,
            "description": self.description,
            "digest": self.digest,
            "categories": list(self.categories),
            "tags": list(self.tags),
            "license": self.license,
            "repository": self.repository,
        }


def build_index(entries: Iterable[RegistryEntry], *, index_version: int = 1) -> str:
    entries = list(entries)
    if len(entries) > MAX_INDEX_ENTRIES:
        raise RegistryError(f"index exceeds {MAX_INDEX_ENTRIES} entries")
    errors: list[str] = []
    seen: set[str] = set()
    for entry in entries:
        errors.extend(entry.validate())
        if entry.id in seen:
            errors.append(f"{entry.id!r}: duplicate entry id")
        seen.add(entry.id)
    if errors:
        raise RegistryError("; ".join(errors))
    return canonical_json(
        {"version": index_version, "repositories": [e.to_object() for e in entries]}
    )


def _require_cryptography():
    try:
        from cryptography.hazmat.primitives.asymmetric.ed25519 import (
            Ed25519PrivateKey,
            Ed25519PublicKey,
        )
    except ImportError as exc:  # pragma: no cover - exercised on minimal installs
        raise RegistryError(
            "signing requires the 'cryptography' package (pip install bananaflix-sdk[signing])"
        ) from exc
    return Ed25519PrivateKey, Ed25519PublicKey


def sign_envelope(manifest: str, private_key_hex: str) -> str:
    """Sign the exact manifest bytes and return the JSON envelope string."""
    if not HEX64.match(private_key_hex) and not re.match(r"^[0-9a-f]{64}$", private_key_hex):
        raise RegistryError("private key must be 32 raw bytes encoded as 64 hex characters")
    Ed25519PrivateKey, _ = _require_cryptography()
    key = Ed25519PrivateKey.from_private_bytes(bytes.fromhex(private_key_hex))
    signature = key.sign(manifest.encode("utf-8")).hex()
    return canonical_json({"manifest": manifest, "signature": signature})


def verify_envelope(envelope: str, public_key_hex: str) -> str:
    """Verify an envelope against a pinned key and return the manifest bytes."""
    if not HEX64.match(public_key_hex):
        raise RegistryError("public key must be 64 lowercase hex characters")
    _, Ed25519PublicKey = _require_cryptography()
    try:
        data = json.loads(envelope)
    except json.JSONDecodeError as exc:
        raise RegistryError(f"envelope is not valid JSON: {exc}") from exc
    if not isinstance(data, dict) or not isinstance(data.get("manifest"), str):
        raise RegistryError("envelope must contain a string 'manifest'")
    if not isinstance(data.get("signature"), str):
        raise RegistryError("envelope must contain a hex 'signature'")
    try:
        signature = bytes.fromhex(data["signature"])
        key = Ed25519PublicKey.from_public_bytes(bytes.fromhex(public_key_hex))
        key.verify(signature, data["manifest"].encode("utf-8"))
    except Exception as exc:  # cryptography raises InvalidSignature
        raise RegistryError("signature verification failed") from exc
    return data["manifest"]


def parse_index(manifest: str) -> dict[str, Any]:
    try:
        index = json.loads(manifest)
    except json.JSONDecodeError as exc:
        raise RegistryError(f"index is not valid JSON: {exc}") from exc
    if not isinstance(index, dict) or index.get("version") != 1:
        raise RegistryError("unsupported index version")
    repositories = index.get("repositories")
    if not isinstance(repositories, list):
        raise RegistryError("index.repositories must be an array")
    if len(repositories) > MAX_INDEX_ENTRIES:
        raise RegistryError("index is too large")
    for entry in repositories:
        if not isinstance(entry, dict):
            raise RegistryError("index entries must be objects")
        for key in ("id", "name", "url", "publicKey"):
            if not isinstance(entry.get(key), str):
                raise RegistryError(f"index entry is missing {key!r}")
    return index
