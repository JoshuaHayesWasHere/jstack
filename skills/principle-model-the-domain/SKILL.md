---
name: principle-model-the-domain
description: "Stateful logic, or code that branches a lot or repeats a shape assumption across files."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Name the states and who owns transitions. Change the representation when it removes a repeated branch or makes an invalid state impossible. Build supporting infrastructure only when a concrete caller needs it.
