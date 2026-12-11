---
name: principle-make-operations-idempotent
description: "Commands, lifecycle steps, or loops that run amid crashes and retries."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Replay a request after a crash between the side effect and acknowledgment. Recover its result or safely finish it once. In direct-workflow, retry with the original request key. Require evidence that an owner is stale before taking over.
