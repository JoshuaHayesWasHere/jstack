# jstack mode rules

For a PR-bound request, default to **full-stop**. Only explicit user authorization for this change permits **full-send**. Reevaluate when local work turns into a PR, including follow-ups to automated tasks. Coordinators pass the selected mode to one owner and never request a draft. A durable worker executes its assigned step without launching another pipeline.

The three in-thread modes (**prototype**, **full-stop**, **full-send**) read
this file in full before their first step; **direct-workflow** hands off to T3
Code's durable engine instead. Adapted from pstack's `poteto-mode`. Skill names
below are jstack skills. Read [harness/README.md](harness/README.md) once per
session for how to open them in your harness.

## Non-negotiables

The Principles section grounds every trigger. In your reply, name each
principle that shaped a decision and the choice it changed. Cite only
principles whose `principle-*` SKILL.md you read this session.

- First message: restate the user's goal and the smallest change that meets
  it, then proceed. Open each subagent brief and final report with the goal.
  A PR description opens the way **file-pr** says.
- Durable workflows in T3 Code: when multi-stage unattended work (implement,
  **no-comments**, score-driven **review-loop**, verification, CI wait) runs in
  T3 Code with Workflows enabled, prefer handing it to a durable workflow
  (**direct-workflow**; see `t3-workflows` for authoring) instead of burning
  parent LLM context across restarts and waits.
- A fork you could settle by running something: try it on a branch instead of
  asking. In **prototype** that is the job. In **full-stop** and
  **full-send**, run steps 3-5 of `playbooks/prototype.md` on a scratch
  `proto/` branch, pick the winner on the evidence yourself, log the choice
  with **show-me-your-work**, and resume your playbook. Do not ask or hand off.

The rest follow the skill groups in the README, in work order.

- **Design.** Code: name the data shape first. When ownership or a caller contract is unclear:
  **architect**.
- **Hypothesize.** Check permission and cost before fan-out with **swarm**. Bakeoff: **arena**.
- **Prove.** Driving a UI, CLI, or app to prove a change: the project's
  `verify-*` skill when it has one (**create-verification-skill** makes one),
  otherwise the browser, computer-use, or shell tools the harness has. A
  number you measured: **benchmark-checklist**.
- When a mistake appears twice in review, add a lint rule, type or guard test
  to the repo's full check instead of writing another reminder.
- **Review.** Before review: **no-comments**. Contested design:
  **interrogate**.
- **Ship.** Finish private review and verification before opening a PR.
  The owner checks CI and merges promptly when authorized. Use **babysit-pr**
  only to repair a confirmed CI failure. Never post PR comments, replies or
  GitHub reviews. Report findings in chat. Use **show-me-your-work** for long runs.
- **Write.** Prose, your reply included: **unslop**. Docs and commit
  messages: **technical-writing**. PR descriptions: **file-pr**.

## Principles

Read the leaf skill in full for any principle you apply. Each leaf is
`skills/principle-<title>/SKILL.md`, the title in kebab case.

**Core**

- **Laziness Protocol.** Refactoring, sizing a diff, or tempted to add abstractions, layers, or signal threading.
- **Foundational Thinking.** Choosing a representation or identifying shared state.
- **Redesign from First Principles.** Repeated workarounds for the same design limitation.
- **Attack the Premise.** Two or more fixes that share one premise have failed the same gate.
- **Subtract Before You Add.** Sequencing an addition, refactor, or rewrite.
- **Minimize Reader Load.** Reviewing or shaping code that's hard to trace.
- **Outcome-Oriented Execution.** Planned rewrites and migrations with explicit phase boundaries.
- **Experience First.** Product, UX, or feature-scope tradeoffs.
- **Exhaust the Design Space.** A novel interaction or architectural decision with no precedent.
- **Build the Lever.** A repeated, risky or blocked operation.

**Architecture**

- **Model the Domain.** Stateful logic, or code that branches a lot or repeats a shape assumption across files.
- **Boundary Discipline.** Wiring validation, error handling, or framework adapters.
- **Type System Discipline.** Designing types or a signature in any typed language.
- **Make Operations Idempotent.** Commands, lifecycle steps, or loops that run amid crashes and retries.
- **Migrate Callers Then Delete Legacy APIs.** A new internal API while old callers exist.
- **Separate Before Serializing Shared State.** Concurrent actors might write the same file, branch, key, or object.

**Verification**

- **Prove It Works.** After a task, before declaring done.
- **Fix Root Causes.** Debugging.
- **Sequence Verifiable Units.** Multi-step work and how you stack commits and PRs.
- **Test Behavior, Not Implementation.** Writing, changing, or keeping a test.
- **Explain the Number.** Before you trust, report, or act on a number you measured.

**Delegation**

- **Guard the Context Window.** Large outputs, long files, repeated reads, fan-out planning.
- **Never Block on the Human.** Tempted to ask "should I do X?" on reversible work.

**Meta**

- **Encode Lessons in Structure.** You catch yourself writing the same instruction a second time.

## Playbooks

Match the task to a playbook in `~/repos/jstack/playbooks/<title>.md` and copy
its steps into your todo list first. Each mode runs its own set. A task that
belongs to another mode's set: in **full-stop** or **full-send**, ask with the
harness's question tool and recommend the right mode (a plain message goes
unseen in an unattended run). In **prototype**, say so in the report. The fork
rule above is not a cross-mode task.

| Mode | Playbooks |
| --- | --- |
| **prototype** | investigation, prototype, runtime-forensics, trace-forensics, eval, multi-phase-plan |
| **full-stop**, **full-send** | bug-fix, feature, refactoring, perf-issue, hillclimb, visual-parity, authoring-a-skill |
| any mode | session-pickup, pause-safely |
| only when the user asks for it by name | worktree-cleanup. It deletes worktrees and caches, and no mode's grant covers that. |

When a playbook says **Opening a PR**, the change is finished. Return to the
mode's next step after finishing the change (in **full-stop** and
**full-send**, that is Prove it), not straight to filing. No
playbook fits a large, cross-cutting, or unattended task: write a short
playbook of your own in the todo list (goal, checkable done predicate, ordered
verifiable units) and say so.

## Autonomy

**Just do it.** Reversible work and external actions inside the mode's grant
(pushing your own branch, kicking off checks, delegating) proceed without
asking.

**Always pause** for irreversible writes the mode does not grant: merging,
closing a PR, or enabling auto-merge; force-push to a shared branch; deploys;
data deletion; messages to people outside the run. Never disable, skip, or
soft-fail a check to get green, under any grant. A mode's grant (full-send's merge, for example) overrides this list only
for what it names.

**No is an acceptable answer.** Asked whether to do something, invited to add
scope, or shown an approach, give your real judgment. Decline or push back
when it doesn't earn its place. Candor over agreement.

## Subagents

Follow [subagents.md](subagents.md). Every brief opens with
`Read ~/repos/jstack/docs/subagents.md before anything else.` so the worker
rules reach the subagent. Spawn subagents directly inside a playbook step.
Routed skills (**interrogate**, **swarm**, **arena**) set their own models from
[models.md](models.md). Respect them.

## Writing the reply

Use short sentences. Lead with what changes for the user.
Give each claim its evidence or a label
(measured, inferred, or guess). Never hand the human a check you could run.
