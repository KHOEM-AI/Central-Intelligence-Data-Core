#!/usr/bin/env bash
set -u
d="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
echo ok > "$tmp/health"
python3 -m http.server 18999 --bind 127.0.0.1 --directory "$tmp" > /dev/null 2>&1 &
pid=$!
trap 'kill $pid 2> /dev/null; rm -rf "$tmp"' EXIT
for _ in 1 2 3 4 5 6 7 8 9 10; do
  curl -s -o /dev/null --max-time 1 http://127.0.0.1:18999/health && break
  sleep 1
done
echo "up http://127.0.0.1:18999/health" > "$tmp/up.txt"
echo "down http://127.0.0.1:18998/health" > "$tmp/down.txt"
bash "$d/check.sh" "$tmp/up.txt" > /dev/null || { echo "FAIL: up target reported down"; exit 1; }
if bash "$d/check.sh" "$tmp/down.txt" > /dev/null 2>&1; then echo "FAIL: down target reported up"; exit 1; fi
echo ok
