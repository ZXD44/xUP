---
name: defensive-code-review
description: Review proposed software changes for correctness, authorization, data handling, dependency hygiene, and focused regression coverage.
---

# Defensive code review

1. Read the diff and inspect nearby callers needed to establish behavior. Review high-impact paths first.
2. Check inputs, resource ownership, authorization boundaries, secret handling, dependency provenance, and error recovery.
3. Follow user-controlled data across trust boundaries. Recommend safe validation or encoding and a test that asserts the expected defensive behavior.
4. For each finding, provide a location, the triggering conditions, the likely impact, and a concrete mitigation. Keep speculative risks clearly marked.
