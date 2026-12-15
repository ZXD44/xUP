---
name: playwright-user-flow
description: Write a reliable Playwright test for a browser workflow in a controlled environment.
---

# Playwright User Flow

1. Use a local application or approved test environment with synthetic records. Start each scenario in an isolated browser context and prepare its own data.
2. Select interactive controls by role, label or the project's stable test contract. Model observable actions and wait for the resulting state through retryable assertions.
3. Isolate third-party services using fixtures where possible. Include one recoverable error and verify the user can continue without losing input.
4. Repeat the scenario alone and with neighboring tests. Inspect a sanitized trace for failures and keep screenshots or recordings containing private data local.
