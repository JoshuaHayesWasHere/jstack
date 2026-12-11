---
name: principle-sequence-verifiable-units
description: "Multi-step work and how you stack commits and PRs."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Establish a baseline, change one unit and check it before the next. Observe a regression test fail before fixing the bug. Keep expected failures inside the working step. During a private migration, identify temporary breakage and its repair step. Verify every handoff, including commits meant to stand alone.
