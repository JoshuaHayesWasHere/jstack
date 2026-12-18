---
name: principle-fix-root-causes
description: "Debugging."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Could the triggering state be legitimate? Trace a failing input to the first wrong decision. Fix the owner and rerun the reproduction. Check other in-scope callers for the same assumption.

Handle legitimate states at the failing boundary. For invalid states, fix the producer instead of masking the symptom with a retry or guard. Instrument unclear state before choosing.
