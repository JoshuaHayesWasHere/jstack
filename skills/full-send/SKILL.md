---
name: full-send
description: Trigger this if the user says 'full send'.
metadata:
  group: Modes
  group-order: "1"
---

# Full Send

Only explicit user authorization to ship this task permits merging its PRs after the merge gate passes. Keep the user informed of consequential decisions.

Before step 1, read `~/repos/jstack/docs/rules.md` in full. Its rules,
principles, playbooks, and subagent rules apply to every step here. Where it
and this file disagree, this file wins.

## Durable workflow path (T3 Code)

When running inside T3 Code with the `t3` CLI available, prefer handing
standalone unattended code changes to `direct-workflow` (`mode: "ship"`)
instead of keeping a live orchestrator thread awake across `no-comments`,
score-driven `review-loop`, verification, and CI waits. If `t3 workflow start
direct-task` fails (Workflows disabled or `direct-task` not installed on this
machine), fall back cleanly to the in-thread steps below. Also stay in-thread
when outside T3 Code, when the user explicitly wants live in-thread execution,
or when the task is an ops/deploy or multi-PR coordination run that does not
fit `direct-task`.

The user grants you permission to:

- Merge this task's PRs once the merge gate passes. Any other PR you open
  (an out-of-band fix found mid-run) stops at ready for the user.
- Force-push the PR's own branch with `--force-with-lease` after a rebase.
- Use the test methods that Proof needs, without asking first.

## Testing permission

A "full send" request is the permission. If a project file or other
instruction says to ask before a test method, or to leave testing to the
user, this request replaces that rule for this task.

That includes ask-first rules for computer use, browser automation,
simulators and devices, running the app or a dev server, screenshots, and
visual checks. Use the method that gives direct proof. List it in the
report.

Rules about how to test still apply. Follow rules that name the correct
command, fixture, or check. This permission only removes the ask-first or
leave-it-to-the-user step. If a preferred method cannot prove the change,
use a gated method under this permission.

It covers only the tests needed for this task. It does not add permission
for the steps under "Asking the user", such as production changes or data
deletion. It also does not bypass a harness or system approval prompt if
one appears.

## Steps

1. **Pick the playbook.** Restate the goal and the smallest change that meets
   it. Match the task to a full-send playbook in `rules.md` (bug-fix,
   feature, refactoring, perf-issue, hillclimb, visual-parity,
   authoring-a-skill) and copy its steps into your todo list. If the task is
   really an investigation or an open design question, ask with the question
   tool (see "Asking the user") and recommend **prototype** instead of
   building. If you are on the default branch,
   create a branch first.
2. **Finish the change** by running the playbook's steps up to its
   **Opening a PR** step. Fix the case that happened, not every case that
   could. Run **no-comments** on the diff before review.
