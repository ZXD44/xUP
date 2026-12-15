---
name: architecture-decision
description: Compare design options for a consequential technical choice with competing constraints.
---

# Architecture Decision

1. Describe the decision through one workload or user journey. Collect constraints on budget, latency, compatibility and ownership. Mark assumptions explicitly.
2. Compare the current design and realistic alternatives against the same workload. Trace read, write and failure behavior through each.
3. Identify the assumption most likely to reverse the choice. Use a small local measurement or a supplied operational metric to bound it.
4. Recommend one option, explain the tradeoff and name the threshold that should trigger reconsideration. Save a separate decision record only when requested.
