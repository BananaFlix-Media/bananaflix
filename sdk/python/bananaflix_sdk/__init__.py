"""BananaFlix source/plugin SDK.

Public surface:
    Manifest, load_manifest, validate_manifest
    Source
    digest_tree, canonical_json
    RegistryEntry, build_index, verify_envelope
"""

from .manifest import Manifest, ManifestError, load_manifest, validate_manifest
from .digest import canonical_json, digest_tree
from .runtime import Source, dispatch, emit_json
from .registry import RegistryEntry, build_index, sign_envelope, verify_envelope

__all__ = [
    "Manifest",
    "ManifestError",
    "load_manifest",
    "validate_manifest",
    "Source",
    "dispatch",
    "emit_json",
    "canonical_json",
    "digest_tree",
    "RegistryEntry",
    "build_index",
    "sign_envelope",
    "verify_envelope",
]
__version__ = "0.1.0"
