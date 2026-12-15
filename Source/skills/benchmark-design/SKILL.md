---
name: benchmark-design
description: Measure the performance of an implementation change using a reproducible workload.
---

# Benchmark Design

1. Define one performance claim and a correctness check for the same workload. Record the execution environment, dataset shape and a representative baseline.
2. Separate setup from measured work. Account for warmup, caches and background noise. Interleave comparison runs where environmental drift could favor one variant.
3. Collect multiple samples under the same limits. Report the distribution, sample count and relevant resource usage. Keep cold-start and steady-state results separate.
4. Verify output equivalence and compare the effect with noise. State what sizes and environments the measurement actually covers.
