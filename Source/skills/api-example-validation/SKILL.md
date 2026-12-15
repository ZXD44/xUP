---
name: api-example-validation
description: Write and verify a quickstart for a specific client or API operation.
---

# API Example Validation

1. Pick one supported client version and identify minimum prerequisites, the operation and expected response. Check the schema for renamed fields.
2. Use synthetic identifiers and placeholders for required credentials. Keep examples independent of a developer's private environment.
3. Exercise the sequence against a local mock. Verify each value used by a later step comes from the example or a stated prerequisite.
4. Include one recoverable error, its visible symptom and a correction. Mark any steps reviewed only statically.
