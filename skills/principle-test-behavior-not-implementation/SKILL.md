---
name: principle-test-behavior-not-implementation
description: "Writing, changing, or keeping a test."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Would this test fail on the original defect? Would it survive an equivalent refactor? Assert the observable contract, including exact messages when callers depend on their wording.

Derive expected values from the requirement independently of the code under test. Pair a forbidden effect with an allowed case so disabling the feature cannot make the test pass.
