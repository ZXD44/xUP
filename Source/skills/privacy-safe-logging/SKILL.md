---
name: privacy-safe-logging
description: Review a logging change for unnecessary personal data, session identifiers and credentials.
---

# Privacy-Safe Logging

1. Trace a representative synthetic event through application logging, exception formatting and any export boundary. Identify what the operator needs to diagnose that event.
2. Define a small allowlist of safe fields. Use bounded reason codes and opaque correlation values. Keep raw request bodies, tokens, private paths and secrets out of diagnostic output.
3. Check nested objects, exception messages and fallback serialization. Add a fixture with synthetic markers and verify none reaches the captured output.
4. Verify useful context remains for triage, including the operation, outcome and correlation key. Document where retention and access are controlled.
