---
name: show-me-your-work
description: "Keep a decision log for long or unattended work, or when the user asks for an audit trail."
disable-model-invocation: true
metadata:
  group: Ship
  group-order: "8"
---

Keep one local log. Record consequential choices, reversals and failed attempts as they happen. Run this skill's `scripts/log.sh <logfile> <phase> <decision> <why> <evidence> <result>`. Point to a stable artifact or check. Mark missing proof explicitly.

Keep credentials, private inputs and sensitive output out of the log itself. Share a redacted record only within the authorized audience. Commit it only if needed for review. Use additional reviewers or private transcript access only when the risk warrants it and permission covers that access. Prefer a minimal excerpt.

Check each evidence link against its claim. Add missing reversals and abandoned attempts that changed the outcome. Mark reconstructed entries and unresolved gaps. Keep separate runs distinguishable.
