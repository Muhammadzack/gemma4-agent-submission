#!/bin/bash
# Usage: map_repo.sh
# One-screen overview of the repository in /workspace.
set -u
cd /workspace || exit 1
echo "== Top level =="
ls -F
echo
echo "== Build / test configs present =="
for f in package.json pyproject.toml setup.py setup.cfg requirements.txt \
         Cargo.toml go.mod Makefile CMakeLists.txt pom.xml build.gradle \
         tox.ini pytest.ini tsconfig.json; do
  [ -f "$f" ] && echo "- $f"
done
echo
echo "== Largest source dirs (file counts) =="
find . -type f \
  | grep -E '[.](py|js|ts|jsx|tsx|java|go|rs|c|cpp|rb|php)$' \
  | grep -v '/[.]git/' | grep -v '/node_modules/' \
  | grep -v '/vendor/' | grep -v '/dist/' | grep -v '/build/' \
  | xargs -n1 dirname 2>/dev/null | sort | uniq -c | sort -rn | head -10
