# Navigation heuristics

## Where bugs usually live, relative to the report's vocabulary

- The bug report names a function or error string → start at that exact symbol. The
  defect is often in the caller, not the callee: check `get_code_neighbors(node)` on
  the named function and inspect who calls it with which arguments.
- The report describes wrong output but no symbol → the defect is usually in the
  last transformation before the output: search for the format of the wrong output
  (string template, format string, serialization function).
- The report is about edge cases (empty, zero, negative, unicode, timezone, very
  large) → look for missing guards: comparisons without equality branches, integer
  division, slicing off-by-one, missing `else`, unchecked length.
- The report is a crash/stack trace → the topmost frame inside the project (not the
  framework) is the suspect; the fix usually belongs one or two frames up, where bad
  data should have been validated.
- The report is a feature request → the change usually spans three places: the core
  function, the public API/facade exposing it, and a config or type definition.
  Check all three before submitting.

## Per-language test commands

`run_tests.sh` picks these automatically; use them directly when you need finer
control (a single test function, a package):

- Python / pytest: `python -m pytest -x -q path::test_name`; module: `python -m
  pytest -x -q <dir>`.
- JavaScript/TypeScript / jest or vitest: `npx --no-install jest path` or
  `npx --no-install vitest run path`.
- Go: `go test ./pkg/...`; single test: `go test ./pkg/ -run TestName`.
- Rust: `cargo test <module>`; keep `cargo test` (full) for Phase 5 only if fast.
- Makefile projects: `make test` or the target shown in the Makefile.
- Prefer the repo's own runner over your memory of it: check package.json scripts /
  pyproject / Makefile for the project's configured command and flags (coverage
  plugins, custom configs).

## Common bug patterns per language

- Python: mutable default arguments, `is` vs `==` on values, off-by-one slicing,
  timezone-naive datetimes, str/bytes confusion, exception swallowed by a bare
  `except`, dict iteration during mutation.
- JavaScript/TypeScript: `==` coercion, unawaited promises, `this` binding in
  callbacks, off-by-one `slice`, `Number` precision, mutating shared objects/arrays,
  missing `default` in switch.
- Go: shadowed `err`, nil map/slice access, missing mutex, integer division on
  counts, `defer` in loops, wrong format verb.
- Rust/C/C++: integer overflow and unsigned underflow, off-by-one loop bounds,
  uninitialized memory, iterator invalidation, buffer length vs capacity.
- All: boundary conditions (0, 1, empty, negative, max), case/encoding sensitivity,
  locale and timezone assumptions.

## Reading a repository fast

1. README + the build/test config tell you the test command. Run the *targeted* test
   file, never the full suite, until Phase 5.
2. Source directories mirror concepts. The bug report's nouns usually map to a
   directory or module name directly.
3. Tests encode intended behavior. Reading the test that covers the broken area is
   the fastest spec available — it shows expected inputs/outputs you can reuse when
   validating.
4. Recent git history can hint at the fragile spot: `git log --oneline -5 -- <file>`
   shows what changed lately around the bug.

## Combining graph tools with grep efficiently

- `search_similar_code` is best with 3-8 plain words ("parse date string timezone"),
  not code. Treat its top-k as candidate anchors, then verify with `read_file`.
- `get_code_neighbors` answers "who uses this / what does this use". If a neighbor's
  name matches the issue's vocabulary, that is your next read.
- `get_code_subgraph` pays off when you already have 2-4 symbols and need their
  relationships in one call — cheaper than several neighbor calls.
- Use `read_file` with start/end lines. Reading a 200-line slice costs far less
  context than dumping the file; grep for the anchor line number first.
