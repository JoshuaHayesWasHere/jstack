---
name: principle-migrate-callers-then-delete-legacy-apis
description: "A new internal API while old callers exist."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Find callers, including external consumers. Migrate them and verify the new contract. Remove the old API only when no supported caller depends on it. If external usage is unknown, plan a compatible transition.
