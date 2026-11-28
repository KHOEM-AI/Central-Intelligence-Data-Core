#!/usr/bin/env bash
# __TITLE__ - install dependencies in Termux.
set -euo pipefail

if [ -z "${PREFIX:-}" ] || ! command -v pkg >/dev/null 2>&1; then
  echo "This installer is meant for Termux (pkg not found)." >&2
  exit 1
fi

pkg update -y
pkg install -y git curl jq

chmod +x "$(dirname "$0")/main.sh"
echo "Installed. Run: ./main.sh"
