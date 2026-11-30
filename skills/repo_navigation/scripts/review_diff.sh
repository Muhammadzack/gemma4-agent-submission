#!/bin/bash
# Usage: review_diff.sh
# Self-review before submit_patch(): flags unintended files, deleted tests,
# oversized changes, and leftover debug code. Run it, fix what it flags, then submit.
set -u
cd /workspace || exit 1

echo "== Files touched =="
git diff HEAD --stat | tail -25

echo
echo "== Deleted test files (seharusnya tidak ada) =="
DELETED_TESTS=$(git diff HEAD --name-status | grep -E '^D' | grep -iE 'test|spec')
if [ -n "${DELETED_TESTS:-}" ]; then
  echo "$DELETED_TESTS"
  echo ">>> RESTORE with: git checkout -- <file>"
else
  echo "(tidak ada)"
fi

echo
echo "== File dengan perubahan besar (>60 baris) =="
BIG=$(git diff HEAD --numstat | awk '$1 + $2 > 60 {print}')
if [ -n "${BIG:-}" ]; then
  echo "$BIG"
  echo ">>> Cek: apakah semua memang diperlukan issue ini?"
else
  echo "(tidak ada)"
fi

echo
echo "== Sisa kode debug di baris yang ditambah =="
DEBUG=$(git diff HEAD | grep -E '^[+]' | grep -E 'console[.]log|print[(]|pdb[.]set_trace|breakpoint[(]|import pdb|TODO|FIXME')
if [ -n "${DEBUG:-}" ]; then
  echo "$DEBUG"
  echo ">>> Hapus sebelum submit."
else
  echo "(tidak ada)"
fi
