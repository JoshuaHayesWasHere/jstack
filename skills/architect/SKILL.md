---
name: architect
description: "Sketch ownership, types and interfaces before a change that could lock in the wrong shape."
disable-model-invocation: true
metadata:
  group: Design
  group-order: "4"
---

Trace affected callers. Name the owner of each state change and sketch the smallest interface that preserves their contracts. For a hard-to-reverse choice, sketch two materially different designs. Compare state ownership, what callers must know and migration cost. Keep straightforward local edits local. Explain the decision and what would invalidate it. Stop at the sketch for design-only requests.
