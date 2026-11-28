#!/usr/bin/env bash
set -eu
d="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/src" "$tmp/out"
echo hi > "$tmp/src/a.txt"
for i in 1 2 3 4; do KEEP=2 bash "$d/backup.sh" "$tmp/src" "$tmp/out" > /dev/null; done
n=$(ls -1 "$tmp/out" | wc -l)
[ "$n" -eq 2 ] || { echo "expected 2 backups, got $n"; exit 1; }
tar -tzf "$(ls -1 "$tmp/out"/* | head -n 1)" | grep -q a.txt
echo ok
