---
name: principle-type-system-discipline
description: "Designing types or a signature in any typed language."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Parse untrusted values into domain types at the boundary. Make state handling exhaustive. Use distinct types for values that callers could plausibly confuse, such as cents and dollars. Avoid casts that hide missing validation.

When a schema owns a shape, derive the type from it. A second handwritten definition can drift.
