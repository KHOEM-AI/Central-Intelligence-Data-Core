#!/usr/bin/env bash
# Starts a throwaway redis-server on port 16379 and tests queue.sh against it.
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

export REDIS_PORT=16379 QUEUE=testq
q() { bash "$d/queue.sh" "$@"; }
fails=0
check() { # name expected actual
  if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: expected [$2] got [$3]"; fails=$((fails + 1)); fi
}

check "empty length"      "0"      "$(q len)"
q push first;  q push "second job";  q push third
check "length after push" "3"      "$(q len)"
check "peek keeps head"   "first"  "$(q peek)"
check "length after peek" "3"      "$(q len)"
check "pop is FIFO 1"     "first"  "$(q pop)"
check "pop keeps spaces"  "second job" "$(q pop)"
check "pop is FIFO 3"     "third"  "$(q pop)"
q pop > /dev/null 2>&1;            check "pop on empty exit code"  "3" "$?"
q peek > /dev/null 2>&1;           check "peek on empty exit code" "3" "$?"
q > /dev/null 2>&1;                check "no command exit code"    "2" "$?"
q bogus > /dev/null 2>&1;          check "unknown command exit"    "2" "$?"
q push > /dev/null 2>&1;           check "push without job exit"   "2" "$?"
q push "" > /dev/null 2>&1;        check "push empty job exit"     "2" "$?"
REDIS_PORT=1 q len > /dev/null 2>&1; check "unreachable redis exit" "1" "$?"

if [ "$fails" -eq 0 ]; then echo "ok"; else echo "$fails test(s) failed"; exit 1; fi
