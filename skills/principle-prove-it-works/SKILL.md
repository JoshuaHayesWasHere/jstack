---
name: principle-prove-it-works
description: "After a task, before declaring done."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Exercise the actual artifact on the path the user cares about. Compare the observed result with the acceptance criterion. Report what ran, what passed and any gap between the check and the real environment.

For a bug, leak, performance or UI fix, measure the same runtime path on the real artifact before and after the fix.
Save a number, log line or screenshot from each run. A passing build, type check or snapshot test alone is not proof.
For every bug caught, add a permanent regression or guard test to the repo's full check
(`make check`, `pnpm check` or equivalent). Show it fails before the fix and passes afterward.
