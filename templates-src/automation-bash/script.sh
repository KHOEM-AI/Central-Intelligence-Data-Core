#!/usr/bin/env bash
# __TITLE__ - bash script template.
set -euo pipefail

usage() {
  echo "Usage: $(basename "$0") [-h] [-n NAME]"
}

name="world"
while getopts ":hn:" opt; do
  case "$opt" in
    h) usage; exit 0 ;;
    n) name="$OPTARG" ;;
    *) usage >&2; exit 2 ;;
  esac
done

echo "Hello, ${name}!"
