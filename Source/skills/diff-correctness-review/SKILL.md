---
name: diff-correctness-review
description: Review a proposed patch for behavior regressions and failure handling before merging.
---

# Diff Correctness Review

1. Identify the comparison base and changed public behavior. Inspect nearby callers and tests that depend on those exact lines.
2. Walk a normal and a boundary input through both versions. Consider stale data, partial writes and concurrent calls when the change affects them.
3. For each material issue, identify the changed line, give a reproducible input and explain its consequence. Separate verified defects from open questions.
4. Order findings by user impact. State what was verified and name any untested boundary. Leave code untouched for review-only requests.