3. **Prove it.** Get proof for every change you made. See "Proof".
4. **Get feedback.** Check the [target branch](#target-branch) and push. For a contested
   design, run `interrogate`. Finish `review-loop` and verification on the
   pushed branch before opening any PR.
5. **File the PR** with `file-pr`. Explain why it is needed and what it does.
6. **Check CI** on the exact reviewed commit. Use `babysit-pr` only for a
   confirmed CI failure. Keep all feedback in the originating thread. Never
   post PR comments, replies or GitHub reviews.
7. **Merge immediately** when authorized and the merge gate passes. Confirm
   the merge and report its commit.
8. **Report** in your final message: the PR link, the merge commit, your proof,
   each decision you made for the user, and the principles that shaped them.
   Use the playbook's **Reply** shape for the body.

The delivery owner alone handles pending CI. When a durable workflow owns
the PR, let it finish. Otherwise in T3, read the live head and checks first.
If checks are still pending use `watch_pull_request` with the full PR `url`
and `until: "merged"` for an authorized merge or `until: "checks"` for handoff.
Never pass a PR number by itself.
Confirm `watching: true` before ending the turn. If registration fails, correct
the arguments or report the blocker. On a wake, reread the actual jobs and
head. A required-check notification alone cannot establish readiness. Use
`unwatch_pull_request` at handoff, on a blocker, or after delivery. Never wait for optional
review feedback or leave a green PR under passive observation.

Outside T3, use one bounded check notification or background command from
the host. Set its deadline to the repository's CI timeout plus the normal
queue allowance. Reread the head and jobs on completion. If the deadline
expires, name any missing or unfinished jobs in chat and stop. Never start
a second watcher or wait for the PR to merge itself.

If GitHub's GraphQL quota runs out, read the PR, check runs and commit
statuses through REST. Use `repos/<owner>/<repo>/pulls/<number>` for the head,
then `repos/<owner>/<repo>/commits/<sha>/check-runs` and
`repos/<owner>/<repo>/commits/<sha>/status`. Follow pagination. Incomplete
evidence blocks delivery.

## Unattended runs

Full send is unattended by definition. Hold these for the whole run:

- **Define done before the first iteration** as a checkable predicate (repro
  passes, tests green, metric past target, every PR in the program merged).
  Never relax it to declare victory.
- **Each iteration makes the smallest change the evidence justifies**, checks
  it against the predicate, and commits if it advanced. Revert what didn't
  help. "Might help" does not ride along.
- **A plateau is not a stop.** Pivot the approach and push past it. Surface a
  genuine dead end rather than spinning.
- **Mid-run discoveries that serve the goal are yours.** Fix broken skills,
  flaky verifiers, related bugs, and tooling failures yourself, in their own
  PR when they are out of band, then return to the predicate. Those PRs stop
  at ready. They are not this task's PRs.
- **Wait without polling.** Use the single delivery owner for CI. On anything
  else (a long build, a benchmark, a deploy preview), use a background command
  or monitor the harness offers, with a long timer as a fallback.
- **Keep a trail** with **show-me-your-work**: a row per iteration for what
  changed and whether the predicate moved.

For multiple PRs, also follow [coordination and verification](references/multiple.md).

## Proof

Proof is evidence you observed yourself in this session: command output, a
reproduction, a screenshot. Use the most direct proof the change allows:

- Reproduce the original failure, apply the fix, then watch the same
  reproduction pass.
- Run the checks that the repo's CI runs (typecheck, lint, tests).
- Add one focused test that fails without the fix, when the behavior has none
  and the repo has a test setup.
- For UI and runtime behavior, run the app and look at the change. Green mocked
  tests do not prove that the user experience works. Capture the evidence
  `file-pr` asks for at the final head.

When you cannot find a way to prove a change, you do not have full confidence.
Ask the user.

## Target branch

Before review and again at the merge gate, fetch the actual PR target
(the parent for a stack). Compare the two diffs from their merge base.
Run `git merge-tree --write-tree HEAD "$target"` with the fetched ref.
Exit 1 means conflicts. Other errors leave integration unverified.

- Keep the reviewed SHA, approval and passing results when the target
  changes independently. Never refresh a branch just because it is behind.
- Inspect shared files, callers, dependencies, schema and changes to which
  checks run. A clean merge alone cannot prove independence. If the changes
  could interact, run affected checks on the prospective merge in an isolated
  checkout. Keep the head if they pass and all required checks cover the result.
  Missing evidence blocks delivery. A failing check on the target alone
  belongs to its owner.
- Reconcile conflicts, demonstrated incompatibilities or a required base
  update. Review the resulting head and run the checks it requires.
  Never transfer an approval to another commit.

Recheck the live head and target before delivery. If only the target moved,
assess the new changes. A different head needs its own proof and approval.
After two integration updates to the branch, pause before a third. Identify
the competing work and have the delivery owner order it. Continue independent
tasks. Do not weaken a gate to end the race.

For an open PR, use the [review-loop correction procedure](../review-loop/SKILL.md#1-scope)
for a necessary integration update. Keep CI repair in `babysit-pr`.

## Merge gate

Full confidence means all of these are true on the latest commit:

- Your proof covers every change in the diff.
- All repository-required jobs actually ran and passed, including jobs omitted
  from branch protection. Missing, pending or incomplete results block delivery.
- On T3 GitHub builds, explicitly confirm the current head has a successful `t3/review` status. A green CI rollup with no review status is incomplete.
- All enforced approval requirements are met. Report unresolved blockers privately.
- No human review still requests changes.
- The [target branch](#target-branch) check passes, the host reports a
  mergeable PR and all enforced branch rules pass.

Merge with the method the repo uses. Check the allowed methods and recent merged
PRs. If the repo uses a merge queue or auto-merge, stay until GitHub reports the
PR as merged. Merge through branch protection as configured. Never use `--admin`
or other bypasses.

## Asking the user

A question in a normal message goes unseen, and the thread looks done. To ask
the user something, use the harness's question tool so the thread shows that
it is waiting: `AskUserQuestion` in Claude Code, `request_user_input` in Codex,
`ask_question` in Antigravity, or the question tool your harness has. Put all the context in the question:
the PR link, what blocks you, and the options with your recommendation first.

Ask only when you cannot continue alone:

- You cannot prove the change.
- The merge gate cannot pass, and you cannot fix that yourself.
- The next step is outside the grant above: deleting data, touching production,
  changing things outside the repo, closing a PR, or force-pushing any other
  branch.
- The goal is ambiguous in a way that changes the result.
- Another PR makes this one obsolete.

Decide everything else yourself with sensible defaults, and list those decisions
in the report.

If no question tool is available, or the tool returns no answer, take the safe
path: leave the PR open and unmerged, and start your final message with the
question.
