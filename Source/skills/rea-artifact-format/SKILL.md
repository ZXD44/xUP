---
name: rea-artifact-format
description: Analyze documented file layouts and implement bounded parsers for authorized artifacts with known sample inputs.
---

# REA artifact format

Check the project's format registration, tests and documentation. Start from the nearest existing format of the same shape and read its parser, reader and tests before writing code.

## Establish the layout before naming it

Collect real samples with known inputs, such as files compiled from available
sources or images with published specifications. Compare fields across
samples and against those inputs. Name a field only when that comparison or a
specification establishes it; report the rest raw with offsets. Say which
facts are observed, which are inferred and which are unknown, in the code
comments, the guide and the pull request.

Check every claimed field boundary against all samples, not one: a slot that
ends at its text's NUL in every example can still be shorter than assumed.

## Decide what the reader exposes

List stored byte ranges as entries when they are useful to hash, compare or
extract. Mark an entry encrypted only when the format declares it. Bytes that
only look opaque keep a limitation and a neutral name. Decrypting, unpacking
protection or recovering protected content is outside contribution scope
without a maintainer decision; report the limit instead.

When two containers share a layout, prefer one format with a field that
distinguishes them over parallel registrations.

## Keep it bounded and simple

Bound every count and size before allocation. Reuse an existing limit or
control before adding a fixed ceiling, and register any fixed ceiling with its
reason. Do not add settings or mechanisms for unobserved inputs.

Report the sample set, versions and results, the checks you ran, and what the
samples did not cover.

<!--
Adapted for standalone use from smartworldarafath/REA_Skill at 044cfbb5ff6964b987fd4838138c7cb080a4d11f, skills/rea-core/rea-artifact-format/SKILL.md.
MIT License

Copyright (c) 2026 Arafath Rahman

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
-->
