---
name: review-loop
description: Run a review loop until approval for "review loop" or a named model loop such as "neon loop review". Exclude ordinary reviews and programming loops.
metadata:
  group: Review
  group-order: "7"
---

# review-loop

Approval is `VERDICT: APPROVE` with zero verified blockers and zero verified shoulds on the current revision. Nits and optional polish never block it. Keep a ledger of IDs, severity, evidence, outcomes, open blockers and shoulds per round, and reported usage.

## 1. Scope

Inspect `git status --short`. Exclude unrelated changes without stashing or discarding them. Ask on inseparable overlap. Fetch the intended base and use its merge base with HEAD. Without a remote use the user's base or HEAD for uncommitted work only. Include scoped untracked files and digest the complete local diff for local review. Keep local-only work unpushed.

For initial publication push before each round. Run covering checks, fix regressions and disclose missing or pre-existing failures. Record the exact revision before dispatch.

For an open PR only the delivery owner may correct confirmed CI failures, conflicts, reproduced incompatibility, required base updates or blocking findings returned by its **project-lead**. Being behind alone never qualifies. Verify the local delta against the approved head. Have a fresh independent reviewer check that delta and proof once, before pushing. Require approval of the full new SHA. Recheck necessity and remote head, guard against concurrent writes and publish only that commit. Renew review status and CI.

### Docs-only PRs

When delivering a PR whose every changed line is documentation for people, such as a README, a guide or a wiki page, run one review round. Ask only whether the text is true, matches the code and has working links. Leave nits. Run another round only when the current head lacks a valid approval, and limit it to disputes and what changed. A review the user asks for by name takes the full loop. Instructions agents follow (skills, playbooks, the docs they read, AGENTS.md and CLAUDE.md), code, configuration and generated files take the full loop.

## 2. Start reviewer

Use one fresh read-only reviewer per round. Follow `~/repos/jstack/docs/models.md` for routing and effort. An explicit model or named loop overrides the reviewer seat. Resolve the latest matching family through capabilities unless a version was specified. Default to the review-loop reviewer seat, then GPT-6.3 Astra high if missing. Never silently substitute.

For T3 GitHub publication the owner starts a fresh `delegate_task` with role review and a unique request ID every round. Title it `Review <change> · round N`. The status check needs its child thread. For other T3 reviews use native routing when eligible. Save task and child IDs before waiting. After interruption reconcile the child, revision, scope, base and model before continuing. Never count a missing result as a round. Elsewhere use a supported native reviewer. Never nest reviews, edit during review or poll. On transport failure confirm the prior worker stopped before retrying. Missing verdicts grant no approval and trigger no code changes.

For T3 point to this rubric by path with the repo, intent, diff range, checks and open findings. Require the plain `VERDICT` and `JSTACK_REVIEW` lines below on every publication round. Reject conflicting fields or unresolved blockers and shoulds. Use this brief where the reviewer cannot open the file.

```
Review only. Do not edit, commit, push, comment on PRs, or start subagents.
Repo: <abs path> Base: <sha> Intent: <intent> Out of scope: <scope> Checks: <results>
See: git diff <base> <pushed-head> [-- <paths>]. For local review omit the head and read untracked files.
Read surrounding code. Find bugs, broken callers, mismatch with intent.
Skip style unless it hides a bug. Hold to the smallest change. Flag code,
tests, or guards the intent does not need. Grade by reachable impact. A rare race that loses user data is still a defect.
Give the triggering input and consequence. Treat speculative polish as a nit.
blocker = intended case wrong. should = real bug callers will hit, in intent. nit = rest.
APPROVE = 0 blockers and 0 shoulds, even with nits. CHANGES = any blocker or should.
Reply:
VERDICT: APPROVE or CHANGES
For T3 GitHub PR review, also give one plain line with the full reviewed commit and numeric counts, replacing all placeholders.
JSTACK_REVIEW <sha> <verdict> <blockers> <shoulds>
S1 [blocker|should|nit] <file>:<line> <claim>. Fix: <suggestion> (stable ids)
```

The scripts still accept older replies with a `SCORE: <n>/10` line and `<score>` before the counts in `JSTACK_REVIEW`. The score changes nothing. If a caller's own result format requires a score, give 9 for APPROVE, 7 for CHANGES with only shoulds and 5 for CHANGES with a blocker.

## 3. Answer findings

Verify severity and claims yourself. Fix real issues minimally, prove the correction and explain each review fix in its commit. Dispute unsupported findings with evidence. Decline unrelated scope. Recheck tests and `git diff --shortstat <base>`. If review is expanding scope, trim first and escalate material growth before continuing.

## 4. Next round

Run this skill's `scripts/approve REVIEWED CURRENT VERDICT BLOCKERS SHOULDS` after every round. Exit 0 clears only review. Exit 2 means invalid input. On exit 1, contradictory evidence or changed behavior, resolve gaps and recheck. Escalate a rejected open-PR correction without pushing.

For prepublication rechecks give the original rules, rubric and JSTACK_REVIEW format, intent, previous and current revisions, changed code and open IDs with responses. Review only deltas and disputes. Mark each ID resolved or still open with evidence. Stop for a dispute lasting two replies, three rounds in a row without progress, or ten rounds total. A round makes progress when it resolves a finding or leaves fewer verified blockers or shoulds open. Present both sides to the user. Limits never confer approval.

## 5. Stop and ship

Finish private review and proof before filing. Never post PR feedback or GitHub reviews. Report model, rounds, open blockers and shoulds per round, diff growth, fixes, declined findings, usage if available and push state in chat.

For in-thread GitHub publication in T3, run this skill's
`scripts/record-t3 OWNER/REPO BRANCH REVIEW_THREAD` from the reviewed
checkout after verification. Supply the independent delegate's child thread ID.
It checks the final review message and pushed commit before posting
`t3/review`. A missing or stale approval blocks publication. Never post an
approval by hand.
