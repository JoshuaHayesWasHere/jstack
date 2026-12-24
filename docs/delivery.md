# Shared delivery steps

The active mode controls merging. The owner runs checks and retries in this thread. Never start a verification thread or workflow, except the integration worker in a **project-lead** run. When the user started one, [its rules](#project-lead-runs) replace any step here or in another skill that conflicts. Start at the first unfinished step.

1. **Locate the work.** Check the checkout, diff, branch, owner, remote head, PR and evidence. Coordinators pass the mode to one owner. Continue active or paused runs with that owner. Reconcile interrupted workers and late pushes before retrying. Preserve unrelated work. Keep local changes and settled decisions. For an old PR use **modernize** to check continued relevance before updating. For an explicit transfer apply **takeover** once before resuming. Existing approved work goes straight to remaining gates. Implement an approved design only once.
2. **Route.** Leave existing PRs, deployments and multi-PR coordination with their owner. For several PRs follow [coordination](../skills/full-send/references/multiple.md). Commit and push only to this task's branch. Create one before editing on the default branch. Run the matching playbook up to **Opening a PR**, then **no-comments** before review.
3. **Prove.** Reuse evidence only after matching repository, exact head, target compatibility, requirements, threshold and environment. Recheck gaps. Reproduce bugs before and after, add a focused regression test when practical and uncovered, run repo CI checks and exercise actual UI or runtime changes. Capture **file-pr** evidence. Both modes authorize needed direct tests including devices and screenshots despite ask-first testing conventions. Testing permission excludes production writes and unrelated changes outside the checkout. Respect project methods and host approvals. Missing access blocks that check. Preserve work and resume when available.
4. **Review.** Check the target. For an existing PR follow [correction rules](../skills/review-loop/SKILL.md#1-scope) before any push. For a new PR push this task's branch, finish **review-loop** and verification privately, then open ready with **file-pr**. Never post PR comments, replies or GitHub reviews.
5. **Check CI.** The owner checks live jobs and head. Use **babysit-pr** only for confirmed failed CI. For pending or incomplete results, quota limits or a watcher wake follow [ci.md](ci.md).
6. **Return to the mode** for merge or handoff. In T3 unwatch before handoff, after delivery or on a blocker. If proof or readiness is blocked, the goal is materially ambiguous, work is obsolete or a step exceeds permission, leave the PR unmerged. Use the harness question tool with the link, blocker and recommended option first. If unavailable, lead the report with the question.

## Target branch

Fetch the actual target before review and delivery. Keep approved commits across unrelated updates. Run `git merge-tree --write-tree HEAD "$target"` against the fetched ref. Test the prospective merge separately when changes may interact. Only a necessary rebase permits a lease-protected force-push to this task's own branch.

## Readiness gate

Require proof and independent approval covering the current head. All repository-required jobs must have run and passed, including those outside branch protection. Missing, pending or incomplete results block delivery. Confirm successful `t3/review` on this head for T3 GitHub builds. Require enforced approvals, no human requests for changes, target compatibility, live mergeability and passing branch rules. Report any remaining blockers privately.

## Project-lead runs

These apply in a run the user started by typing `/project-lead`, or `$project-lead` in Codex. A brief that names a lead's thread ID and grants you a branch makes you a builder in that run. They never loosen the readiness gate.

- **Lead.** It is the active mode and delivery owner for its own PRs, including their independent review and CI. It may merge only this run's PRs. It reports a blocker in its thread and carries on with other work instead of waiting on the question tool.
- **Builder.** It runs in a top-level thread and owns its PR under **full-stop**, including pending CI and failed jobs. The lead's thread is its parent. Send the lead anything a step says to ask, report or escalate to the user, the parent or the originating thread. Never use the question tool.
- **Failed rounds.** Count each attempted fix to the open PR that fails local verification, review, its CI job or the lead's recheck. CI repair attempts use this same count. Private review rounds before the PR opens and reruns of a transient failure do not count. After two, stop and send the lead each attempt's diff, its result and why it failed.
- **Replacement.** The lead's brief is the explicit transfer and includes the report on every earlier attempt. Continue on the same branch and PR. After two failed rounds the replacement gets two of its own, and it is the fresh worker that tests the failed premise. One that replaces an owner that stopped earlier continues its count. Before changing code, test why the earlier attempts failed. Never repeat one. If the report is missing, first recover the attempts from the branch and the previous builder's thread.
- **After a merge.** The lead checks default-branch CI before its next merge, on every wake and before finishing. The integration worker uses the `swarm workers` seat and only reports. Builders do not wait for it. The lead assigns any failure as new work and merges nothing that depends on the broken part until it is fixed.
- **Pause and resume.** Use the **pause-safely** and **session-pickup** playbooks. The lead also tells its builders to pause or resume.
