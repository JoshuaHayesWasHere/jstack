---
name: architect
description: "Sketch ownership, types and interfaces before a change that could lock in the wrong shape."
disable-model-invocation: true
metadata:
  group: Design
  group-order: "4"
---

Trace affected callers. Name the owner of each state change and sketch the smallest interface that preserves their contracts. Compare alternatives when a concrete tradeoff changes the choice. Explain the decision and what would invalidate it. Stop at the sketch for design-only requests.
