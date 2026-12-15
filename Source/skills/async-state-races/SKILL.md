---
name: async-state-races
description: Fix stale results and ordering bugs when asynchronous requests overlap.
---

# Async State Races

1. Draw the order of start, cancellation, completion and state publication for overlapping requests. Establish whether the requirement is latest-wins, serialization or independent results.
2. Control completion order with deferred responses or explicit barriers. Demonstrate the stale outcome with deterministic timing.
3. Check ownership at publication including loading and error state. Cancel obsolete work where supported and release resources when the consumer disappears.
4. Test both completion orders, failure of the older request and disposal before completion. Verify unrelated requests still make progress.
