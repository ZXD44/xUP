---
name: tailwind-breakpoints
description: Repair Tailwind styles that differ between breakpoints or disappear in production builds.
---

# Tailwind Breakpoints

1. Read the installed Tailwind version, configured theme and source scanning rules. Locate the component's base classes and responsive overrides.
2. Check the computed style at the failing width. Identify whether the rule was omitted, overridden, or attached to the wrong ancestor.
3. Map dynamic variants to complete class names visible to the project's scanner. Make narrow-width defaults explicit and use the existing breakpoint scale for overrides.
4. Verify the generated production CSS and exercise each affected state around its breakpoint. Check long text and theme variations.
