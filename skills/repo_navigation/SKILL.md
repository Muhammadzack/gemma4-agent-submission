---
name: repo_navigation
description: Recipes and ready-to-run scripts for exploring an unfamiliar repository, finding where an issue's bug lives, running the right tests, and self-reviewing the patch before submitting.
---

# Repo navigation

Use this skill throughout the main workflow: Phase 1 (overview), Phase 2 (locate),
Phase 3/5 (tests), Phase 6 (self-review). It saves time when the repository is large
or unfamiliar.

## Scripts

Run them with `run_skill_script` (they share the /workspace filesystem and count
against the same time budget as `run_command`):

- `scripts/map_repo.sh` — one-screen overview: top-level layout, build/test
  configuration files, and the largest source directories. Run this first in an
  unfamiliar repo.
- `scripts/find_symbol.sh <name>` — locate every definition and reference of a
  symbol, grouped by file, across the common source extensions.
- `scripts/run_tests.sh [target]` — detects the test framework and runs it. With a
  target (a test file path), runs only that file; without, runs the module-wide
  default. Always prints a truncated tail so a long failure list stays readable.
  Use it in Phase 3 (reproduce) and Phase 5 (validate).
- `scripts/review_diff.sh` — self-review before `submit_patch()`: files touched,
  accidentally deleted test files, unusually large changes, and leftover debug code
  (print/console.log/pdb/TODO). Fix anything it flags before submitting.

## Resources

- `resources/navigation.md` — domain knowledge: how a typical repository is
  organized, where bugs usually hide relative to a bug report's vocabulary, per-test
  commands per language, common bug patterns per language, and how to combine the
  graph tools (get_code_neighbors, search_similar_code, get_code_subgraph) with grep
  efficiently.

## When to use what

- New repo, no starting point → `map_repo.sh` first, then narrow down.
- Know the symbol name (from the issue or a stack trace) → `find_symbol.sh`, then
  `get_code_neighbors` on the definition.
- Only a concept/behavior ("retry logic", "date parsing") → `search_similar_code`,
  then confirm with `read_file`.
- Need to run or re-run tests → `run_tests.sh <test-file>`, then the module default
  once your targeted run passes.
- About to call `submit_patch()` → `review_diff.sh` first, every time.
