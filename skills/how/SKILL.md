---
name: how
description: "Trace runtime behavior or find which module owns a change. Use why for motivation."
disable-model-invocation: true
metadata:
  group: Understand
  group-order: "2"
---

Trace one concrete input from entry point to observable effect. Cite the decision points. For async paths, follow what schedules the work, who completes it and where the result becomes visible. If the user asks where to change something, name the owner and the contract a change must preserve. Use history only when the question depends on intent.
