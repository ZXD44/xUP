---
name: integration-contract-tests
description: Check compatibility between independently deployed producers and consumers of structured messages.
---

# Integration Contract Tests

1. Choose an actual consumer expectation and locate the producer's public serializer. Record which fields are required, optional, nullable or versioned.
2. Build sanitized fixtures from the contract, including an older message, a new optional field and a missing required field. Avoid deriving the expected result from the serializer under test.
3. Exercise production encoding and decoding boundaries in isolation. Verify the consumer's visible outcome and the documented behavior for unsupported versions.
4. Run both old-reader and old-writer cases where versions overlap. Identify the component that must be deployed first and the evidence for that order.
