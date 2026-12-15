---
name: safe-refactoring
description: Simplify existing code while preserving supported behavior, interfaces, and persisted data. Use when a change reorganizes existing logic.
---

# Safe refactoring

1. List supported entry points and invariants from callers and existing tests.
2. Select the smallest structural change that removes a concrete maintenance problem. Reuse stable code paths and avoid new layers unless they remove repetition with identical behavior.
3. Consider invalid input, retries, concurrency, rollback, and data from older versions where the affected path handles these cases.
4. Run focused checks for affected entry points and compare behavior at the boundary.
