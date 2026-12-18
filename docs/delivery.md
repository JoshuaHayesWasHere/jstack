# Shared delivery steps

The active mode controls merging. Stay in thread by default. Start at the first unfinished step.

1. **Locate the work.** Check the checkout, diff, branch, owner, remote head, PR and evidence. Coordinators pass the mode to one owner. Continue active or paused runs with that owner. Reconcile interrupted workers and late pushes before retrying. Preserve unrelated work. Keep local changes and settled decisions. For an old PR use **modernize** to check continued relevance before updating. For an explicit transfer apply **takeover** once before resuming. Existing approved work goes straight to remaining gates. Implement an approved design only once.
2. **Route.** Unless already falling back to in-thread work, only an explicit durable workflow request for a new build or eligible unreviewed pushed branch uses **direct-workflow**. Leave existing PRs, deployments and multi-PR coordination with their owner. For several PRs follow [coordination](../skills/full-send/references/multiple.md). Commit and push only to this task's branch. Create one before editing on the default branch. Run the matching playbook up to **Opening a PR**, then **no-comments** before review.
3. **Prove.** Reuse evidence only after matching repository, exact head, target compatibility, requirements, threshold and environment. Recheck gaps. Reproduce bugs before and after, add a focused regression test when practical and uncovered, run repo CI checks and exercise actual UI or runtime changes. Capture **file-pr** evidence. Both modes authorize needed direct tests including devices and screenshots despite ask-first testing conventions. Respect project methods and host approvals. Missing access blocks that check. Preserve work and resume when available.
4. **Review.** Check the target, push this task's branch and finish **review-loop** and verification privately before opening any PR. Open ready with **file-pr**. Never post PR comments, replies or GitHub reviews. For an existing PR follow [correction rules](../skills/review-loop/SKILL.md#1-scope) before publishing any fix.
5. **Check CI.** The owner checks live jobs and head. Use **babysit-pr** only for confirmed failed CI. For pending or incomplete results, quota limits or a watcher wake follow [ci.md](ci.md).
6. **Return to the mode** for merge or handoff. In T3 unwatch before handoff, after delivery or on a blocker. If proof or readiness is blocked, the goal is materially ambiguous, work is obsolete or a step exceeds permission, leave the PR unmerged. Use the harness question tool with the link, blocker and recommended option first. If unavailable, lead the report with the question.

## Target branch

Fetch the actual target before review and delivery. Keep approved commits across unrelated updates. Run `git merge-tree --write-tree HEAD "$target"` against the fetched ref. Test the prospective merge separately when changes may interact. Only a necessary rebase permits a lease-protected force-push to this task's own branch. A durable workflow owns its integration.

## Readiness gate

Require proof and independent approval covering the current head. All repository-required jobs must have run and passed, including those outside branch protection. Missing, pending or incomplete results block delivery. Confirm successful `t3/review` on this head for T3 GitHub builds. Require enforced approvals, no human requests for changes, target compatibility, live mergeability and passing branch rules. Report any remaining blockers privately.
