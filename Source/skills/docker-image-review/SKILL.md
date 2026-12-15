---
name: docker-image-review
description: Review container build context, layer reuse and runtime requirements.
---

# Docker Image Review

1. Inspect the Dockerfile and ignore rules. Map the executable to required libraries, certificates, assets and writable paths. Exclude private context and local credentials.
2. Separate dependency inputs from frequently changed source to improve layer reuse. Keep build-only tools out of the runtime stage and review provenance for each base image.
3. Use the existing non-privileged runtime model where supported. Confirm signal handling, working directory, health checks and access to required files.
4. With an authorized local build compare size and startup behavior before and after the change. Check a clean and incremental build.
