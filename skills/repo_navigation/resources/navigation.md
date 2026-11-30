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

## Reading a repository fast

1. README + the build/test config tell you the test command. Run the *targeted* test
   file, never the full suite, until Phase 5.
2. Source directories mirror concepts. The bug report's nouns usually map to a
   directory or module name directly.
3. Tests encode intended behavior. Reading the test that covers the broken area is
   the fastest spec available — it shows expected inputs/outputs you can reuse when
   validating.

## Combining graph tools with grep efficiently

- `search_similar_code` is best with 3-8 plain words ("parse date string timezone"),
  not code. Treat its top-k as candidate anchors, then verify with `read_file`.
- `get_code_neighbors` answers "who uses this / what does this use". If a neighbor's
  name matches the issue's vocabulary, that is your next read.
- `get_code_subgraph` pays off when you already have 2-4 symbols and need their
  relationships in one call — cheaper than several neighbor calls.
- Use `read_file` with start/end lines. Reading a 200-line slice costs far less
  context than dumping the file; grep for the anchor line number first.
