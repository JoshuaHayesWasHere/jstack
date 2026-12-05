---
name: review-loop
description: Use when the user asks for a "review loop", "<model> loop", or "<model> loop review" (such as "neon loop", "sol loop", "opus loop", "fable loop", or "sol loop review"). Defaults to Neon. Do not trigger on generic mentions of loops (for loop, event loop, feedback loop, /loop) or ordinary review requests that do not ask for a review loop or name a model loop.
metadata:
  group: Review
  group-order: "7"
---

# review-loop

This is a workflow for making your code changes more correct before (or
sometimes after) filing a pull request. tl;dr - use a second model (Gemini 4
Neon by default, whichever model the user names in `<model> loop` or
`<model> loop review`, or the `review-loop reviewer` seat in `docs/models.md`)
to review your code in a loop.

Make the most minimal possible changes to appease the reviewer. Be careful
of scope creep and don't be scared to push back.

## Stopping rule and baseline score

Do not cap the loop at 3 rounds. Convergence is driven by the reviewer's
1-10 score, verdict, and finding ledger:

- **10/10 (`APPROVE`)**: 0 blockers, 0 shoulds, 0 actionable in-scope issues
  left. Smallest clean change, solid tests and proof, matches intent and repo
  rules. Nits outside the intent (other paths, rare cases, small perf, extra
  compat, or subjective style preferences) do not withhold 10/10.
- **9/10 (`APPROVE`)**: 0 blockers, 0 shoulds, only concrete in-scope polish
  nits remain.
- **7-8/10 (`CHANGES`)**: 0 blockers, 1+ `should` findings (a real bug callers
  will hit, missing test for intended behavior, or convention mismatch).
- **1-6/10 (`CHANGES`)**: 1+ `blocker` findings (intended case wrong, broken
  build or tests, data loss, security or auth bug, or regression).

Target score defaults to **10/10** unless the user names a lower bar (such as
`9/10` or `8/10`).

- Round 1 is full. Later rounds check only changed code and open findings.
- Keep looping while the score rises or open findings drop, until `VERDICT:
  APPROVE`, `SCORE >= target`, `blockers == 0`, and `shoulds == 0`.
- Stop and escalate to the user on a genuine deadlock: the same finding ID
  stays disputed across two replies, two consecutive rounds make no score or
  finding progress, or a safety ceiling of 10 rounds is reached. A ceiling is
  never approval.
- One reviewer only. The reviewer must not start subagents or reviewers.
- Keep a ledger: id, severity, score history, outcome, usage if returned.
  Never guess it.

## 1. Scope

Run `git status --short`. Do not stash, discard, or include unrelated
changes. Limit review to the change paths if they separate cleanly.
Otherwise stop and ask.

Find the base after `git fetch origin`:

- PR: `gh pr view <n> --json baseRefName,headRefOid`. Check out the branch
  only if clean. Confirm `HEAD` is the PR head, or ahead only by this
  change. Base: `git merge-base HEAD origin/<baseRefName>`.
- Local: `git merge-base HEAD origin/<default-branch>`. No remote: a base
  the user names, or `HEAD` for uncommitted changes only.

The change is base to working tree in those paths, with untracked files.
Use one diff command all rounds. State intent and out-of-scope in 1-2
sentences. Run covering checks. Do not send code this change breaks. Note
missing or pre-failing checks in the brief.

## 2. Start reviewer

Resolve the reviewer seat in this order:

