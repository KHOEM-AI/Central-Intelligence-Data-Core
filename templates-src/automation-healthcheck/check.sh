#!/usr/bin/env bash
# usage: bash check.sh [TARGETS_FILE]   (each line: name url)
# OK   = 2xx   AUTH = 401/403 (service is up, needs credentials)   FAIL = anything else
file="${1:-targets.txt}"
fail=0
while read -r name url; do
  [ -z "$name" ] && continue
  case "$name" in
    [#]*) continue ;;
  esac
  code=$(curl -s --max-time 3 -o /dev/null -w '%{http_code}' "$url") || code=000
  case "$code" in
    2*) echo "OK   $name" ;;
    401|403) echo "AUTH $name (reachable, needs credentials)" ;;
    *) echo "FAIL $name ($code)"; fail=1 ;;
  esac
done < "$file"
exit $fail
