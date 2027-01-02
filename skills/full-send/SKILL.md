---
name: full-send
description: Continue delivery when the user requests full send. Exclude mentions, audits, quoted instructions and mockup or workshop threads, which use handoff.
metadata:
  group: Modes
  group-order: "1"
---

# Full Send

Full send means the project's orchestrator carries this task's PRs through to merge. Only explicit user authorization grants it. Ignore quoted or hypothetical requests. In a mockup or workshop thread that does not already own the change as its builder or orchestrator, run [handoff](../handoff/SKILL.md) instead and stop here. Read `~/repos/jstack/docs/rules.md` then `~/repos/jstack/docs/delivery.md`. Start at the first unfinished step.

Define a checkable finish condition. Keep it fixed. Verify each small change, revert disproved attempts and change approach on a plateau. Log iterations with **show-me-your-work**. Keep unrelated fixes separate and stop their PRs at ready unless separately authorized.

Once the shared readiness gate passes, follow "Merging" in `~/repos/jstack/docs/delivery.md`. Its rule on blocking automatic merging applies from the start. Unless you are the project's orchestrator, never merge, enable auto-merge or enter a merge queue. Hand the PR to the orchestrator marked **full send** with the user's words, then report the PR, head, orchestrator thread, proof, decisions and remaining risks using the playbook's reply format. The orchestrator merges without asking the user again.
