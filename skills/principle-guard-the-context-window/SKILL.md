---
name: principle-guard-the-context-window
description: "Large outputs, long files, repeated reads, fan-out planning."
disable-model-invocation: true
metadata:
  group: Principles
  group-order: "11"
---

Start with a targeted search and read enough surrounding code to test the hypothesis. Keep large outputs in artifacts. Pass the path, decisive excerpt and remaining uncertainty to the next reader.

After a handoff, reuse a summary only while its inputs still match. Reopen the decisive source when revisions or assumptions change.
