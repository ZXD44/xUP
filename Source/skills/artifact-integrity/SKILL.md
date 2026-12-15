---
name: artifact-integrity
description: Verify the identity and integrity of an approved software download before installation.
---

# Release Artifact Integrity

1. Match product name, publisher, platform, architecture and release version to the official distribution record. Keep the downloaded artifact inert during review.
2. Check the applicable signature and expected publisher using trusted platform facilities. Compare the full digest with a trustworthy release record when provided.
3. Record the antivirus engine, definition age, scan scope and actual result when available. Treat missing evidence, scan errors and detections as separate outcomes. Keep private samples local.
4. Stop on a mismatch or detection and preserve the diagnostic record. Explain what was verified and what remains unknown. A successful check cannot guarantee future behavior.
