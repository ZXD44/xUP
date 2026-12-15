---
name: change-impact-map
description: Map affected call sites, stored data and tests before changing a shared contract.
---

# Change Impact Map

1. Start with the symbol, field or message changing. Locate its producer, direct consumers and any persisted representation using scoped search.
2. Trace one representative request across module boundaries. Check indirect references in configuration, generated clients and adapters only where the project uses them.
3. Group consumers by expected behavior and identify compatibility obligations for older data or external callers. Attach one focused validation per group.
4. Return a concise map with file locations and unverified edges. Keep local symbols and private repository content inside the authorized workspace.
