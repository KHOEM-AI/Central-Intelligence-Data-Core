#!/usr/bin/env bash
# CIDC: thin wrapper. The real launcher lives in KSV (single source of truth).
# It starts CIDC API :8800 and CIDC UI :5190 together with the other services.
# Usage: ./ai.sh [run|stop|restart|status|check|brand [--approve]|audit]
# Port map of all services: see README.md (## Ports)
#
# API (read-only, Bearer token from ~/.cidc_env as CIDC_TOKEN):
#   GET  /api/cidc/health             open, no token
#   POST /api/cidc/search             {collection, query, limit, offset, ...filters}
#   POST /api/cidc/scaffold           {template_id, name}
#   GET  /api/cidc/template-sources   templates that have code
# Through the KI gateway: /gw/cidc/...  (header x-ki-token)
#
# CIDC alone (no other service):
#   source ~/.cidc_env && PORT=8800 npm start      and      UI_PORT=5190 npm run ui
set -u
LAUNCHER="${KSV_LAUNCHER:-$HOME/KSV/ai.sh}"
if [ ! -f "$LAUNCHER" ]; then
  echo "Launcher not found: $LAUNCHER (set KSV_LAUNCHER to override)" >&2
  exit 1
fi
exec bash "$LAUNCHER" "$@"
