#!/bin/bash
# Usage: run_tests.sh [target]
# Detects the test framework and runs the right command. With a target (a test file
# path), runs only that file; without, runs the module-wide default.
# Prints a truncated tail so a long failure list stays readable, and preserves the
# test command's exit code.
set -u
cd /workspace || exit 1
TARGET="${1:-}"
TAIL_LINES=60

# Run a command, print the tail of its output, return its real exit code.
run_and_tail() {
  out=$("$@" 2>&1)
  rc=$?
  printf '%s\n' "$out" | tail -"$TAIL_LINES"
  return "$rc"
}

if [ -n "$TARGET" ]; then
  case "$TARGET" in
    *.py)
      run_and_tail python -m pytest -x -q "$TARGET"
      ;;
    *_test.go)
      run_and_tail go test "./$(dirname "$TARGET")/..."
      ;;
    *_test.rs)
      run_and_tail cargo test "$(basename "$TARGET" .rs)"
      ;;
    *.test.js|*.test.ts|*.test.tsx|*.spec.js|*.spec.ts|*.spec.tsx)
      run_and_tail npx --no-install jest "$TARGET" \
        || run_and_tail npx --no-install vitest run "$TARGET"
      ;;
    *)
      echo "Unknown test target type: $TARGET" >&2
      exit 2
      ;;
  esac
  exit $?
fi

# No target: detect the project's framework and run its default.
if [ -f pytest.ini ] || [ -f tox.ini ] \
   || { [ -f pyproject.toml ] && grep -q pytest pyproject.toml 2>/dev/null; } \
   || ls tests/test_*.py >/dev/null 2>&1 \
   || ls test_*.py >/dev/null 2>&1; then
  run_and_tail python -m pytest -x -q
elif [ -f package.json ]; then
  run_and_tail npx --no-install jest \
    || run_and_tail npx --no-install vitest run \
    || run_and_tail npm test --silent
elif [ -f go.mod ]; then
  run_and_tail go test ./...
elif [ -f Cargo.toml ]; then
  run_and_tail cargo test
elif [ -f Makefile ] && grep -qE '^test:' Makefile 2>/dev/null; then
  run_and_tail make test
else
  echo "No test framework detected; run the project's own command manually." >&2
  exit 2
fi
