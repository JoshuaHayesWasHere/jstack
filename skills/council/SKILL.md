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
that file). If that file is missing, pick three strong models across available
providers at high reasoning effort, for example Claude Opus, GPT Sol, and
Gemini Pro.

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

For a code review, ask each delegate for a score out of 10.
Count each full review pass as one round.
A fresh review after fixes starts a new round.

When authorized to update a pull request, put the results in the PR description.
Put this section before the model and harness line at the end:

```markdown
## Council review

Rounds: 2

| Delegate | Round 1 | Round 2 |
| --- | --- | --- |
| Claude Opus | 7/10 | 9/10 |
| GPT Sol | 8/10 | 10/10 |
| Gemini Pro | 7/10 | 9/10 |
```

If a delegate gives no score, write `no score`. Do not invent one.
Update a PR description only when authorized. Otherwise report here.

For review only, return the findings and unresolved disagreements. If the user authorized changes, fix confirmed defects and recheck those claims. Stop when the acceptance criteria hold. Escalate a remaining substantive disagreement with the evidence on each side.
