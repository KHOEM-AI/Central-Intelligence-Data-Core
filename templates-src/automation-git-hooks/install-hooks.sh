#!/usr/bin/env bash
# usage: bash install-hooks.sh [REPO_DIR]
set -euo pipefail
repo="${1:-.}"
here="$(cd "$(dirname "$0")" && pwd)"
cp "$here/hooks/pre-commit" "$repo/.git/hooks/pre-commit"
chmod +x "$repo/.git/hooks/pre-commit"
echo "installed pre-commit hook in $repo"
