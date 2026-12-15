---
name: flaky-test-isolation
description: Find order dependence, timing assumptions and leaked state in intermittently failing tests.
---

# Flaky Test Isolation

1. Capture the failing seed, execution order, worker count and first meaningful failure. Re-run with an explicit repetition limit and record successes as well as failures.
2. Compare isolated, serial and concurrent behavior. Narrow likely interference to shared time, filesystem state, global configuration, network fixtures or a resource left open.
3. Replace timing guesses with deterministic clocks, controlled completion or a signal from the system under test. Give each scenario independent state and cleanup.
4. Replay the original sequence and a different seed. Report the trial count and remaining uncertainty rather than treating a single pass as proof.
