---
name: principle-test-behavior-not-implementation
description: "Writing, changing, or keeping a test."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Would this test fail on the original defect? Would it survive an equivalent refactor? Assert the observable contract, including exact messages when callers depend on their wording.
