# คลังสกิล V2

อัปเดต 15 ธันวาคม 2026 ตามเวลาไทย คลังมีสกิลพร้อมใช้งาน 54 รายการ เป็นสกิลต้นฉบับของโครงการ 51 รายการ รวม 42 รายการใหม่ใน V2 และสกิลข้อความที่ปรับจาก REA_Skill 2 รายการและ Ponytail 1 รายการภายใต้ MIT กฎและ MCP มีประเภทแยกในทะเบียน

เลือกสกิลด้วยรหัสในตาราง ชื่อที่เอเจนต์แสดงอาจแตกต่างกันตามเวอร์ชันและขอบเขตที่ติดตั้ง ตัวเลขในรายงานนี้คือจำนวนสกิลที่บรรจุในไฟล์ ตัวติดตั้งใช้สถานะและพาธของแต่ละเอเจนต์เพื่อดูว่าติดตั้งรายการใดแล้ว

## ที่มาและการตรวจสอบ

แต่ละสกิลเป็น SKILL.md หนึ่งไฟล์ มีชื่อ คำอธิบายว่าเหมาะกับงานใด และขั้นตอนตรวจผล ฉบับนี้ตรวจชื่อ 54 รายการว่าตรงกับโฟลเดอร์ ตรวจโครงสร้างส่วนหัวและค่า SHA-256 ของไฟล์กับทะเบียน ตรวจว่ามีเฉพาะไฟล์ Markdown ในโฟลเดอร์ skills และทบทวนเนื้อหาสกิลใหม่ การทดสอบกับเอเจนต์ทุกเวอร์ชันและการสแกนไวรัสเป็นงานแยกต่างหาก [ทะเบียน](../manifests/content.json) · [มาตรฐาน Agent Skills](https://agentskills.io/specification) · [คู่มือ Codex](https://learn.chatgpt.com/docs/build-skills) · [คู่มือ Claude Code](https://code.claude.com/docs/en/skills)

ไฟล์ต้นฉบับของโครงการอ้างลิงก์มาตรฐานในช่อง source และระบุผู้สร้างในช่อง provenance ส่วน rea-artifact-format และ rea-bug-fix มีพาธต้นทางพร้อม commit และเก็บใบอนุญาตในไฟล์ ข้อมูลการตรวจชุดภายนอกอยู่ใน [รายงานค้นคว้า](RESEARCH.md)

ชุดภายนอกที่ระบุ review ในทะเบียนยังอยู่ในสถานะสำหรับประเมิน บางชุดใช้หลายไฟล์ ฮุก หรือคำแนะนำที่เชื่อมโยงกัน จึงต้องตรวจสิทธิ์การแจกจ่ายและส่วนประกอบของรุ่นที่ต้องการก่อนบรรจุ [Superpowers](https://github.com/obra/superpowers) · [Matt Pocock](https://github.com/mattpocock/skills) · [Addy Osmani](https://github.com/addyosmani/agent-skills) · [Vercel](https://github.com/vercel-labs/agent-skills)

## วิธีเลือกให้ตรงงาน

- เมื่อแก้ข้อผิดพลาดทั่วไป ให้เริ่มจาก focused-debugging สำหรับปัญหาลำดับตอบกลับของงานพร้อมกันเลือก async-state-races และสำหรับเครื่องมือ REA เลือก rea-bug-fix
- เมื่อกำหนดขอบเขตการทดสอบ เลือก targeted-testing เมื่อต้องลงมือเขียนการทดสอบก่อนโค้ดใช้ test-first-change หากปัญหาเกิดขึ้นเป็นครั้งคราวให้ใช้ flaky-test-isolation
- เมื่อต้องการประหยัดโทเคน ใช้ context-budget วางขอบเขตข้อมูล ใช้ change-impact-map เมื่อมีสัญญาร่วมหลายจุด และใช้ session-handoff เมื่อส่งต่องาน การประหยัดจริงขึ้นกับระบบคัดเลือกสกิลของเอเจนต์และงานที่ทำ
- เมื่อปรับหน้าจอภาษาไทย ให้เริ่มจาก thai-typography หากตัวอักษรถูกตัด แล้วใช้ visual-regression-review เมื่อจำเป็นต้องเปรียบเทียบภาพก่อนและหลัง

## เอกสารอ้างอิงตามหัวข้อ

- งานส่วนติดต่อผู้ใช้ [WCAG](https://www.w3.org/WAI/WCAG22/quickref/) · [React](https://react.dev/learn/choosing-the-state-structure) · [Next.js](https://nextjs.org/docs/app/getting-started/server-and-client-components) · [Vue](https://vuejs.org/guide/essentials/computed.html) · [Tailwind CSS](https://tailwindcss.com/docs/responsive-design) · [shadcn/ui](https://ui.shadcn.com/docs)
- ข้อมูลและการส่งมอบ [PostgreSQL](https://www.postgresql.org/docs/current/using-explain.html) · [SQLite](https://www.sqlite.org/backup.html) · [Docker](https://docs.docker.com/build/building/best-practices/)
- การทดสอบและการควบคุมสิทธิ์ [Playwright](https://playwright.dev/docs/best-practices) · [GitHub Actions](https://docs.github.com/en/actions/reference/security/secure-use) · [OWASP Logging](https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html)

## การพัฒนาซอฟต์แวร์ สถาปัตยกรรม ข้อมูล และ DevOps (22)

| รหัสและไฟล์ | งานที่เหมาะสม |
|---|---|
| [api-contract-design](../skills/api-contract-design/SKILL.md) | API design, architecture and system design |
| [api-example-validation](../skills/api-example-validation/SKILL.md) | Write and verify a quickstart for a specific client or API operation. |
| [architecture-decision](../skills/architecture-decision/SKILL.md) | Compare design options for a consequential technical choice with competing constraints. |
| [async-state-races](../skills/async-state-races/SKILL.md) | Fix stale results and ordering bugs when asynchronous requests overlap. |
| [ci-failure-triage](../skills/ci-failure-triage/SKILL.md) | Diagnose a failing CI job that succeeds locally or fails only on one runner. |
| [diff-correctness-review](../skills/diff-correctness-review/SKILL.md) | Review a proposed patch for behavior regressions and failure handling before merging. |
| [docker-image-review](../skills/docker-image-review/SKILL.md) | Review container build context, layer reuse and runtime requirements. |
| [feature-slicing](../skills/feature-slicing/SKILL.md) | Turn a multi-part feature request into independently verifiable delivery steps. |
| [ponytail](../skills/ponytail/SKILL.md) | ลดโค้ดส่วนเกินโดยคงการตรวจสอบและทดสอบ ใช้เฉพาะสกิลหลักจาก [ต้นฉบับ MIT](https://github.com/DietrichGebert/ponytail/tree/c01848810e995f356b91dfcf5d1d24fa8c5dda67) |
| [caveman](../skills/caveman/SKILL.md) | เลือกความกระชับของคำตอบด้วยเมนู C |
| [focused-debugging](../skills/focused-debugging/SKILL.md) | Systematic debugging and root cause analysis |
| [git-conflict-resolution](../skills/git-conflict-resolution/SKILL.md) | Reconcile overlapping edits during an authorized merge or rebase while preserving both intents. |
| [module-boundaries](../skills/module-boundaries/SKILL.md) | Resolve cyclic dependencies or ambiguous ownership across source modules. |
| [postgres-query-plan](../skills/postgres-query-plan/SKILL.md) | Investigate a slow PostgreSQL query using an authorized plan and representative parameters. |
| [rea-artifact-format](../skills/rea-artifact-format/SKILL.md) | Compare known file layouts and implement bounded parsers. |
| [rea-bug-fix](../skills/rea-bug-fix/SKILL.md) | Trace a reproduced tool defect and verify the fix with an independent regression test. |
| [retry-safe-operations](../skills/retry-safe-operations/SKILL.md) | Design retries for a write that may complete despite a client timeout. |
| [safe-refactoring](../skills/safe-refactoring/SKILL.md) | Behavior-preserving refactoring, clean code and SOLID |
| [schema-rollout](../skills/schema-rollout/SKILL.md) | Plan a schema migration across mixed application deployment versions. |
| [service-capacity-plan](../skills/service-capacity-plan/SKILL.md) | Estimate service capacity and bottlenecks from workload and latency targets. |
| [service-observability](../skills/service-observability/SKILL.md) | Add diagnostic signals for a specific user-visible failure or latency objective. |
| [sqlite-restore-drill](../skills/sqlite-restore-drill/SKILL.md) | Validate application recovery from a SQLite backup using a disposable copy. |
| [tabular-import-validation](../skills/tabular-import-validation/SKILL.md) | Implement repeatable CSV imports with explicit data-quality handling. |
| [upgrade-guide](../skills/upgrade-guide/SKILL.md) | Prepare migration instructions for a changed API, CLI flag or configuration format. |

## ส่วนติดต่อผู้ใช้และประสบการณ์ใช้งาน (13)

| รหัสและไฟล์ | งานที่เหมาะสม |
|---|---|
| [accessible-ui-review](../skills/accessible-ui-review/SKILL.md) | Accessibility, responsive UI, design systems, typography, and motion |
| [async-interface-states](../skills/async-interface-states/SKILL.md) | Design loading, stale, empty, offline and error states for a user-facing request. |
| [design-token-migration](../skills/design-token-migration/SKILL.md) | Consolidate repeated style values into a design system across components and themes. |
| [frontend-performance-review](../skills/frontend-performance-review/SKILL.md) | Web performance and usability in React, Next.js, and Vue |
| [motion-accessibility](../skills/motion-accessibility/SKILL.md) | Implement transitions that communicate state changes and respect reduced-motion settings. |
| [next-render-boundaries](../skills/next-render-boundaries/SKILL.md) | Resolve App Router rendering boundaries, hydration differences and unnecessary client code. |
| [react-state-model](../skills/react-state-model/SKILL.md) | Correct conflicting or duplicated React state in forms, selections and component trees. |
| [responsive-layout-repair](../skills/responsive-layout-repair/SKILL.md) | Diagnose horizontal overflow and obstructed actions at narrow widths or browser zoom. |
| [shadcn-composition](../skills/shadcn-composition/SKILL.md) | Integrate locally maintained shadcn/ui components while preserving variants and interaction semantics. |
| [tailwind-breakpoints](../skills/tailwind-breakpoints/SKILL.md) | Repair Tailwind styles that differ between breakpoints or disappear in production builds. |
| [thai-typography](../skills/thai-typography/SKILL.md) | Resolve Thai text clipping, wrapping and font fallback issues in a multilingual interface. |
| [visual-regression-review](../skills/visual-regression-review/SKILL.md) | Investigate screenshot differences after a UI change with stable viewport and fixture controls. |
| [vue-reactivity](../skills/vue-reactivity/SKILL.md) | Repair stale Vue views or excessive watchers when reactive inputs change. |

## การทดสอบและความปลอดภัยเชิงป้องกัน (12)

| รหัสและไฟล์ | งานที่เหมาะสม |
|---|---|
| [artifact-integrity](../skills/artifact-integrity/SKILL.md) | Verify the identity and integrity of an approved software download before installation. |
| [benchmark-design](../skills/benchmark-design/SKILL.md) | Measure the performance of an implementation change using a reproducible workload. |
| [ci-trust-boundaries](../skills/ci-trust-boundaries/SKILL.md) | Review a CI configuration change for job permissions, artifact provenance and secret exposure. |
| [defensive-code-review](../skills/defensive-code-review/SKILL.md) | Security, secrets, dependency hygiene and correctness reviews |
| [dependency-upgrade-review](../skills/dependency-upgrade-review/SKILL.md) | Evaluate a requested dependency update for provenance, compatibility and rollback. |
| [flaky-test-isolation](../skills/flaky-test-isolation/SKILL.md) | Find order dependence, timing assumptions and leaked state in intermittently failing tests. |
| [integration-contract-tests](../skills/integration-contract-tests/SKILL.md) | Check compatibility between independently deployed producers and consumers of structured messages. |
| [permission-scope-review](../skills/permission-scope-review/SKILL.md) | Review permissions requested by a plugin, MCP registration or integration before enabling it. |
| [playwright-user-flow](../skills/playwright-user-flow/SKILL.md) | Write a reliable Playwright test for a browser workflow in a controlled environment. |
| [privacy-safe-logging](../skills/privacy-safe-logging/SKILL.md) | Review a logging change for unnecessary personal data, session identifiers and credentials. |
| [targeted-testing](../skills/targeted-testing/SKILL.md) | TDD and unit, integration, regression, E2E, browser and performance testing |
| [test-first-change](../skills/test-first-change/SKILL.md) | Implement a new behavior through a small failing example, a passing change and a cleanup pass. |

## บริบทและการส่งต่องาน (4)

| รหัสและไฟล์ | งานที่เหมาะสม |
|---|---|
| [change-impact-map](../skills/change-impact-map/SKILL.md) | Map affected call sites, stored data and tests before changing a shared contract. |
| [context-budget](../skills/context-budget/SKILL.md) | Reduce excessive tool output while preserving the evidence needed to complete a coding task. |
| [scoped-context](../skills/scoped-context/SKILL.md) | Targeted file selection and contextual handoffs with no persistence |
| [session-handoff](../skills/session-handoff/SKILL.md) | Prepare a compact handoff for a partially completed engineering task. |

## การตรวจไฟล์ที่ได้รับอนุญาต (1)

| รหัสและไฟล์ | งานที่เหมาะสม |
|---|---|
| [static-artifact-review](../skills/static-artifact-review/SKILL.md) | Defensive static inspection of owned artifacts, hashes, signatures, imports and provenance |
