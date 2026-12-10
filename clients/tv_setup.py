#!/usr/bin/env python3
"""Render the shared TV setup shell into a platform client directory."""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
TEMPLATE = (HERE / "tv.html").read_text(encoding="utf-8")


def main() -> int:
    if len(sys.argv) != 3:
        raise SystemExit("usage: tv_setup.py TARGET_DIR PLATFORM")
    target = Path(sys.argv[1])
    platform = sys.argv[2]
    target.mkdir(parents=True, exist_ok=True)
    (target / "index.html").write_text(TEMPLATE.replace("__PLATFORM__", platform), encoding="utf-8")
    print(f"wrote {target / 'index.html'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
