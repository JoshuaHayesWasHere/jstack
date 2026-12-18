---
name: modernize
description: "Assess an old PR against its current base before rebasing or reworking it. Use for modernize requests."
metadata:
  group: Ship
  group-order: "8"
---

Fetch the intended base and current head. Record both revisions. Read the original goal, corrections, reviews and diff. Check whether the failure still exists, another change solved it, or new APIs, ownership or data formats invalidate the design.

- **Obsolete.** Cite the replacement or disproved premise. Stop without closing or rewriting anything.
- **Rework.** The goal survives but a rebase would restore obsolete behavior. Explain the smallest redesign. Proceed only within the authorized scope.
- **Continue.** Preserve compatible work and matching proof. Being behind alone does not require a rewrite.

Assessment grants no writes. For an authorized update follow the delivery owner's target and review rules. Isolate dirty or shared checkouts. Compare any rewrite with `git range-diff`, verify behavior and obtain approval for the new head before updating an open PR. Guard any authorized force-push with an explicit lease against the recorded remote SHA. Stop if it moved. Report the disposition, evidence and remaining gates.
