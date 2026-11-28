#!/usr/bin/env bash
# Needs a running redis-server. Port from REDIS_PORT (default 6379).
set -euo pipefail
port="${REDIS_PORT:-6379}"
r() { redis-cli -h 127.0.0.1 -p "$port" "$@"; }
r SET greeting "Hello, KHOEM" > /dev/null
r GET greeting
r INCR counter
