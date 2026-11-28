#!/usr/bin/env bash
# Starts a throwaway redis-server on port 16379, runs demo.sh, checks output.
set -u
d="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
redis-server --port 16379 --bind 127.0.0.1 --save "" --appendonly no --dir "$tmp" > /dev/null 2>&1 &
pid=$!
trap 'kill $pid 2> /dev/null; rm -rf "$tmp"' EXIT
for _ in 1 2 3 4 5 6 7 8 9 10; do
  [ "$(redis-cli -p 16379 PING 2> /dev/null)" = "PONG" ] && break
  sleep 1
done
out="$(REDIS_PORT=16379 bash "$d/demo.sh")" || { echo "FAIL: demo.sh failed"; exit 1; }
[ "$(echo "$out" | head -n 1)" = "Hello, KHOEM" ] || { echo "FAIL: GET"; exit 1; }
[ "$(echo "$out" | tail -n 1)" = "1" ] || { echo "FAIL: INCR"; exit 1; }
echo ok
