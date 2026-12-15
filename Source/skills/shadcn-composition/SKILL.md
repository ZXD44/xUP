---
name: shadcn-composition
description: Integrate locally maintained shadcn/ui components while preserving variants and interaction semantics.
---

# shadcn Component Composition

1. Read the checked-in component, its local modifications and the primitive library version. Confirm which props, refs and event handlers pass through wrappers.
2. Reuse local variants and theme tokens. Preserve the primitive's keyboard behavior and accessible name. Avoid nesting interactive controls inside one another.
3. For dialogs and popovers, trace opening focus, escape, dismissal and return focus. Check portal layering in the actual screen.
4. Test both a standard consumer and one with custom variants. Preserve local edits when updating a shared component.
