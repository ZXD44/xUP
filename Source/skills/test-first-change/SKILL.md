---
name: test-first-change
description: Implement a new behavior through a small failing example, a passing change and a cleanup pass.
---

# Test-First Development

1. Translate one acceptance criterion into an observable outcome at the narrowest stable public interface. Choose input values that distinguish the new behavior from existing behavior.
2. Write the failing example and run it. Confirm the failure points to the missing behavior and the fixture itself starts correctly.
3. Implement the smallest complete change for that behavior. Re-run the example and nearby tests. Refactor shared logic only once the outcome is protected.
4. Add a second example covering the nearest important boundary. Report the observed failing and passing results, or the exact execution limitation.
