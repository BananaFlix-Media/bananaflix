"""Executable source runtime for BananaFlix plugins.

A plugin ships small executables named ``search``, ``resolve`` and optionally
``trending``. The host runs one of them and reads a single JSON value from
stdout:

    search <query>          -> JSON array of result objects
    resolve <id> <episode>  -> JSON object with a URL (or infoHash)
    trending                -> JSON array of result objects

This module provides the dispatch plumbing so authors do not reimplement the
protocol. It deliberately does not read stdin, touch the network, or print
anything except the final JSON value.
"""

from __future__ import annotations

import json
import sys
from dataclasses import dataclass, field
from typing import Any, Iterable


@dataclass
class Source:
    """Base class for a BananaFlix source.

    Subclasses override :meth:`search` and :meth:`resolve`. Raise an exception
    or return ``None`` to signal failure; diagnostics belong on stderr, never
    on stdout.
    """

    id: str = ""
    name: str = ""

    def search(self, query: str) -> Iterable[dict[str, Any]]:
        raise NotImplementedError

    def resolve(self, item_id: str, episode: int = 1) -> dict[str, Any] | None:
        raise NotImplementedError

    def trending(self) -> Iterable[dict[str, Any]]:
        return []

    # -- protocol shaping -------------------------------------------------
    def dispatch(self, argv: list[str]) -> Any:
        if not argv:
            raise SystemExit("usage: <search|resolve|trending> [args...]")
        command, args = argv[0], argv[1:]
        if command == "search":
            if len(args) != 1:
                raise SystemExit("usage: search <query>")
            return list(self.search(args[0]))
        if command == "resolve":
            if len(args) not in (1, 2):
                raise SystemExit("usage: resolve <id> [episode]")
            episode = int(args[1]) if len(args) == 2 else 1
            return self.resolve(args[0], episode)
        if command == "trending":
            if args:
                raise SystemExit("usage: trending")
            return list(self.trending())
        raise SystemExit(f"unknown command: {command}")


def emit_json(value: Any) -> None:
    """Write exactly one JSON value to stdout, then exit cleanly."""
    json.dump(value, sys.stdout, ensure_ascii=False, separators=(",", ":"))
    sys.stdout.write("\n")
    sys.stdout.flush()


def dispatch(source: Source, argv: list[str] | None = None) -> None:
    args = list(sys.argv[1:] if argv is None else argv)
    if not args:
        raise SystemExit("usage: <search|resolve|trending> [args...]")
    if args[0] == "search":
        emit_json(list(source.search(args[1]) if len(args) > 1 else []))
    elif args[0] == "resolve":
        if len(args) < 2:
            raise SystemExit("usage: resolve <id> [episode]")
        episode = int(args[2]) if len(args) > 2 else 1
        emit_json(source.resolve(args[1], episode))
    elif args[0] == "trending":
        emit_json(list(source.trending()))
    else:
        raise SystemExit(f"unknown command: {args[0]}")
