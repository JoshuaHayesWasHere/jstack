---
name: principle-foundational-thinking
description: "Choose a representation or decide what concurrent actors share."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Use [model the domain](../principle-model-the-domain/SKILL.md) for representation and [shared state](../principle-separate-before-serializing-shared-state/SKILL.md) for concurrent writers.

Trace the dominant reads and writes before choosing core types. Put prerequisites shared by later phases first. Share a structure only when the access patterns agree.
