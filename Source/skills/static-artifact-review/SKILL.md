---
name: static-artifact-review
description: Inspect an owned software artifact with offline static methods to establish provenance, identify unexpected dependencies, and document defensive remediation.
---

# Static artifact review

1. Confirm the artifact falls within the owner's authorized review. Work from a read-only copy and retain its source, acquisition date, size, and SHA-256.
2. Identify the format using the file signature and declared architecture. On Windows, verify the Authenticode status and signer where relevant. Compare the digest with a trusted publisher reference if one exists.
3. Inspect format metadata, sections, imports, dependencies, and embedded strings with static viewers. Record observations and distinguish them from hypotheses. Keep potentially sensitive strings in the local review record as needed.
4. Compare observations with the expected build and packaging policy. Investigate discrepancies through source or release artifacts available to the owner. Treat incomplete metadata as a verification limit.
5. Document artifact identity, observed evidence, uncertainty, and suggested defensive action. Preserve findings for release verification, quarantining, remediation, or reporting through the appropriate channel.

