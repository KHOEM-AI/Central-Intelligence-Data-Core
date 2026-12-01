#!/usr/bin/env bash
# Back up a directory to a timestamped .tar.gz with a SHA-256 checksum.
#
#   backup.sh [-k KEEP] [-x PATTERN]... [-n] SRC_DIR DEST_DIR
#     -k KEEP     keep the newest KEEP archives, delete older ones (default 5)
#     -x PATTERN  exclude files matching a tar --exclude pattern (repeatable)
#     -n          dry run: show what would be created, change nothing
#
# Exit codes: 0 ok, 1 backup failed, 2 bad usage.
set -euo pipefail

usage() {
  echo "usage: backup.sh [-k KEEP] [-x PATTERN]... [-n] SRC_DIR DEST_DIR" >&2
}

keep=5
dry=0
excludes=()
while getopts ":k:x:nh" opt; do
  case "$opt" in
    k) keep="$OPTARG" ;;
    x) excludes+=("--exclude=$OPTARG") ;;
    n) dry=1 ;;
    h) usage; exit 0 ;;
    *) usage; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
[ $# -eq 2 ] || { usage; exit 2; }

case "$keep" in
  '' | *[!0-9]*) echo "error: -k needs a whole number of at least 1" >&2; exit 2 ;;
esac
[ "$keep" -ge 1 ] || { echo "error: -k needs a whole number of at least 1" >&2; exit 2; }

src="$1"
dest="$2"
[ -d "$src" ] || { echo "error: source directory not found: $src" >&2; exit 1; }

name="backup-$(date +%Y%m%d-%H%M%S-%N).tar.gz"
if [ "$dry" -eq 1 ]; then
  echo "dry run: would create $dest/$name and keep the newest $keep"
  exit 0
fi

mkdir -p "$dest"
out="$dest/$name"
if ! tar -czf "$out" ${excludes[@]+"${excludes[@]}"} -C "$(dirname "$src")" "$(basename "$src")"; then
  rm -f "$out"
  echo "error: tar failed" >&2
  exit 1
fi
# Read the archive back: a backup you cannot read is not a backup.
if ! tar -tzf "$out" > /dev/null 2>&1; then
  rm -f "$out"
  echo "error: archive failed verification" >&2
  exit 1
fi
(cd "$dest" && sha256sum "$name" > "$name.sha256")
echo "created $out"

# Retention: delete archives (and their checksums) beyond the newest KEEP.
ls -1 "$dest"/backup-*.tar.gz | sort | head -n "-$keep" | while read -r old; do
  rm -f "$old" "$old.sha256"
done
