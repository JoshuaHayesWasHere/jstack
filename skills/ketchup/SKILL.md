---
name: ketchup
description: "Summarize this conversation since the last user turn, including decisions still open."
disable-model-invocation: true
metadata:
  group: Understand
  group-order: "2"
---

Say what needs my decision, if anything. Include unresolved decisions from earlier turns. For each, give your recommendation, its consequence, the main risk and the relevant link. Summarize what changed since my last message and what remains unverified. Check live status before reporting it. Omit empty sections.

Stay read-only. Start at the last human message before this request, ignoring intervening notifications and agent reports as turn boundaries. Include only decisions the user must make. State what is unknown when evidence is missing.

When a decision has alternatives, state what each option gains and costs, including the one you advise against.
