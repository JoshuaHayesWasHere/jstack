---
name: council
description: Trigger this if the user says 'council'.
metadata:
  group: Review
  group-order: "7"
---

# Council

Keep review-only requests read-only. State the scope and known issues.

Bring in three delegates to help with the user's request, usually for review
or feedback. If the user's instructions name council members, use those.
Otherwise use the models and efforts on the `council` line in
`~/repos/jstack/docs/models.md` (routed by steps 1 and 2 of "Running a seat" in
that file). If that file is missing, use Claude Opus 5.5, Gemini 4 Neon, and
Claude Fable 5.2 at high effort.

In T3 Code, use `orchestrator_capabilities` to resolve the models, then
`delegate_task` to start one delegate per model in parallel. Elsewhere, use
the harness's subagent tools. If a configured provider or named member is
unavailable, report it instead of substituting.

Give each delegate the request and relevant context. For review or feedback,
keep their work read-only. Collect their responses and summarize the useful
findings, disagreements, and recommended next steps.

Do not wait idle. When a result arrives, check its findings against the code
at once and decide what to fix while the other delegates run. Do not edit
files while a delegate still reviews the same checkout. If the user's
instructions mark a delegate as non-blocking, do not wait for it; treat a
late result as feedback and do not record its score.

For code review, include this in each brief:

> Score out of 10. For every blocker or should, give a minimal repro you ran.
> Include a failing test, command with output, or screenshot and the expected result.
> An unsupported claim is a nit at most and cannot lower the score or block approval.

As implementer, rerun each repro before fixing. If it fails to reproduce,
decline it and record the output in the ledger. Keep this ledger of findings and outcomes in the chat report.

Count each full review pass as one round.
A fresh review after fixes starts a new round.

Finish PR review rounds on the pushed branch before opening the PR. Report
scores and findings in chat only. Write `no score` for a missing score.
Once the PR opens, council feedback cannot prompt edits. Leave necessary
corrections to the [delivery owner](../review-loop/SKILL.md#1-scope).

For review only, return the findings and unresolved disagreements. Before filing, if the user authorized changes, fix confirmed defects and recheck those claims. Stop when the acceptance criteria hold. Escalate a remaining substantive disagreement with the evidence on each side.
