#!/usr/bin/env bash
# usage: bash check.sh [TARGETS_FILE]   (each line: name url)
file="${1:-targets.txt}"
fail=0
while read -r name url; do
  [ -z "$name" ] && continue
  case "$name" in
    [#]*) continue ;;
  esac
  if curl -fsS --max-time 3 -o /dev/null "$url"; then
    echo "OK   $name"
  else
    echo "FAIL $name"
    fail=1
  fi
done < "$file"
exit $fail
