---
name: full-stop
description: Default for PR-bound work without explicit merge authorization. Prepare a reviewed PR and leave it open.
metadata:
  group: Modes
  group-order: "1"
---

# Full Stop

Never merge or authorize merging. This restriction overrides every shared step.

Follow the current-state routing in [full-send](../full-send/SKILL.md#continue-from-the-current-state) without its merge permission. Only when the user requests a durable workflow, use [direct-workflow](../direct-workflow/SKILL.md) with explicit review mode. If the installed workflow can merge a review run, use the in-thread steps instead. A workflow worker performs only its assigned step.

## No merging

You may commit and push to this task's branch. Rebase and push with
`--force-with-lease` only if the [target branch check](../full-send/SKILL.md#target-branch) requires it.
Never merge, enable auto-merge, enter a merge queue, push
to the default branch, bypass branch protection, or delegate those actions.

Disable existing auto-merge and remove the PR from any merge queue before
work begins; check again before each push. Report these changes. If you
cannot prevent automatic merging, report the blocker before proceeding.

Read `~/repos/jstack/docs/rules.md` first. Use [full-send](../full-send/SKILL.md) for testing, implementation, review and CI checks only. For durable workflows use review mode exclusively. For multiple PRs follow its coordination reference under the same restrictions.

## Stop at the gate

Use full-send's merge gate as the readiness check. Replace its merge and
final report steps with a handoff. Finish review on the pushed branch before
opening the PR. After opening, limit changes to verified CI or integration
corrections under [review-loop](../review-loop/SKILL.md#1-scope). Never
post comments, replies or reviews on the PR. Recheck affected
behavior and make sure proof covers the final diff before handoff.

Fetch the target branch and check the live PR's head, base, checks, reviews,
and mergeability. Confirm it is open, not a draft, and not set to merge
without the user. If someone else merged it, report that instead.

- **Ready to merge:** the merge gate passes. Leave the PR open and unmerged.
- **Waiting for required approval:** only human approval remains. Confirm
  that this is the actual blocker.
- **Blocked:** explain what prevents readiness, what you tried, and what is
  needed. Follow full-send's rules for asking the user.

In T3 Code, call `unwatch_pull_request` before the handoff or a question.
Report the PR link, final head, verdict, proof, reviewer outcome, and remaining
risks. State whether the PR is still open and unmerged.
