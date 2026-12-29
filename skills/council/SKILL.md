---
name: council
description: Trigger this if the user says 'council'.
metadata:
  group: Review
  group-order: "7"
---

# Council

Keep review-only requests read-only. State the scope and known issues.

Bring in the configured delegates to help with the user's request, usually for review
or feedback. If the user's instructions name council members, use those.
Otherwise use the models and efforts on the `council` line in
`~/repos/jstack/docs/models.md` (routed by steps 1 and 2 of "Running a seat" in
that file). If that file is missing, use one GPT-6.3 Astra reviewer, two Gemini 4
Neon reviewers, and two Claude Sonnet 5.6 reviewers, all at high effort.

In T3 Code, use `orchestrator_capabilities` to resolve the models, then
`delegate_task` to start one delegate per seat in parallel. Repeated models get
independent delegates. Elsewhere, use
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

For a code review, ask each delegate for a score out of 10.
Count each full review pass as one round.
A fresh review after fixes starts a new round.

Finish PR review rounds on the pushed branch before opening the PR. Report
scores and findings in chat only. Write `no score` for a missing score.
Once the PR opens, council feedback cannot prompt edits. Leave necessary
corrections to the [delivery owner](../review-loop/SKILL.md#1-scope).

For review only, return the findings and unresolved disagreements. Before filing, if the user authorized changes, fix confirmed defects and recheck those claims. Stop when the acceptance criteria hold. Escalate a remaining substantive disagreement with the evidence on each side.
