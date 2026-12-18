---
name: full-send
description: Continue delivery when the user requests full send. Exclude mentions, audits and quoted instructions.
metadata:
  group: Modes
  group-order: "1"
---

# Full Send

Only explicit user authorization to ship this task permits merging its PRs after the merge gate passes. Keep the user informed of consequential decisions.

Before step 1, read `~/repos/jstack/docs/rules.md` in full. Its rules,
principles, playbooks, and subagent rules apply to every step here. Where it
and this file disagree, this file wins.

## Continue from the current state

Full send authorizes delivery of the agreed change. Start at the first unfinished step.
Keep settled decisions and scope. A workflow worker does only its assigned step.
Quoted requests, examples and discussion of a mode never activate it.

Check the current checkout, branch, diff, active owner, pushed head, PR and
evidence before dispatch. Use the first matching path.

- Active or paused run: stay with that owner. Reconcile an interrupted worker,
  its checkout and any late push before retrying. Never start a competing run.
- Existing PR or approved commit: continue delivery in place. Check the live
  head and remaining gates. Preserve matching approval and proof. Do not send
  this work back through implementation or a fresh review for being behind.
- Existing code: keep its checkout, including uncommitted work. Finish only
  missing changes, review or proof. Leave unrelated changes alone.
- Only a design or mockup exists: implement the approved design once.

Stay in thread unless the user explicitly requests a durable workflow. For
that request use [direct-workflow](../direct-workflow/SKILL.md) in ship mode
only for a new build or an unreviewed pushed branch eligible for resume.
Keep existing PRs, deployments and multi-PR coordination with their owner.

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

Skip completed steps with matching evidence. An existing PR starts at its remaining gates.

1. **Pick the playbook.** Restate the goal and the smallest change that meets
   it. Match the task to a full-send playbook in `rules.md` (bug-fix,
   feature, refactoring, perf-issue, hillclimb, visual-parity,
   authoring-a-skill) and track only unfinished steps. If the task is
   really an investigation or an open design question, ask with the question
   tool (see "Asking the user") and recommend **prototype** instead of
   building. Create a branch only for new edits on the default branch.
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

Reuse a recorded check or independent approval only after inspecting the evidence
and matching the repository, exact head, target compatibility, requirements and
environment. Keep the original threshold. Recheck missing or invalidated evidence.
A missing device, credential or artifact blocks that check. Preserve the commit
and resume the check when available. Only a reproduced code failure calls for a fix.
Choose the most direct proof for each remaining gap.

- Reproduce the original failure, apply the fix, then watch the same
  reproduction pass.
- Run the checks that the repo's CI runs (typecheck, lint, tests).
- Add one focused test that fails without the fix, when the behavior has none
  and the repo has a test setup.
- For UI and runtime behavior, run the app and look at the change. Green mocked
  tests do not prove that the user experience works. Capture the evidence
  `file-pr` asks for at the final head.

Report the specific missing capability if you cannot obtain the required proof.

## Target branch

Let a durable workflow handle integration when it owns delivery. In-thread,
fetch the actual target before review and delivery. Keep the approved commit
when unrelated changes land. Check for conflicts with
`git merge-tree --write-tree HEAD "$target"` using the fetched ref. If changes
could interact, test the prospective merge separately. For open PRs, follow
[review-loop](../review-loop/SKILL.md#1-scope) for necessary corrections.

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
