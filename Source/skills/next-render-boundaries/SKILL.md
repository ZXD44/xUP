---
name: next-render-boundaries
description: Resolve App Router rendering boundaries, hydration differences and unnecessary client code.
---

# Next.js Rendering Boundaries

1. Confirm the project's Next.js version and router. Follow one request through the page, layouts and the first interactive component.
2. Keep server-only data access on the server and isolate browser-dependent behavior in the smallest practical client component. Pass only serializable display values across the boundary.
3. Compare initial server output with the first browser render. Check locale, time-dependent values, conditional markup and browser-only storage for mismatches.
4. Verify a hard refresh and client navigation. Inspect the rendered response and client payload for accidental private data, and check loading and error transitions.
