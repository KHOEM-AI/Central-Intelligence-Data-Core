#!/usr/bin/env bash
# __TITLE__ - main script for Termux.
set -euo pipefail

echo "Hello from __NAME__ on $(uname -m)"
if command -v termux-battery-status >/dev/null 2>&1; then
  termux-battery-status
fi
