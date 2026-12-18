---
name: arena
description: Compare independent candidates on the same task when the user requests an arena.
disable-model-invocation: true
metadata:
  group: Hypothesize
  group-order: "5"
---

# Arena

For instruction comparisons follow `~/repos/jstack/playbooks/eval.md`. Hold the model, effort, inputs and tools fixed. Randomize anonymous labels and blind the judge to candidate identity.

## Phase A: Frame

Give candidates the same task and grounding. Vary only the factor under study.

1. State the artifact each candidate is producing.
2. Derive the rubric, 3-6 concrete gradeable criteria for what success looks like on *this* task. It is the picker's tool in Phase D. Candidates only see the task.
3. For instruction trials repeat one model at the same effort in every condition. Otherwise pick the runners from the `arena runners` line in `~/repos/jstack/docs/models.md`. Run each seat as "Running a seat" in that file says, with the same brief and separate outputs. Spawn more for multiple design directions, and repeat one model when the work is generation-bound, not judgment-sensitive. Pick each subagent's reasoning level per `~/repos/jstack/docs/subagents.md`.
4. Give each candidate its own output location (a git worktree where possible, otherwise an isolated project directory with a neutral name), per the **separate-before-serializing-shared-state** principle skill.

## Phase B: Fan out

Start independent runners in parallel with the task, common inputs and separate outputs. Keep any rationale separate from the artifact. For blinded trials send only the natural request and its assigned materials.

Report dropouts. Compare only when at least two runners produced artifacts.

## Phase C: Cross-judge

Use deterministic checks first. Skip the judge when those checks settle the decision. For subjective criteria, after all Phase B candidates finish, spawn one readonly judge from the `arena cross-judge pool` line in `~/repos/jstack/docs/models.md`, run as in Phase A step 3. The judge is never from the parent's vendor, and Fable counts as Claude for that check, so use the first entry from another vendor. An `inherit-parent` entry never judges. If you cannot establish independence, report that gap and omit the judge. If no judge is available, disclose it. Withhold rationales, identities and branch metadata. The judge scores each anonymized artifact on each rubric criterion and recommends a base.

## Phase D: Pick a base

Read every candidate end to end before picking. Score each against the rubric criterion by criterion, not on holistic feel, and compare with the cross-judge when Phase C ran one. Resolve disagreements against the artifacts. Reveal rationales only after blind scoring.

Pick the base a future maintainer can extend most easily without breaking invariants. When two feel tied, prefer the cleaner boundary or smaller API, per subtract-before-you-add.

## Phase E: Combine only proven improvements

Report ties. Keep the simpler candidate when evidence cannot separate them. Import a change only if it improves a named criterion and passes the same checks.

## Phase F: Verify

Verify the result against the original criteria and the user's task. Resolve failures before recommending it.

## Outputs

One synthesized artifact, with a short synthesis note alongside naming the base and why, the cross-judge's verdict or that Phase C skipped the judge, any changes taken from other candidates, what was rejected and why, any convergence or dropouts, and the verification result.
