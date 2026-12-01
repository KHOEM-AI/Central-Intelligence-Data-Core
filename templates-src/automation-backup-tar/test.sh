#!/usr/bin/env bash
set -u
d="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
fails=0
check() { # name expected actual
  if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: expected [$2] got [$3]"; fails=$((fails + 1)); fi
}
B() { bash "$d/backup.sh" "$@"; }

mkdir -p "$tmp/src/sub" "$tmp/out"
echo hello > "$tmp/src/a.txt"
echo secret > "$tmp/src/sub/skip.log"
echo keep > "$tmp/src/sub/keep.txt"

# one backup: archive + checksum, contents readable, checksum valid
B "$tmp/src" "$tmp/out" > /dev/null; check "backup exit code" "0" "$?"
arc="$(ls -1 "$tmp/out"/backup-*.tar.gz | head -n 1)"
check "checksum file exists" "yes" "$([ -f "$arc.sha256" ] && echo yes || echo no)"
check "archive lists a.txt" "yes" "$(tar -tzf "$arc" | grep -q 'src/a.txt' && echo yes || echo no)"
check "checksum verifies" "0" "$(cd "$tmp/out" && sha256sum -c --status "$(basename "$arc").sha256"; echo $?)"

# retention keeps the newest N (archives and checksum files)
for _ in 1 2 3; do B -k 2 "$tmp/src" "$tmp/out" > /dev/null; done
check "retention keeps 2 archives"   "2" "$(ls -1 "$tmp/out"/backup-*.tar.gz | wc -l | tr -d ' ')"
check "retention keeps 2 checksums"  "2" "$(ls -1 "$tmp/out"/*.sha256 | wc -l | tr -d ' ')"

# exclude
mkdir "$tmp/out2"
B -x '*.log' "$tmp/src" "$tmp/out2" > /dev/null
arc2="$(ls -1 "$tmp/out2"/backup-*.tar.gz | head -n 1)"
check "excluded file is absent"  "no"  "$(tar -tzf "$arc2" | grep -q 'skip.log' && echo yes || echo no)"
check "other file is present"    "yes" "$(tar -tzf "$arc2" | grep -q 'keep.txt' && echo yes || echo no)"

# dry run changes nothing
B -n "$tmp/src" "$tmp/out3" > /dev/null; check "dry run exit code" "0" "$?"
check "dry run creates nothing" "no" "$([ -e "$tmp/out3" ] && echo yes || echo no)"

# restore round trip
bash "$d/restore.sh" "$arc2" "$tmp/restored" > /dev/null; check "restore exit code" "0" "$?"
check "restored content" "hello" "$(cat "$tmp/restored/src/a.txt")"

# a damaged archive is refused
cp "$arc2" "$tmp/bad.tar.gz"; cp "$arc2.sha256" "$tmp/bad.tar.gz.sha256"
sed -i 's/^./0/' "$tmp/bad.tar.gz.sha256"
bash "$d/restore.sh" "$tmp/bad.tar.gz" "$tmp/nope" > /dev/null 2>&1; check "bad checksum refused" "1" "$?"
check "nothing restored on mismatch" "no" "$([ -e "$tmp/nope" ] && echo yes || echo no)"

# usage and error exit codes
B > /dev/null 2>&1;                          check "no args exit code"        "2" "$?"
B -k 0 "$tmp/src" "$tmp/out" > /dev/null 2>&1; check "-k 0 exit code"         "2" "$?"
B -k abc "$tmp/src" "$tmp/out" > /dev/null 2>&1; check "-k abc exit code"      "2" "$?"
B -z "$tmp/src" "$tmp/out" > /dev/null 2>&1; check "unknown option exit code" "2" "$?"
B "$tmp/missing" "$tmp/out" > /dev/null 2>&1; check "missing source exit code" "1" "$?"
bash "$d/restore.sh" "$tmp/missing.tar.gz" "$tmp/x" > /dev/null 2>&1; check "missing archive exit code" "1" "$?"

if [ "$fails" -eq 0 ]; then echo "ok"; else echo "$fails test(s) failed"; exit 1; fi
