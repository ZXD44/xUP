---
name: ci-failure-triage
description: Diagnose a failing CI job that succeeds locally or fails only on one runner.
---

# CI Failure Triage

1. Locate the earliest failed command in the relevant job. Distinguish the original failure from later artifact or teardown errors. Keep logs redacted.
2. Compare commit, OS, architecture, runtime, dependency lock, working directory and cache key against a passing job.
3. Reproduce the smallest failing step in a trusted isolated environment. Change one factor at a time and record which difference is causal.
4. Verify a clean runner and cache-hit configuration when available. Preserve quality checks and avoid broadening workflow privileges.
