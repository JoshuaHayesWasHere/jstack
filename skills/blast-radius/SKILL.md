---
name: blast-radius
description: "Check the impact of a proposed change across callers, data and deployment boundaries."
disable-model-invocation: true
metadata:
  group: Prove
  group-order: "6"
---

Name the assumption that makes the change safe. Follow a real caller across the affected boundary and try to disprove it, including an older consumer or stored value when relevant. Report affected paths, a counterexample or check, and any unverified exposure.
