---
name: vue-reactivity
description: Repair stale Vue views or excessive watchers when reactive inputs change.
---

# Vue Reactivity

1. Identify the installed Vue version and API style. Trace the changed value through props, refs, computed getters, watchers and the template.
2. Keep derived values in pure computations. Inspect destructuring and copied props for lost tracking. Make the parent-child update contract explicit.
3. Reserve watchers for external effects and clean up superseded work using the project's supported lifecycle. Prevent feedback loops between a watcher and its own source.
4. Verify the first render, a prop replacement, an in-place update and component disposal. Inspect the rendered result after the framework finishes updating.
