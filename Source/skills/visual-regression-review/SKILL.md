---
name: visual-regression-review
description: Investigate screenshot differences after a UI change with stable viewport and fixture controls.
---

# Visual Regression Review

1. Match viewport, pixel ratio, browser, theme, language, fonts and fixture data across captures. Wait for deterministic readiness before comparing.
2. Start at the first changed layout boundary. Classify structural displacement, missing content, color changes and font rasterization separately.
3. Inspect actual spacing and computed styles on the changed component. Check an adjacent screen or variant that shares the layout.
4. Record the intended change and any unintended shifts. Update baselines only after the differences are understood and approval covers that change.
