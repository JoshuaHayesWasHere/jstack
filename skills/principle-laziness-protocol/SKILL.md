---
name: principle-laziness-protocol
description: "Refactoring, sizing a diff, or tempted to add abstractions, layers, or signal threading."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Follow [subtract before you add](../principle-subtract-before-you-add/SKILL.md).

Make the decision once at its owner. Pass the result instead of threading unrelated state through callers. Prefer a local edit when an abstraction would only forward the same arguments.
