#!/usr/bin/env bash
set -u
d="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
cat > "$tmp/srv.py" <<'PY'
import http.server, sys

class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        auth = self.headers.get("Authorization", "")
        if self.path == "/health":
            code = 200
        elif self.path == "/secure":
            code = 200 if auth == "Bearer s3cret-token" else 401
        elif self.path == "/boom":
            code = 500
        else:
            code = 404
        self.send_response(code)
        self.end_headers()
    def log_message(self, *a):
        pass

http.server.HTTPServer(("127.0.0.1", int(sys.argv[1])), H).serve_forever()
PY
python3 "$tmp/srv.py" 18999 > /dev/null 2>&1 &
pid=$!
trap 'kill $pid 2> /dev/null; rm -rf "$tmp"' EXIT
for _ in 1 2 3 4 5 6 7 8 9 10; do
  curl -s -o /dev/null --max-time 1 http://127.0.0.1:18999/health && break
  sleep 1
done

fails=0
check() { # name expected actual
  if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: expected [$2] got [$3]"; fails=$((fails + 1)); fi
}
C() { bash "$d/check.sh" "$@"; }
B=http://127.0.0.1:18999

t() { printf '%s\n' "$@" > "$tmp/t.txt"; }

t "up $B/health";                     out="$(C "$tmp/t.txt")"; rc=$?
check "healthy target"        "OK   up|ok=1 auth=0 fail=0 skip=0|0" "$(echo "$out" | tr '\n' '|')$rc"

t "locked $B/secure";                 out="$(C "$tmp/t.txt")"; rc=$?
check "401 is AUTH, not FAIL" "AUTH locked (reachable, needs credentials)|ok=0 auth=1 fail=0 skip=0|0" "$(echo "$out" | tr '\n' '|')$rc"

t "locked $B/secure bearer:HC_TOKEN"; out="$(HC_TOKEN=s3cret-token C "$tmp/t.txt")"; rc=$?
check "bearer token accepted" "OK   locked|ok=1 auth=0 fail=0 skip=0|0" "$(echo "$out" | tr '\n' '|')$rc"
check "token never printed"   "no" "$(echo "$out" | grep -q 's3cret' && echo yes || echo no)"

t "locked $B/secure bearer:HC_UNSET"; out="$(C "$tmp/t.txt")"; rc=$?
check "unset bearer variable is SKIP" "ok=0 auth=0 fail=0 skip=1|0" "$(echo "$out" | tail -n 1)|$rc"

t "evil $B/health bearer:a[\$(touch $tmp/pwned)]"; C "$tmp/t.txt" > /dev/null 2>&1
check "invalid variable name is not evaluated" "no" "$([ -e "$tmp/pwned" ] && echo yes || echo no)"

t "boom $B/boom";                     out="$(C "$tmp/t.txt")"; rc=$?
check "500 is FAIL"           "FAIL boom (500)|ok=0 auth=0 fail=1 skip=0|1" "$(echo "$out" | tr '\n' '|')$rc"

t "down http://127.0.0.1:18998/health"; out="$(C "$tmp/t.txt")"; rc=$?
check "closed port is FAIL"   "FAIL down (000)|ok=0 auth=0 fail=1 skip=0|1" "$(echo "$out" | tr '\n' '|')$rc"

t "gone $B/missing expect:404";       out="$(C "$tmp/t.txt")"; rc=$?
check "expect:404 is healthy" "OK   gone|ok=1 auth=0 fail=0 skip=0|0" "$(echo "$out" | tr '\n' '|')$rc"

t "# comment" "" "up $B/health";      out="$(C -q "$tmp/t.txt")"
check "comments skipped, -q hides OK" "ok=1 auth=0 fail=0 skip=0" "$out"

C -r 0 "$tmp/t.txt" > /dev/null 2>&1;      check "bad -r exit code"       "2" "$?"
C -x "$tmp/t.txt" > /dev/null 2>&1;        check "unknown option exit"    "2" "$?"
C "$tmp/does-not-exist" > /dev/null 2>&1;  check "missing file exit code" "2" "$?"

if [ "$fails" -eq 0 ]; then echo "ok"; else echo "$fails test(s) failed"; exit 1; fi
