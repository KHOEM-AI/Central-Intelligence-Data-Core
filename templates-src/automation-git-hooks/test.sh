#!/usr/bin/env bash
set -eu
d="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
git init -q "$tmp"
bash "$d/install-hooks.sh" "$tmp" > /dev/null
cd "$tmp"
G="git -c user.name=t -c user.email=t@t.t"
echo SECRET=1 > .env
git add .env
if $G commit -qm bad 2> /dev/null; then echo "FAIL: .env was committed"; exit 1; fi
git rm -q --cached .env
echo hi > a.txt
git add a.txt
$G commit -qm good
echo ok
