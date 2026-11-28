"""Command-line interface for __NAME__."""
from __future__ import annotations

import argparse
from typing import Sequence

from . import __version__


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(prog="__NAME__", description="__TITLE__")
    parser.add_argument("--version", action="version", version=__version__)
    parser.add_argument("name", nargs="?", default="world", help="who to greet")
    parser.add_argument("-u", "--upper", action="store_true", help="uppercase output")
    return parser


def greet(name: str, upper: bool = False) -> str:
    message = f"Hello, {name}!"
    return message.upper() if upper else message


def main(argv: Sequence[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    print(greet(args.name, args.upper))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
