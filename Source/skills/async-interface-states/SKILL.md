---
name: async-interface-states
description: Design loading, stale, empty, offline and error states for a user-facing request.
---

# Async Interface States

1. List what the user can still do before data arrives and during refresh. Distinguish an empty dataset from an active filter with no matches or a failed request.
2. Reserve space for the final content, retain useful previous data when valid, and mark stale content clearly. Keep retry and filter recovery actions near the affected region.
3. Prevent duplicate writes while a request is pending. Preserve unsaved input on failure and announce important state changes once through the existing accessibility pattern.
4. Use deterministic fixtures for slow, empty, failed and recovered responses. Verify focus placement and ensure a late response cannot overwrite a newer selection.
