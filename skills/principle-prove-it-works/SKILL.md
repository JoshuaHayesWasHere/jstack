---
name: principle-prove-it-works
description: "After a task, before declaring done."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Exercise the actual artifact on the path the user cares about. Compare the observed result with the acceptance criterion. Report what ran, what passed and any gap between the check and the real environment.

Confirm the check reached the intended revision and exercised the affected path. Zero selected tests, stale output and a successful command that did no work leave the claim unproven.
