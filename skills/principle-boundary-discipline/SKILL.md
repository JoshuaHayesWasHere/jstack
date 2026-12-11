---
name: principle-boundary-discipline
description: "Wiring validation, error handling, or framework adapters."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Parse external data at entry. Pass the validated representation inward. Recheck facts that mutable state or another writer could invalidate before acting.
