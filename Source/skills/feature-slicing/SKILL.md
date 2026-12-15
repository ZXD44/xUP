---
name: feature-slicing
description: Turn a multi-part feature request into independently verifiable delivery steps.
---

# Feature Slicing

1. Write the smallest example of a user completing the requested task. Identify its precondition, action and observable outcome.
2. Follow that example from public entry point to stored data. Keep the first slice usable end to end with realistic fixtures. Record dependencies on another owner or permission.
3. Order remaining examples by risk. Consider failed requests, existing user data and repeated attempts.
4. Give each slice an acceptance check and a way to leave existing users working after rollback. Flag irreversible steps before starting them.
