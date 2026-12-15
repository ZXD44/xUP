---
name: api-contract-design
description: Plan or review an API or service boundary for compatibility, clear failure modes, and operational use.
---

# API and service contracts

1. Identify callers, use cases, resources, inputs, outputs, and which component owns each state transition.
2. Define validations, authorization, idempotency, pagination, and errors applicable to the contract. Model retried or interrupted writes.
3. Check interface, event, and data compatibility for existing consumers. Plan how incompatible changes are introduced and recovered.
4. Verify with narrow contract tests and examples that use safe representative values.
