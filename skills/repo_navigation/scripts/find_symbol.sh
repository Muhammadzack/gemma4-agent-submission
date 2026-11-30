#!/bin/bash
# Usage: find_symbol.sh <name>
# Prints definition and reference sites of a symbol, grouped by file.
set -u
NAME="${1:?usage: find_symbol.sh <name>}"
cd /workspace || exit 1
grep -rn --include='*.py' --include='*.js' --include='*.ts' --include='*.java' \
  --include='*.go' --include='*.rs' --include='*.c' --include='*.cpp' \
  --include='*.rb' --include='*.php' \
  -e "\b${NAME}\b" . 2>/dev/null | grep -vE '/(node_modules|vendor|dist|build)/' \
| awk -F: '{print $1}' | sort | uniq -c | sort -rn | head -20 \
| while read -r count file; do
    echo "=== $file ($count matches) ==="
    grep -n -e "\b${NAME}\b" "$file" | head -10
  done
