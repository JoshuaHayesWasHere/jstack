---
name: review-loop
description: Run a scored review for "review loop" or a named model loop such as "neon loop review". Exclude ordinary reviews and programming loops.
metadata:
  group: Review
  group-order: "7"
---

# review-loop

Use one independent reviewer. Fix verified issues within scope and challenge unsupported findings.

## Stopping rule and baseline score

Use the scoring rubric in the reviewer brief below.

Target score defaults to **9/10**. Require **10/10** only when requested. Both require `APPROVE`, zero blockers and zero shoulds. Record the reviewed revision before dispatch. For uncommitted work use a digest of the complete scoped diff including new files.

- Round 1 is full. Later rounds check only changed code and open findings.
- Recheck the approval gate in step 5 after each round.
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

Before filing, push the scoped changes before each round. Once open, leave
corrections to the delivery owner. Only a confirmed CI failure, conflict,
reproduced incompatibility or required base update qualifies. Being behind
alone never qualifies.

For an approved PR, verify the correction locally against the approved head.
Have a fresh independent reviewer check the correction and evidence once, before pushing.
Require approval of the full new SHA at the original threshold. Recheck the
live head and need for the fix. Push only the approved commit, guarding against
concurrent writes. In T3, run `record-t3` after pushing and recheck required CI.

After `git fetch origin`, use `git merge-base HEAD origin/<base-branch>`
(default branch unless stacked). Without a remote use a base the user names,
or `HEAD` for uncommitted changes only.

For initial publication, review the pushed head against the base. For local review include working
tree changes and untracked files in scope.
Use the full base diff for round one and the delta for rechecks. State intent and out-of-scope in 1-2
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
   the caps in `~/repos/jstack/docs/models.md` and any lower provider limit.
2. Otherwise, use the `review-loop reviewer` line in
   `~/repos/jstack/docs/models.md` (routed by steps 1 and 2 of "Running a
   seat" in that file).
3. If that line is missing, call `orchestrator_capabilities` in T3 and pick
   Claude Opus 5.5 at `high`.

Do not hardcode an ID. Record provider, model, and effort only if exposed.
A workflow reviewer evaluates only its assigned revision and returns the verdict
to the engine. Never dispatch from inside that review.
In interactive T3, use `delegate_task` every round (`role: "review"`, `mode: "async"`)
unless "Running a seat" runs that exact model and effort natively. Save
`taskId`. New `clientRequestId` per round. `childThreadId` is storage, not the next target.
Do not use `t3_thread_send`, `create_threads`, or `t3_thread_launch` for review.

If T3 tools are not listed, try one direct capability call. Outside T3, use
a native subagent for the configured reviewer and keep its ID. In Claude Code,
use a custom subagent only if it is set up to run that reviewer. If no route
runs the configured reviewer, report the blocker. Do not substitute a model.

Do not edit scoped files while review runs. Wait for the notice. Do not
poll or start a second reviewer. Timeout, error, or no reply is not
approval. On access or transport failure, preserve the ledger and head. Resume only
after restoring access and confirming the prior worker stopped. A missing verdict
has no score and never starts a code fix.

Round 1 brief (T3 children get no history):

```
Review only. Do not edit, commit, push, comment on PRs, or start subagents.
Repo: <abs path> Base: <sha> Intent: <intent> Out of scope: <scope> Checks: <results>
See: git diff <base> <pushed-head> [-- <paths>]. For local review omit the head and read untracked files.
Read surrounding code. Find bugs, broken callers, mismatch with intent.
Skip style unless it hides a bug. Hold to the smallest change. Flag code,
tests, or guards the intent does not need. Other paths, rare cases, small
perf, extra compat: nits.
blocker = intended case wrong. should = real bug callers will hit, in intent. nit = rest.
Score 1-10: 10 = APPROVE with 0 blockers, 0 shoulds, 0 actionable in-scope issues (nits outside intent such as other paths, rare cases, small perf, extra compat, or style preference do not withhold 10). 9 = APPROVE with concrete in-scope polish only. 7-8 = CHANGES with shoulds. 1-6 = CHANGES with blockers.
Reply:
VERDICT: APPROVE or CHANGES
SCORE: <1-10>/10
For T3 GitHub PR review, also give one plain line with the full reviewed commit and numeric counts, replacing all placeholders.
JSTACK_REVIEW <sha> <verdict> <score> <blockers> <shoulds>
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

For prepublication review, start a round whenever `VERDICT` is not `APPROVE`, `SCORE < target`, a blocker or
should is open, behavior code changed, or approval does not cover the current
behavior diff (unless deadlocked per the stopping rule above). Use a fresh
`delegate_task` in T3, or use a fresh native reviewer when the harness requires it.

Keep the round 1 read-only rules, absolute repo path, severity definitions,
score rubric and reply format, including the JSTACK_REVIEW line for T3 GitHub.
Give the intent in one sentence, prior and current heads, changed code and
open IDs with responses and evidence. For an unchanged dispute, review only
the disputed IDs. Skip the original transcript and full base diff.
Mark each old id `resolved` or `still open: <reason>`.

## 5. Stop and ship

Run this skill's `scripts/approve REVIEWED CURRENT VERDICT SCORE BLOCKERS SHOULDS [TARGET]` with the reviewed and current revision IDs, numeric score and open counts. Exit 0 clears the review gate only. Exit 1 requires another round or escalation. Exit 2 means invalid input. Resolve any contradictory verdict or remaining concern before shipping.

Escalate when an item
stays disputed after two replies, two consecutive rounds make no progress, or
the 10-round safety ceiling is reached. Show both sides and the score trajectory
in 2-3 lines each. The user decides. Reaching a ceiling is not approval.

Finish private review and verification before opening any PR. Never post PR
comments, replies or GitHub reviews. For a CI correction, review only the
local fix against the failed SHA before publishing it to the same PR.
Confirm approval covers the pushed head before filing. Explain
what each review fix changed and why in its commit message. Keep the ledger
and report in chat. For local-only review, leave the change unpushed.

Report: rounds, model, score trajectory, what the reviewer changed, diff size
before/after, fixed and declined findings with reasons, usage if exposed (else
say not), pushed or not.

For in-thread GitHub publication in T3, run this skill's
`scripts/record-t3 OWNER/REPO BRANCH REVIEW_THREAD [TARGET]` from the reviewed
checkout after verification. Supply the independent delegate's child thread ID.
It checks the final review message and pushed commit before posting
`t3/review`. A missing or stale approval blocks publication. Never post an
approval by hand. In a durable build the workflow owns status publication.
