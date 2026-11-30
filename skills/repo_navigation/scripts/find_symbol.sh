#!/bin/bash
# Usage: find_symbol.sh <name>
# Prints definition and reference sites of a symbol, grouped by file.
set -u
NAME="${1:?usage: find_symbol.sh <name>}"
cd /workspace || exit 1
grep -rnw --include='*.py' --include='*.js' --include='*.ts' --include='*.java' \
  --include='*.go' --include='*.rs' --include='*.c' --include='*.cpp' \
  --include='*.rb' --include='*.php' \
  -e "$NAME" . 2>/dev/null \
| grep -v '/[.]git/' | grep -v '/node_modules/' \
| grep -v '/vendor/' | grep -v '/dist/' | grep -v '/build/' \
| awk -F: '{print $1}' | sort | uniq -c | sort -rn | head -20 \
| while read -r count file; do
    echo "=== $file ($count matches) ==="
    grep -nw -e "$NAME" "$file" | head -10
  done
