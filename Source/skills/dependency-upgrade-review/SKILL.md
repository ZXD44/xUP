---
name: dependency-upgrade-review
description: Evaluate a requested dependency update for provenance, compatibility and rollback.
---

# Dependency Upgrade Review

1. Identify the direct request, resolved package, source registry and current lockfile entry. Review publisher release notes and runtime requirements for the candidate version.
2. Check the publisher identity, integrity metadata, new install scripts and transitive changes. Pause if provenance is unclear or the update requires unexpected privileges.
3. Keep the lockfile diff focused and use an isolated trusted build environment for verification. Exercise a representative import, the affected API and its tests.
4. Report the selected version, behavior changes and any dependency changes outside the requested scope. Retain the known working manifest and lockfile as a recovery pair.
