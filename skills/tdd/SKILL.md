---
name: tdd
description: "Use for an explicit test-first request or a bug with a cheap, reliable local reproduction."
disable-model-invocation: true
metadata:
  group: Triage
  group-order: "3"
---

For a bug, reproduce the reported behavior with the smallest reliable check. Run it before editing production code and confirm it fails for the reported reason. If a lasting test needs disproportionate setup, use a disposable reproduction and explain the gap.

Fix the cause. Rerun the same check and nearby tests. Preserve unrelated behavior and existing assertions. Report what failed before and passed afterward.

Use the closest existing test surface. If the new test passes before the fix or fails on setup, repair the reproduction first. Assert observable behavior so an equivalent refactor stays green. Never relax an assertion to make the fix pass.

Report the failing check by name, its expected and actual values, and the result of rerunning it after the fix.
