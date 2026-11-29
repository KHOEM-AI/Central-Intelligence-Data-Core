#!/usr/bin/env bash
# A tiny FIFO job queue on a Redis list.
#   queue.sh push JOB   add a job to the tail
#   queue.sh pop        remove and print the job at the head
#   queue.sh peek       print the head without removing it
#   queue.sh len        print the number of waiting jobs
# Environment: REDIS_HOST (127.0.0.1), REDIS_PORT (6379), QUEUE (jobs)
# Exit codes: 0 ok, 1 cannot reach Redis, 2 bad usage, 3 queue is empty.
set -euo pipefail

host="${REDIS_HOST:-127.0.0.1}"
port="${REDIS_PORT:-6379}"
queue="${QUEUE:-jobs}"

r() { redis-cli -h "$host" -p "$port" "$@"; }

usage() {
  echo "usage: queue.sh push JOB | pop | peek | len" >&2
}

cmd="${1:-}"
[ -n "$cmd" ] || { usage; exit 2; }
shift

case "$cmd" in
  push) [ $# -eq 1 ] && [ -n "$1" ] || { usage; exit 2; } ;;
  pop | peek | len) [ $# -eq 0 ] || { usage; exit 2; } ;;
  *) usage; exit 2 ;;
esac

if [ "$(r PING 2> /dev/null || true)" != "PONG" ]; then
  echo "error: cannot reach redis at $host:$port" >&2
  exit 1
fi

case "$cmd" in
  push) r RPUSH "$queue" "$1" > /dev/null ;;
  pop)
    job="$(r LPOP "$queue")"
    [ -n "$job" ] || exit 3
    echo "$job"
    ;;
  peek)
    job="$(r LINDEX "$queue" 0)"
    [ -n "$job" ] || exit 3
    echo "$job"
    ;;
  len) r LLEN "$queue" ;;
esac
