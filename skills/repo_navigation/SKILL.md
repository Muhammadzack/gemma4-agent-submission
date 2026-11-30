---
name: repo_navigation
description: Step-by-step recipe for exploring an unfamiliar repository and finding where an issue's bug lives, including ready-to-run shell scripts.
---

# Repo navigation

Use this skill in Phase 2 (Locate) of the main workflow. It saves time when the
repository is large or unfamiliar.

## Scripts

Run them with `run_skill_script` (they share the /workspace filesystem and count
against the same time budget as `run_command`):

- `scripts/find_symbol.sh <name>` — locate every definition and reference of a
  symbol, grouped by file, across the common source extensions.
- `scripts/map_repo.sh` — one-screen overview: top-level layout, build/test
  configuration files, and the largest source directories.

## Resources

- `resources/navigation.md` — domain knowledge: how a typical repository is
  organized, where bugs usually hide relative to a bug report's vocabulary, and
  how to combine the graph tools (get_code_neighbors, search_similar_code,
  get_code_subgraph) with grep efficiently.

## When to use what

- Know the symbol name (from the issue or a stack trace) → `find_symbol.sh`, then
  `get_code_neighbors` on the definition.
- Only a concept/behavior ("retry logic", "date parsing") → `search_similar_code`,
  then confirm with `read_file`.
- New repo, no starting point → `map_repo.sh` first, then narrow down.
