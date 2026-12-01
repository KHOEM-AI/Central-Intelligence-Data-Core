#!/usr/bin/env bash
set -u
d="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
fails=0
check() { # name expected actual
  if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: expected [$2] got [$3]"; fails=$((fails + 1)); fi
}
I() { bash "$d/install-hooks.sh" "$@"; }

repo="$tmp/repo"
git init -q "$repo"
G() { git -C "$repo" -c user.name=t -c user.email=t@t.t "$@"; }

I "$repo" > /dev/null;  check "install exit code" "0" "$?"
check "hook is executable" "yes" "$([ -x "$repo/.git/hooks/pre-commit" ] && echo yes || echo no)"
I "$repo" > /dev/null;  check "install twice is fine" "0" "$?"

# build secret-looking strings without writing them literally in this file
aws="$(printf '%s%s' 'AKIA' 'ABCDEFGHIJKLMNOP')"
key="$(printf '%s%s' '-----BEGIN RSA PRIV' 'ATE KEY-----')"
tok="$(printf '%s%s' 'ghp_' 'abcdefghijklmnopqrstuvwxyz0123456789')"

try_commit() { # name expected-exit file content
  printf '%s\n' "$4" > "$repo/$3"
  G add -f "$3" > /dev/null
  G commit -qm "$1" > /dev/null 2>&1
  local rc=$?
  check "$1" "$2" "$rc"
  if [ "$rc" -ne 0 ]; then G reset -q > /dev/null 2>&1; fi
  rm -f "$repo/$3"
}

try_commit "blocks .env"                 1 .env "X=1"
try_commit "blocks .pem file"            1 server.pem "x"
try_commit "blocks private key content"  1 notes.txt "$key"
try_commit "blocks AWS access key"       1 config.txt "id=$aws"
try_commit "blocks GitHub token"         1 ci.txt "t=$tok"
try_commit "blocks quoted password"      1 app.cfg 'password = "correct-horse-battery-staple"'
try_commit "allows marked line"          0 doc.txt "example $aws allow-secret"
try_commit "allows .env.example"         0 .env.example "X="
try_commit "allows normal file"          0 hello.txt "hello"

# an existing foreign hook is protected
repo2="$tmp/repo2"
git init -q "$repo2"
printf '#!/bin/sh\necho mine\n' > "$repo2/.git/hooks/pre-commit"
I "$repo2" > /dev/null 2>&1; check "refuses to overwrite foreign hook" "1" "$?"
check "foreign hook untouched" "echo mine" "$(sed -n '2p' "$repo2/.git/hooks/pre-commit")"
I --uninstall "$repo2" > /dev/null; check "uninstall leaves foreign hook" "yes" "$([ -f "$repo2/.git/hooks/pre-commit" ] && echo yes || echo no)"
I --force "$repo2" > /dev/null;     check "--force replaces it" "0" "$?"
check "forced hook is ours" "yes" "$(grep -q 'khoem-secret-guard' "$repo2/.git/hooks/pre-commit" && echo yes || echo no)"
I --uninstall "$repo2" > /dev/null; check "uninstall removes our hook" "no" "$([ -f "$repo2/.git/hooks/pre-commit" ] && echo yes || echo no)"

I "$tmp" > /dev/null 2>&1; check "not a repository exit code" "1" "$?"

if [ "$fails" -eq 0 ]; then echo "ok"; else echo "$fails test(s) failed"; exit 1; fi
