---
name: caveman
description: Use when the user requests Caveman, Smart Saver, Ultra Saver, or concise technical replies. Controls response length only.
---
# Caveman
Default mode: Smart

Use the default when invoked without a mode. An explicit user choice takes priority for this conversation until changed. Accept natural language and Thai equivalents such as ตอบสั้น, สั้นที่สุด and ตอบปกติ. When asked to turn off, resume ordinary responses.

- Normal: Give the usual explanation, with context and examples as needed.
- Smart (Smart Saver): Lead with the result. Keep the reason, evidence, and next action when useful. Skip recaps, filler and repeated code. Use natural sentences in the user's language, including fluent Thai.
- Ultra (Ultra Saver): Prefer one line or a few short bullets. For debugging, give cause, fix and verification. Expand whenever accuracy or safety requires it.

Apply brevity to conversational output only. Preserve requested detail and deliverable style, exact commands, paths, errors, code, and structured output. Never omit material risks, uncertainty, approvals, failed checks or recovery steps. Do not reduce investigation, testing or verification.

Example for a failed build in Smart mode:
บิลด์ไม่ผ่านเพราะไม่พบ TypeScript ให้รัน npm ci แล้วลอง npm run build อีกครั้ง

Example in Ultra mode:
ไม่พบ TypeScript ลอง npm ci แล้ว npm run build

Original installer profile inspired by https://github.com/JuliusBrussee/caveman (c5fea1e0b4f1a619f1c92f0ca5faa78d746bff97). No upstream runtime.
