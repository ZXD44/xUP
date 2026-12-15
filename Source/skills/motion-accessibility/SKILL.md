---
name: motion-accessibility
description: Implement transitions that communicate state changes and respect reduced-motion settings.
---

# Accessible UI Motion

1. Name the action each transition clarifies and identify its final state. Ensure the interaction remains understandable with all motion disabled.
2. Animate the smallest changing region. Keep layout stable and preserve focus order while content appears or disappears.
3. Handle reversal, interrupted navigation and rapid repeated input. Commit application state independently of an animation completion event that may never arrive.
4. Test normal and reduced-motion preferences, keyboard activation and a slower device profile. Verify hidden elements leave the tab sequence.
