#!/usr/bin/env bash
# ឆែក CIDC gateway និងរកកន្លែងដែល AI project ហៅ CIDC
AI_DIR="${1:-$HOME/ai-project/AI}"
source "$HOME/.cidc_env"
base=http://127.0.0.1:8800/api/cidc
H="Authorization: Bearer $CIDC_TOKEN"
echo "1) health:   $(curl -s $base/health)"
echo "2) version:  $(curl -s -H "$H" $base/version)"
echo "3) scaffold: $(curl -s -H "$H" -X POST $base/scaffold -d '{"template_id":"web-static","name":"t"}' | head -c 80)"
echo "4) កន្លែង AI ប្រើ CIDC ក្នុង $AI_DIR:"
grep -rnIE "8800|cidc|CIDC" "$AI_DIR" --exclude-dir=node_modules --exclude-dir=.git | head -20
