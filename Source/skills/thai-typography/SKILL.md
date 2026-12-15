---
name: thai-typography
description: Resolve Thai text clipping, wrapping and font fallback issues in a multilingual interface.
---

# Thai Typography

1. Prepare short and long Thai strings with marks above and below the baseline, mixed Latin product names, digits and paths. Load the production font and a fallback.
2. Inspect line height, overflow, fixed control heights and truncation at narrow and wide widths. Check the first and last lines of multiline text for clipped marks.
3. Use the platform's language-aware line breaking and grapheme boundaries. Avoid splitting combining marks during manual truncation. Preserve machine-readable identifiers intended for copying.
4. Verify readable text under zoom, focus rings around enlarged controls, and round-trip copying of a sample path. Record the font and environment used.
