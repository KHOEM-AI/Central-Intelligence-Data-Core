#!/usr/bin/env bash
# Restore a backup made by backup.sh.
#
#   restore.sh ARCHIVE DEST_DIR
#
# The SHA-256 file next to the archive is checked first; a mismatch aborts the
# restore. GNU tar strips leading "/" and refuses ".." members, but only restore
# archives you made yourself.
#
# Exit codes: 0 ok, 1 restore failed, 2 bad usage.
set -euo pipefail

[ $# -eq 2 ] || { echo "usage: restore.sh ARCHIVE DEST_DIR" >&2; exit 2; }
archive="$1"
dest="$2"
[ -f "$archive" ] || { echo "error: archive not found: $archive" >&2; exit 1; }

if [ -f "$archive.sha256" ]; then
  if ! (cd "$(dirname "$archive")" && sha256sum -c --status "$(basename "$archive").sha256"); then
    echo "error: checksum mismatch, refusing to restore" >&2
    exit 1
  fi
else
  echo "warning: no checksum file next to the archive, restoring unverified" >&2
fi

mkdir -p "$dest"
tar -xzf "$archive" -C "$dest"
echo "restored to $dest"
