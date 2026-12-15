---
name: service-capacity-plan
description: Estimate service capacity and bottlenecks from workload and latency targets.
---

# Service Capacity Planning

1. Record peak request rate, payload size, request mix, bursts and downstream call counts with units. Separate measured traffic from scenario estimates.
2. Multiply arrival rate by mean service time in seconds to estimate steady-state concurrency. Repeat per constrained dependency and account for retry amplification.
3. Estimate storage growth from retained writes, retention duration and replicas. Show the effect of doubling the largest uncertain input.
4. Compare demand to known limits and state which assumption needs a controlled benchmark. Report tail latency separately from mean concurrency.
