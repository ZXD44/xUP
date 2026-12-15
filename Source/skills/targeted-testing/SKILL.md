---
name: targeted-testing
description: Design focused unit, integration, regression, browser, or performance tests for changed software and identify coverage gaps.
---

# Targeted testing

1. Identify the user-visible contract and the failure mode the change could introduce. Use the repository's existing harness and conventions.
2. Choose the cheapest layer that can observe the contract. Use end-to-end fixtures for interactions where isolated tests would miss the failure.
3. Cover the relevant normal path, edge case, and error or recovery path. Keep data synthetic and isolate network, clock, filesystem, or account dependencies.
4. Run the focused checks first. For performance, record workload, environment, repeat count, and before-and-after measurements.
5. Report executed commands and actual outcomes. Identify environment-dependent coverage gaps explicitly.
