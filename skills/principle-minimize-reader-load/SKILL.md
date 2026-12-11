---
name: principle-minimize-reader-load
description: "Reviewing or shaping code that's hard to trace."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Trace a value from its origin to every mutation that matters here. Put related decisions together. Keep a boundary when it hides a real invariant or makes ownership clearer.
