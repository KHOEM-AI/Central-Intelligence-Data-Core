#!/usr/bin/env bash
# Install (or remove) the secret-guard pre-commit hook.
#
#   install-hooks.sh [--force | --uninstall] [REPO_DIR]
#
# An existing pre-commit hook that is not ours is never overwritten unless
# --force is given. --uninstall only removes a hook that carries our marker.
# Exit codes: 0 ok, 1 refused or not a git repository.
set -euo pipefail

mode=install
case "${1:-}" in
  --force) mode=force; shift ;;
  --uninstall) mode=uninstall; shift ;;
esac
repo="${1:-.}"
here="$(cd "$(dirname "$0")" && pwd)"
marker="managed-by: khoem-secret-guard"

hooks="$(git -C "$repo" rev-parse --git-path hooks 2> /dev/null)" || {
  echo "error: not a git repository: $repo" >&2
  exit 1
}
case "$hooks" in
  /*) ;;
  *) hooks="$repo/$hooks" ;;
esac
target="$hooks/pre-commit"

if [ "$mode" = uninstall ]; then
  if [ -f "$target" ] && grep -q "$marker" "$target"; then
    rm -f "$target"
    echo "removed pre-commit hook from $repo"
  else
    echo "no secret-guard hook to remove in $repo"
  fi
  exit 0
fi

if [ -e "$target" ] && ! grep -q "$marker" "$target" && [ "$mode" != force ]; then
  echo "error: a different pre-commit hook already exists; use --force to replace it" >&2
  exit 1
fi

mkdir -p "$hooks"
cp "$here/hooks/pre-commit" "$target"
chmod +x "$target"
echo "installed pre-commit hook in $repo"
