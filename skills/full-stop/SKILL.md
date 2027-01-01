---
name: full-stop
description: Default for PR-bound work without explicit merge authorization. Prepare a reviewed PR, hand it to the project's orchestrator and leave it open.
metadata:
  group: Modes
  group-order: "1"
---

# Full Stop

Never merge or authorize merging. This restriction overrides every shared step.

Read `~/repos/jstack/docs/rules.md` then `~/repos/jstack/docs/delivery.md`.

Before any simulator check, follow "Paid simulator and Codemagic runs" in `~/repos/jstack/docs/delivery.md`.

## No merging

You may commit and push to this task's branch. Rebase and push with
`--force-with-lease` only if the shared target branch check requires it.
Never merge, enable auto-merge, enter a merge queue, push
to the default branch, bypass branch protection, or delegate those actions.

Disable existing auto-merge and remove the PR from any merge queue before
work begins; check again before each push. Report these changes. If you
cannot prevent automatic merging, report the blocker before proceeding.

## Stop at the gate

Recheck the live head, base, CI, reviews and mergeability. Confirm the PR is open, ready and cannot merge automatically. If someone else merged it, report that instead. Investigate questions without assuming a scope change. Recheck affected proof and readiness after a confirmed defect or revised requirement.

- **Ready to merge:** the shared readiness gate passes. Leave the PR open and unmerged. Hand it to the project's orchestrator as "Merging" in `~/repos/jstack/docs/delivery.md` says, marked **full stop**.
- **Waiting for required approval:** only human approval remains. Confirm
  that this is the actual blocker.
- **Blocked:** explain what prevents readiness, what you tried, and what is
  needed. Follow the shared escalation rules.

In T3 Code, call `unwatch_pull_request` before the handoff or a question.
Report the PR link, final head, verdict, proof, reviewer outcome, and remaining
risks. State whether the PR is still open and unmerged and which orchestrator
thread has it.
