---
name: upgrade-guide
description: Prepare migration instructions for a changed API, CLI flag or configuration format.
---

# Upgrade Guide

1. Compare the last supported version with the target. Identify affected users by their current configuration or API call and state the versions covered.
2. Show a minimal before-and-after example with synthetic values. Explain omitted fields, defaults and deprecated aliases.
3. Describe how to preserve the original state, apply the change once, verify it and handle repeat runs. State when conversion makes a downgrade unsafe.
4. Validate the sequence on fresh and older fixtures. Distinguish required steps from optional improvements.
