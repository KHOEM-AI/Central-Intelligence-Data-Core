#!/usr/bin/env bash
# usage: KEEP=5 bash backup.sh SRC_DIR DEST_DIR
set -euo pipefail
src="${1:?usage: backup.sh SRC DEST}"
dest="${2:?usage: backup.sh SRC DEST}"
keep="${KEEP:-5}"
mkdir -p "$dest"
out="$dest/backup-$(date +%Y%m%d-%H%M%S-%N).tar.gz"
tar -czf "$out" -C "$(dirname "$src")" "$(basename "$src")"
echo "created $out"
ls -1 "$dest"/backup-*.tar.gz | sort | head -n "-$keep" | xargs -r rm -f
