---
name: permission-scope-review
description: Review permissions requested by a plugin, MCP registration or integration before enabling it.
---

# Permission Scope Review

1. List the user-requested operations and the minimum resource scope for each. Identify the service receiving data and whether calls can write, delete, execute or transmit it.
2. Check the provider's documented controls and the current client configuration. Keep unrelated tools, broad filesystem roots and persistent credentials outside the grant.
3. Present sensitive access for explicit approval. Where supported, validate the approved scope using synthetic records and a disposable location.
4. Record how to disable the integration, revoke its authorization and confirm which data remains. Keep credentials and live tokens out of the report.
