---
name: rea-bug-fix
description: Trace a reproduced REA tool defect to the component that owns it and verify the repair with regression tests.
---

# REA bug fix

Fix the cause once, where the fact is produced, and remove what the fix makes
redundant. Check the project's development and testing guides where available.

## Trace the defect to its owner

Start from what the agent or user actually sees, then follow the call inward
until you reach the code that decides the wrong fact. Common boundaries, in
the order a call crosses them:

1. The advertised schema clients receive (the served `tools/list`, not the
   canonical contract).
2. Input validation and its error rewrite.
3. Admission: whether the tool can run in the current session.
4. Provider and session state: lifecycle stages the provider owns.
5. Error projection: code, retry semantics, recovery and remediation.
6. Result delivery: budgets, summaries and retained Evidence.

Decide where the fix belongs. A shared boundary owns how facts are carried,
formatted and enforced; the producer owns facts only it knows, such as a
lifecycle outcome, a measured limit, a current revision or the next tool. A
downstream repair cannot restore a fact the producer never recorded.

## Check siblings before fixing

Search for the same decision made elsewhere: duplicated factories, hand-built
copies of shared text, per-client or per-tool name branches, and parallel
checks that can disagree. Group confirmed instances under one root cause and
fix them together. Similar wording alone does not establish another instance;
reproduce it.

## Prove it with an independent oracle

Write the regression first and show it fails on the base revision for the
reported reason. Take expected values from independent facts, such as a
literal, a fake's observed calls, or the served schema, never from the
production function under test. Assert the key fact the bug broke (identity,
linkage, coverage, retry semantics, recovery, what was written or released),
not only that an error occurred. Prefer a public CLI/MCP workflow, then a
production-boundary test. When an existing test asserts the buggy value,
update it with the fix instead of keeping both.

## Remove what the fix supersedes

Delete the copies, fallbacks, aliases, wrappers and tests the new owner
replaces, after checking their consumers. Keep malformed-input, cancellation,
cleanup, permission, capacity and target-identity coverage.

## Keep it simple

Make the smallest change that removes the observed problem. Do not add a new
mechanism, setting or abstraction for a theoretical or client-dependent gain;
if one seems needed, state the concrete failure mode, likelihood and cost and
get agreement first. Mark output or input changes that break a previously
valid call as breaking, with migration.

Report the root cause, the structural fix, the sibling paths checked, the
validation you ran, and anything left for later.

<!--
Adapted for standalone use from smartworldarafath/REA_Skill at 044cfbb5ff6964b987fd4838138c7cb080a4d11f, skills/rea-core/rea-bug-fix/SKILL.md.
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
