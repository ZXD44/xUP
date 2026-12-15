---
name: git-conflict-resolution
description: Reconcile overlapping edits during an authorized merge or rebase while preserving both intents.
---

# Git Conflict Resolution

1. Check repository status and identify the operation in progress. Record unrelated modified files and leave them untouched.
2. Compare the common ancestor with each side of each conflict. Establish which revision a rebase is replaying before assigning intentions to either side.
3. Resolve source semantics first. Regenerate derived files only with the project's trusted toolchain when authorized. Preserve compatible edits from both sides.
4. Check for unresolved markers, inspect the resulting diff for unrelated losses and run focused tests. Leave publication and history rewriting to the authorized workflow.
