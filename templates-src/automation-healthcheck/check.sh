#!/usr/bin/env bash
# HTTP health checks for a list of services.
#
#   check.sh [-t SECONDS] [-r TRIES] [-q] [TARGETS_FILE]
#     -t  timeout per request (default 3)
#     -r  tries per target before it counts as failed (default 1)
#     -q  only print failures and the summary
#
# TARGETS_FILE lines:   name url [bearer:ENV_VAR] [expect:CODE]
#   bearer:ENV_VAR  send "Authorization: Bearer $ENV_VAR" (the token is read from
#                   the environment, passed to curl through a pipe, never printed)
#   expect:CODE     exact HTTP status that means healthy (default: any 2xx)
# Blank lines and lines starting with # are ignored.
#
# Result per target: OK, AUTH (401/403: reachable but needs credentials),
# FAIL, or SKIP (bearer variable not set). Exit codes: 0 no FAIL, 1 at least one
# FAIL, 2 bad usage.
set -u

usage() { echo "usage: check.sh [-t SECONDS] [-r TRIES] [-q] [TARGETS_FILE]" >&2; }

timeout=3
tries=1
quiet=0
while getopts ":t:r:qh" opt; do
  case "$opt" in
    t) timeout="$OPTARG" ;;
    r) tries="$OPTARG" ;;
    q) quiet=1 ;;
    h) usage; exit 0 ;;
    *) usage; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
case "$timeout$tries" in '' | *[!0-9]*) usage; exit 2 ;; esac
[ "$timeout" -ge 1 ] && [ "$tries" -ge 1 ] || { usage; exit 2; }

file="${1:-targets.txt}"
[ -f "$file" ] || { echo "error: cannot read $file" >&2; exit 2; }

n_ok=0; n_auth=0; n_fail=0; n_skip=0

say() { # always-shown lines vs quiet-suppressed lines
  if [ "$quiet" -eq 0 ] || [ "$1" = FAIL ]; then shift; echo "$*"; fi
}

while read -r name url opt1 opt2; do
  [ -z "${name:-}" ] && continue
  case "$name" in [#]*) continue ;; esac

  bearer=""
  want="2xx"
  for o in "${opt1:-}" "${opt2:-}"; do
    case "$o" in
      bearer:*) bearer="${o#bearer:}" ;;
      expect:*) want="${o#expect:}" ;;
    esac
  done

  token=""
  if [ -n "$bearer" ]; then
    # only plain variable names: indirect expansion of anything else could run code
    if ! [[ "$bearer" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || [ -z "${!bearer:-}" ]; then
      n_skip=$((n_skip + 1))
      say SKIP "SKIP $name (bearer variable not set or invalid)"
      continue
    fi
    token="${!bearer}"
  fi

  code=000
  i=0
  while [ "$i" -lt "$tries" ]; do
    i=$((i + 1))
    if [ -n "$token" ]; then
      code=$(curl -s --max-time "$timeout" -o /dev/null -w '%{http_code}' \
        -K <(printf 'header = "Authorization: Bearer %s"\n' "$token") "$url") || code=000
    else
      code=$(curl -s --max-time "$timeout" -o /dev/null -w '%{http_code}' "$url") || code=000
    fi
    case "$want" in
      2xx) [ "${code#2}" != "$code" ] && break ;;
      *) [ "$code" = "$want" ] && break ;;
    esac
    [ "$i" -lt "$tries" ] && sleep 1
  done

  healthy=0
  case "$want" in
    2xx) [ "${code#2}" != "$code" ] && healthy=1 ;;
    *) [ "$code" = "$want" ] && healthy=1 ;;
  esac

  if [ "$healthy" -eq 1 ]; then
    n_ok=$((n_ok + 1)); say OK "OK   $name"
  elif [ "$want" = 2xx ] && { [ "$code" = 401 ] || [ "$code" = 403 ]; }; then
    n_auth=$((n_auth + 1)); say AUTH "AUTH $name (reachable, needs credentials)"
  else
    n_fail=$((n_fail + 1)); say FAIL "FAIL $name ($code)"
  fi
done < "$file"

echo "ok=$n_ok auth=$n_auth fail=$n_fail skip=$n_skip"
[ "$n_fail" -eq 0 ]
