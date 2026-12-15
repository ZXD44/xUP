---
name: postgres-query-plan
description: Investigate a slow PostgreSQL query using an authorized plan and representative parameters.
---

# PostgreSQL Query Plan Review

1. Record query shape, parameter distribution, row counts and relevant indexes without exposing private values. Compare a common case with a rare one.
2. Begin with a planning-only estimate. Treat execution-based analysis as running the statement and reserve it for an approved isolated dataset.
3. Follow dominant work through scan, join and sort nodes. Compare estimated and actual rows where supplied, accounting for loop counts. Check statistics and predicates first.
4. Measure the candidate against the same input set. Verify row equality, ordering, write cost and storage impact.
