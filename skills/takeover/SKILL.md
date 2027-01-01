---
name: takeover
description: "Take over an existing branch, PR or agent thread when explicitly asked."
metadata:
  group: Ship
  group-order: "8"
---

Recover the goal, latest user corrections, reviews and uncommitted work. Reconcile the handoff with the live branch, PR and active owner before acting. Resolve ownership before starting another run. Use [modernize](../modernize/SKILL.md) to check the idea against the current base.

Preserve original authors and co-author trailers. For a requested replacement, import original commits on a new branch and add corrections separately. Link and credit the source in the PR. Preserve verified human credit through squash. Never guess identities, overwrite unrelated edits or modify the original PR without permission.

Reproduce the issue or exercise the intended workflow independently. Recheck the source for concurrent changes. Continue from the first unfinished step under the requested mode. For PR work default to [full-stop](../full-stop/SKILL.md) unless the user explicitly authorized full send. In a **project-lead** run the lead's brief is the explicit request and lets a replacement builder continue on the original branch and PR. Work the user hands to the lead or makes it aware of joins that run, and the lead may merge it under "Project-lead runs" in `~/repos/jstack/docs/delivery.md`. Otherwise taking over grants no merge, and the project's orchestrator does every merge. It never grants closure or public replies. Report inherited work, corrections, proof, credit and gaps.
