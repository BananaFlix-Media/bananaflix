"""``bfx`` — BananaFlix source/plugin developer CLI."""

from __future__ import annotations

import argparse
import json
import os
import stat
import subprocess
import sys
from pathlib import Path

from .digest import canonical_json, digest_tree
from .manifest import load_manifest, validate_manifest
from .registry import RegistryEntry, build_index, sign_envelope, verify_envelope

SEARCH_STUB = '''#!/usr/bin/env python3
"""Search entrypoint for {name}. Contract: search <query> -> JSON array."""
import json, sys

def main():
    query = sys.argv[1] if len(sys.argv) > 1 else ""
    results = []  # replace with real results
    json.dump(results, sys.stdout, ensure_ascii=False, separators=(",", ":"))
    sys.stdout.write("\\n")

if __name__ == "__main__":
    main()
'''

RESOLVE_STUB = '''#!/usr/bin/env python3
"""Resolve entrypoint for {name}. Contract: resolve <id> [episode] -> JSON object."""
import json, sys

def main():
    item = sys.argv[1] if len(sys.argv) > 1 else ""
    episode = int(sys.argv[2]) if len(sys.argv) > 2 else 1
    payload = {{"url": "", "quality": "", "language": "", "headers": {{}}}}
    json.dump(payload, sys.stdout, ensure_ascii=False, separators=(",", ":"))
    sys.stdout.write("\\n")

if __name__ == "__main__":
    main()
'''


def _write_executable(path: Path, text: str) -> None:
    path.write_text(text, encoding="utf-8")
    path.chmod(path.stat().st_mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)


def command_init(args: argparse.Namespace) -> int:
    directory = Path(args.directory)
    directory.mkdir(parents=True, exist_ok=True)
    manifest = {
        "name": args.name,
        "version": "0.1.0",
        "description": args.description,
        "author": args.author,
        "allow_unsafe": False,
        "bananaflix": {
            "schemaVersion": 1,
            "id": args.id,
            "license": args.license,
            "repository": "",
            "categories": args.category,
            "capabilities": ["search", "resolve"],
            "requires": [],
        },
    }
    (directory / "manifest.json").write_text(
        json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
    )
    _write_executable(directory / "search", SEARCH_STUB.format(name=args.name))
    _write_executable(directory / "resolve", RESOLVE_STUB.format(name=args.name))
    print(f"created {directory}")
    return 0


def command_validate(args: argparse.Namespace) -> int:
    try:
        manifest = load_manifest(args.directory)
    except Exception as exc:
        print(f"invalid: {exc}", file=sys.stderr)
        return 1
    print(f"valid: {manifest.id or manifest.name} {manifest.version}")
    return 0


def command_digest(args: argparse.Namespace) -> int:
    try:
        print(digest_tree(args.directory))
    except FileNotFoundError as exc:
        print(str(exc), file=sys.stderr)
        return 1
    return 0


def command_test(args: argparse.Namespace) -> int:
    try:
        manifest = load_manifest(args.directory)
    except Exception as exc:
        print(f"invalid: {exc}", file=sys.stderr)
        return 1
    search = Path(args.directory) / "search"
    if not search.exists():
        print("no search executable", file=sys.stderr)
        return 1
    try:
        proc = subprocess.run(
            [sys.executable, str(search), args.query],
            capture_output=True,
            text=True,
            timeout=15,
            cwd=args.directory,
        )
    except subprocess.TimeoutExpired:
        print("search timed out", file=sys.stderr)
        return 1
    if proc.returncode != 0:
        print(f"search exited {proc.returncode}: {proc.stderr.strip()}", file=sys.stderr)
        return 1
    try:
        results = json.loads(proc.stdout)
    except json.JSONDecodeError as exc:
        print(f"search stdout is not JSON: {exc}", file=sys.stderr)
        return 1
    if not isinstance(results, list):
        print("search must return a JSON array", file=sys.stderr)
        return 1
    print(f"ok: {manifest.name} returned {len(results)} result(s)")
    return 0


def command_index(args: argparse.Namespace) -> int:
    entries = []
    for item in args.directory:
        manifest = load_manifest(item)
        if not manifest.id:
            print(f"{item}: missing bananaflix.id", file=sys.stderr)
            return 1
        entries.append(
            RegistryEntry(
                id=manifest.id,
                name=manifest.name,
                url=manifest.repository or args.base_url.rstrip("/") + "/" + manifest.id,
                public_key=args.public_key,
                version=manifest.version,
                description=manifest.description,
                digest=digest_tree(item),
                categories=manifest.categories,
                license=manifest.license,
                repository=manifest.repository,
            )
        )
    manifest_json = build_index(entries)
    if args.private_key:
        text = sign_envelope(manifest_json, args.private_key)
    else:
        text = manifest_json
    Path(args.output).parent.mkdir(parents=True, exist_ok=True)
    Path(args.output).write_text(text + "\n", encoding="utf-8")
    print(f"wrote {args.output} ({len(entries)} entries, {'signed' if args.private_key else 'unsigned'})")
    return 0


def command_verify(args: argparse.Namespace) -> int:
    try:
        manifest = verify_envelope(Path(args.envelope).read_text(encoding="utf-8"), args.public_key)
    except Exception as exc:
        print(f"invalid: {exc}", file=sys.stderr)
        return 1
    print("verified")
    print(manifest)
    return 0


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(prog="bfx", description="BananaFlix source SDK")
    sub = parser.add_subparsers(dest="command", required=True)

    init = sub.add_parser("init", help="create a plugin skeleton")
    init.add_argument("directory")
    init.add_argument("--id", required=True)
    init.add_argument("--name", required=True)
    init.add_argument("--description", default="A BananaFlix source")
    init.add_argument("--author", default="BananaFlix contributor")
    init.add_argument("--license", default="GPL-3.0-or-later")
    init.add_argument("--category", action="append", default=["other"])
    init.set_defaults(func=command_init)

    validate = sub.add_parser("validate", help="validate a plugin directory")
    validate.add_argument("directory")
    validate.set_defaults(func=command_validate)

    digest = sub.add_parser("digest", help="print the deterministic tree digest")
    digest.add_argument("directory")
    digest.set_defaults(func=command_digest)

    test = sub.add_parser("test", help="run search and validate its JSON")
    test.add_argument("directory")
    test.add_argument("--query", default="test")
    test.set_defaults(func=command_test)

    index = sub.add_parser("index", help="build a registry index from plugin directories")
    index.add_argument("directory", nargs="+")
    index.add_argument("--output", required=True)
    index.add_argument("--base-url", default="https://example.invalid/plugins")
    index.add_argument("--public-key", required=True)
    index.add_argument("--private-key", default="")
    index.set_defaults(func=command_index)

    verify = sub.add_parser("verify", help="verify a signed index/repository envelope")
    verify.add_argument("envelope")
    verify.add_argument("--public-key", required=True)
    verify.set_defaults(func=command_verify)
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())
