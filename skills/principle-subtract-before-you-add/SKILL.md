---
name: principle-subtract-before-you-add
description: "Sequencing an addition, refactor, or rewrite."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Check who relies on the existing behavior before removing it. Look for a redundant path or an existing owner first. Prefer the smallest change that preserves the contract and leaves each decision with one owner.
