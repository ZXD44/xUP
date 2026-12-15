---
name: schema-rollout
description: Plan a schema migration across mixed application deployment versions.
---

# Database Schema Rollout

1. Find the affected readers, writers, constraints and existing data representations. List application versions that may coexist.
2. Prefer an additive first change. Define how old and new writers coexist and plan a bounded, resumable backfill with deterministic progress.
3. Exercise the migration on disposable data with missing values, duplicates and a partially completed backfill. Check lock duration with representative volumes.
4. Specify the verification gate before removing old columns or constraints. Separate destructive cleanup from rollout and document recovery limits.
