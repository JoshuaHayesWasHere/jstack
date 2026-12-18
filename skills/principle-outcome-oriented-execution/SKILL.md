---
name: principle-outcome-oriented-execution
description: "Planned rewrites and migrations with explicit phase boundaries."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Follow [sequence verifiable units](../principle-sequence-verifiable-units/SKILL.md) for migration and handoff boundaries.

Name the final architecture and the boundaries where the system must work. Avoid compatibility code used only between private steps. Keep supported consumers working and verify the complete result before handoff.
