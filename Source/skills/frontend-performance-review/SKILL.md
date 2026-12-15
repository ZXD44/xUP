---
name: frontend-performance-review
description: Review web delivery and runtime performance in framework-based interfaces, including React, Next.js, Vue, and component styling systems.
---

# Frontend performance review

1. Start with a user-visible bottleneck and representative input. Separate delivery time, rendering, responsiveness, and network effects.
2. Inspect where code or assets enter the page. Check unnecessary client code, serial requests, redundant data reads, and image or font loading.
3. Use the installed framework and version's conventions for caching, routing, server/client boundaries, and lazy loading where warranted.
4. Compare measured results under equivalent conditions. Verify responsive, accessible behavior and consistency of loading states.
