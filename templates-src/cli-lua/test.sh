#!/usr/bin/env bash
# Behaviour tests for the wcl tool. Override the command with RUN, e.g.:
#   RUN="perl wcl.pl" bash test.sh
set -u
RUN="${RUN:-./app}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
fails=0

check() { # name expected actual
  if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: expected [$2] got [$3]"; fails=$((fails + 1)); fi
}

check "all counts (stdin)"      "2 3 6"  "$(printf 'a b\nc\n' | $RUN)"
check "lines only"              "2"      "$(printf 'a b\nc\n' | $RUN -l)"
check "words and bytes"         "3 6"    "$(printf 'a b\nc\n' | $RUN -w -c)"
check "no trailing newline"     "0 2 3"  "$(printf 'a b' | $RUN)"
check "empty input"             "0 0 0"  "$($RUN < /dev/null)"
check "tabs and blank lines"    "3 2 6"  "$(printf 'x\t\ny\n\n' | $RUN)"

printf 'one two\nthree\n' > "$tmp/f.txt"
check "file argument"           "2 3 14 $tmp/f.txt" "$($RUN "$tmp/f.txt")"
check "dash means stdin"        "2 3 14" "$(printf 'one two\nthree\n' | $RUN -)"

$RUN -x < /dev/null > /dev/null 2>&1; check "unknown option exit code" "2" "$?"
$RUN "$tmp/missing" > /dev/null 2>&1;  check "missing file exit code"   "1" "$?"
$RUN a b < /dev/null > /dev/null 2>&1; check "too many args exit code"  "2" "$?"
$RUN --help > /dev/null 2>&1;          check "help exit code"           "0" "$?"
check "error goes to stderr"    ""       "$($RUN "$tmp/missing" 2> /dev/null)"

if [ "$fails" -eq 0 ]; then echo "ok"; else echo "$fails test(s) failed"; exit 1; fi
