---
name: focused-debugging
description: Trace and fix a reproducible software failure with narrowly scoped evidence and regression checks. Use when behavior diverges from the expected result.
---

# Focused debugging

1. Record the expected result, actual result, and smallest reproducing input. If reproducing requires private data, construct a representative fixture.
2. Locate the behavior's entry point with a precise search. Read the nearby code, the first relevant stack frames, and existing focused tests.
3. Identify the earliest state that diverges. Rank a few hypotheses against the evidence and test a single hypothesis at a time.
4. Fix the underlying condition in its owning component. Preserve neighboring behavior and existing data formats.
5. Run the narrow reproduction and the nearest affected tests. Report the observed result and any verification limit.
