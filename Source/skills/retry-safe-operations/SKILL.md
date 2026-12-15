---
name: retry-safe-operations
description: Design retries for a write that may complete despite a client timeout.
---

# Retry-Safe Operations

1. Trace the request from acceptance through each side effect and response. Identify the first point where success becomes ambiguous to the caller.
2. Use a stable operation key scoped to the correct caller. Define how repeated keys with a different payload are rejected, retention and concurrent duplicate behavior.
3. Persist the outcome with the local state change when possible. For external effects account for failure between submission and confirmation with a reconciliation path.
4. Test a timeout after commit, simultaneous submissions, an expired key and a rejected payload. Count resulting side effects directly.
