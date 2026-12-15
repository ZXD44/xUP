---
name: service-observability
description: Add diagnostic signals for a specific user-visible failure or latency objective.
---

# Service Observability

1. Start with one user action and define success, failure and completion. Specify the measurement window and which requests form the denominator.
2. Place timing and outcome observations at the owning boundary. Use bounded label sets and keep private identifiers out of metrics.
3. Correlate a synthetic failing request with a sanitized trace or log. Verify internal retries are counted separately from user requests.
4. Show how the signals distinguish upstream delay from local processing. Record an actionable alert condition and its first diagnostic step.
