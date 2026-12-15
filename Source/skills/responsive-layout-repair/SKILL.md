---
name: responsive-layout-repair
description: Diagnose horizontal overflow and obstructed actions at narrow widths or browser zoom.
---

# Responsive Layout Repair

1. Reproduce at the smallest failing width with long real labels, an empty state and a populated state. Check the document scroll width against the visible viewport.
2. Find the first ancestor whose content outgrows its allocated track. Inspect intrinsic minimums, fixed dimensions, absolute positioning and long unbreakable text.
3. Correct the owning constraint. Let text wrap or columns stack. Keep genuinely wide data tables scrollable in a labeled local region.
4. Check widths just below and above the failure, browser zoom, keyboard reachability and touch targets. Confirm no content disappeared behind clipped overflow.
