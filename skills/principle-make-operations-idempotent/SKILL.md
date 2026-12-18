---
name: principle-make-operations-idempotent
description: "Commands, lifecycle steps, or loops that run amid crashes and retries."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Replay a request after a crash between the side effect and acknowledgment. Recover its result or safely finish it once. In direct-workflow, retry with the original request key. Require evidence that an owner is stale before taking over.

Walk each interruption point. Reconcile partial records, temporary files, locks and claimed jobs against current state. Check that a second run converges without repeating completed effects.
