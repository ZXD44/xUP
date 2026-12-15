---
name: ci-trust-boundaries
description: Review a CI configuration change for job permissions, artifact provenance and secret exposure.
---

# CI Trust Boundary Review

1. Identify the workflow triggers and the trust level of each input. Map which jobs receive repository writes, deployment identities or sensitive environment variables.
2. Keep validation of untrusted changes isolated from privileged publishing. Check that external actions are tied to reviewed revisions and artifact origins are verified before release.
3. Limit permissions by job and expose each sensitive value only to the step that needs it. Avoid uploading raw environment dumps or private build context.
4. Validate syntax and intended job conditions on an approved fixture. Report the remaining approval gates and who can authorize a release.
