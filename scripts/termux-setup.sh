#!/usr/bin/env bash
# One-time Termux setup for CIDC. Safe to run again. No editor needed.
set -euo pipefail

if ! command -v pkg >/dev/null 2>&1; then
  echo "pkg not found: run this inside Termux." >&2
  exit 1
fi

pkg update -y
pkg install -y nodejs git unzip

ENV_FILE="$HOME/.cidc_env"
if [ ! -f "$ENV_FILE" ]; then
  token="$(node -e 'process.stdout.write(require("crypto").randomBytes(24).toString("hex"))')"
  printf 'export CIDC_TOKEN=%s\n' "$token" > "$ENV_FILE"
  chmod 600 "$ENV_FILE"
  echo "Created $ENV_FILE (token is private, never commit it)."
else
  echo "$ENV_FILE already exists, kept as is."
fi

cd "$(dirname "$0")/.."
npm run validate
echo
echo "Ready. Start the gateway:  source ~/.cidc_env && PORT=8800 npm start"