1. A model, family, or version the user named for this run (including the
   prefix of `<model> loop` or `<model> loop review`, such as `neon loop`,
   `sol loop`, `sol loop review`, `opus loop`, `fable loop`, or `carbon loop`).
   Call `orchestrator_capabilities` in T3 (or match the harness's provider) to
   pick the latest model in that family. Use the effort from the `review-loop
   reviewer` seat (default `high`) unless the user named an effort, respecting
   any model cap in `~/repos/jstack/docs/models.md`.
2. Otherwise, use the `review-loop reviewer` line in
   `~/repos/jstack/docs/models.md` (routed by steps 1 and 2 of "Running a
   seat" in that file).
3. If that line is missing, call `orchestrator_capabilities` in T3 and pick
   the latest Gemini 4 Neon at `high`.

Do not hardcode an ID. Record provider, model, and effort only if exposed.
In T3, use `delegate_task` every round (`role: "review"`, `mode: "async"`)
unless "Running a seat" runs that exact model and effort natively. Save
`taskId`. New `clientRequestId` per round. `childThreadId` is storage, not the next target.
Do not use `t3_thread_send`, `create_threads`, or `t3_thread_launch` for review.

If T3 tools are not listed, try one direct capability call. Outside T3, use
a native subagent for the configured reviewer and keep its ID. In Claude Code,
use a custom subagent only if it is set up to run that reviewer. If no route
runs the configured reviewer, report the blocker. Do not substitute a model.

Do not edit scoped files while review runs. Wait for the notice. Do not
poll or start a second reviewer. Timeout, error, or no reply is not
approval. On failure, cancel, verify stop, restart with the ledger.

Round 1 brief (T3 children get no history):

```
Review only. Do not edit, commit, push, comment on PRs, or start subagents.
Repo: <abs path> Base: <sha> Intent: <intent> Out of scope: <scope> Checks: <results>
See: git diff <base> [-- <paths>]; git status --short (read untracked).
Read surrounding code. Find bugs, broken callers, mismatch with intent.
Skip style unless it hides a bug. Hold to the smallest change. Flag code,
tests, or guards the intent does not need. Other paths, rare cases, small
perf, extra compat: nits.
blocker = intended case wrong. should = real bug callers will hit, in intent. nit = rest.
Score 1-10: 10 = APPROVE with 0 blockers, 0 shoulds, 0 actionable in-scope issues (nits outside intent such as other paths, rare cases, small perf, extra compat, or style preference do not withhold 10). 9 = APPROVE with concrete in-scope polish only. 7-8 = CHANGES with shoulds. 1-6 = CHANGES with blockers.
Reply:
VERDICT: APPROVE or CHANGES
SCORE: <1-10>/10
S1 [blocker|should|nit] <file>:<line> <claim>. Fix: <suggestion> (stable ids)
```

## 3. Answer findings

Check each finding and severity yourself. Another path, rare case, or
small cost is a nit, whatever label it came with.

- Agree: smallest fix. Prefer delete or narrow over new lock, cache,
  helper, or option. Fix the case that happened. Add one focused test
  that fails without the fix, if intent needs it. Fix concrete in-scope nits
  when needed to reach the target score without scope creep.
- Disagree: say why, with evidence (file:line, test, output).
- Out of scope: decline in one line. List as follow-up.

Update the ledger. Re-run checks and `git diff --shortstat <base>`. If
review grew the diff, cut first. Do not agree just to end the loop.

## 4. Next round

Start one whenever `VERDICT` is not `APPROVE`, `SCORE < target`, a blocker or
should is open, behavior code changed, or approval does not cover the current
behavior diff (unless deadlocked per the stopping rule above). Use a fresh
`delegate_task` in T3, or follow up the saved native ID. Send the round 1 brief,
the ledger (`fixed:` / `disagree:` / `declined:` + evidence), the same base
diff, and the change since last round. Tell the reviewer: open ids and changed code only.
Mark each old id `resolved` or `still open: <reason>`.

## 5. Stop and ship

Agreed: `VERDICT: APPROVE` and `SCORE >= target` (default 10/10) on the current
behavior diff, no blocker or should open, no concern of your own. Stuck: an item
stays disputed after two replies, two consecutive rounds make no progress, or
the 10-round safety ceiling is reached. Show both sides and the score trajectory
in 2-3 lines each. The user decides. Reaching a ceiling is not approval.

Do not push during the loop unless running inside a durable workflow that
reviews the PR branch. Push after agreement only if the user asked to push,
ship, or update the PR. If you push to a PR, add the review-loop line (with
score progression) from the footer in `file-pr`.

Report: rounds, model, score trajectory, what the reviewer changed, diff size
before/after, fixed and declined findings with reasons, usage if exposed (else
say not), pushed or not.
