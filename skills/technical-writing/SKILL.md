---
name: technical-writing
description: "Write or review technical docs, RFCs, README files and commit messages."
disable-model-invocation: true
metadata:
  group: Write
  group-order: "9"
---

Choose the structure for the reader's task. Put the outcome and prerequisites before instructions. Put warnings and conditions before the action they govern. Give the action, expected result and recovery for likely failures. For a decision, explain the constraint and consequence. For a commit, name the change and why it matters.

Check commands and names against the actual interface. Keep examples runnable and private details out. Use [unslop](../unslop/SKILL.md) for the final edit.

For a tutorial, lead through one working example. For a how-to, start from the task. In reference material, group exact options, defaults and constraints for lookup. In explanations, connect a decision to its alternatives. Name the actor when ownership could be ambiguous.
