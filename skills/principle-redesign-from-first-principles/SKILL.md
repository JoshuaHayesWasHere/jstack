---
name: principle-redesign-from-first-principles
description: "Evaluate a design that keeps accumulating workarounds."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

When workarounds accumulate, ask what shape today's requirements would suggest from scratch. Compare that design with a local fix, including migration cost and compatibility. Change the boundary only if the evidence warrants it.

Carry a changed contract through types, callers, examples and docs. Verify the migration path as well as the end state.
