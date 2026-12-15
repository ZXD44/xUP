---
name: tabular-import-validation
description: Implement repeatable CSV imports with explicit data-quality handling.
---

# Tabular Import Validation

1. Define the header, encoding, delimiter, quoting, null representation and expected units. Preserve identifiers with leading zeros as strings.
2. Construct a fixture with quoted delimiters, embedded line breaks, empty fields, Unicode, duplicates and a malformed trailing row.
3. Validate before committing rows. Define duplicate-key behavior and whether one failure rejects the file or only the row. Identify errors by row and field without exposing private values.
4. Reconcile accepted, rejected and skipped counts against the source. Import the same fixture twice and check the duplicate policy.
