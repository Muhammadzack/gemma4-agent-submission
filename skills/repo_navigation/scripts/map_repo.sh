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
find . -type d \( -name node_modules -o -name .git -o -name vendor -o -name dist \
  -o -name build \) -prune -o -type f \( -name '*.py' -o -name '*.js' -o -name '*.ts' \
  -o -name '*.java' -o -name '*.go' -o -name '*.rs' -o -name '*.c' -o -name '*.cpp' \) \
  -print 2>/dev/null | xargs -I{} dirname {} 2>/dev/null | sort | uniq -c | sort -rn | head -10
