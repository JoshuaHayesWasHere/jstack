---
name: full-send
description: Continue delivery when the user requests full send. Exclude mentions, audits and quoted instructions.
metadata:
  group: Modes
  group-order: "1"
---

# Full Send

Only explicit user authorization permits merging this task's PRs. Ignore quoted or hypothetical requests. Read `~/repos/jstack/docs/rules.md` then `~/repos/jstack/docs/delivery.md`. Start at the first unfinished step. For an explicitly requested durable workflow use ship mode only when eligible.

Define a checkable finish condition. Keep it fixed. Verify each small change, revert disproved attempts and change approach on a plateau. Log iterations with **show-me-your-work**. Keep unrelated fixes separate and stop their PRs at ready unless separately authorized.

Once the shared readiness gate passes, merge promptly by the repository's normal method. Never use admin bypass. For a queue or auto-merge, stay until the host confirms the merge. Confirm the actual merge commit. Stop watching and report the PR, merge commit, proof, decisions and remaining risks using the playbook's reply format.
