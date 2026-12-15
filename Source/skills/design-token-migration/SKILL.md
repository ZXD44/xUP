---
name: design-token-migration
description: Consolidate repeated style values into a design system across components and themes.
---

# Design Token Migration

1. Sample a few related components and inventory their foreground, surface, border, spacing and focus values in each supported theme.
2. Group values by visual role. Keep identical colors separate when one represents risk and another represents branding. Reuse existing semantic tokens first.
3. Update one representative component and compare default, hover, focus, disabled and error states. Check contrast for each foreground and its actual background.
4. Expand to the requested consumers only after the sample works. Record exceptions such as data-series colors that need an independent scale.
