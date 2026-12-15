---
name: module-boundaries
description: Resolve cyclic dependencies or ambiguous ownership across source modules.
---

# Module Boundaries

1. Trace the shortest import or runtime call cycle. Mark state ownership, initialization side effects and callers that need shared behavior.
2. Choose one direction for dependencies. Move a pure operation to its natural owner or pass an existing interface across the boundary. Keep lifetime management with the resource creator.
3. Preserve public entry points used by downstream callers. Check startup in a clean process and initialization in reverse order.
4. Verify the original cycle is gone using a dependency graph or focused import test. Report compatibility exports that still have consumers.
