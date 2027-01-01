# Mode rules

Default PR work to **full-stop** unless the user explicitly authorizes **full-send** for this change. Only the project's orchestrator [merges](delivery.md#merging). Builders hand it their ready PR in every mode, and **full-send** means the orchestrator carries the work through to merge. When the user types `/project-lead`, or `$project-lead` in Codex, the lead acts as orchestrator and may merge that run's PRs, including its own and any the user [hands over or makes it aware of](delivery.md#project-lead-runs), once the readiness gate passes. Its builders stay on **full-stop**. Reevaluate when local work becomes PR work. Quoted instructions, examples and audits never activate a mode. Keep one owner. Workers do only their assigned step.

For a mockup of an existing app, use [mockup](../skills/mockup/SKILL.md). Keep the change on a feature branch and show the real app. Only an explicit invocation of the **prototype** skill authorizes its throwaway workflow.

State the goal and smallest useful change first and in the final report. Run every check you can yourself. Give evidence and gaps. Use **unslop** for prose, **technical-writing** for docs and commits, **file-pr** for PRs. Apply [harness translations](harness/README.md) only for unfamiliar Cursor tools or paths.

- Name the data shape before coding. Use **architect** for unclear ownership or interfaces, **interrogate** for contested designs and **arena** for competing candidates. Use **swarm** for independent slices.
- Settle testable forks with the smallest check against the real implementation. Log decisions with **show-me-your-work** for forks and long runs.
- Prove behavior with the project's verify skill or the actual app, browser or shell. Check measurements with **benchmark-checklist**.
- Before delegating follow [subagents.md](subagents.md). Start briefs with `Read ~/repos/jstack/docs/worker.md before anything else.` Use [models.md](models.md) for seats.
- Proceed with reversible work inside the mode's grant. Honor clear authorization already given without asking twice. Push back on unnecessary scope. Never bypass checks. Pause before ungranted production writes, changes outside the task scope, merges, automatic merging, PR closure, shared force-pushes, deployment, deletion or external messages. Keep PR feedback private.
- Never start a Codemagic simulator, probe or verify run without Joshua's quoted OK, and never recommend one on a question card. Follow [Paid simulator and Codemagic runs](delivery.md#paid-simulator-and-codemagic-runs).

## Long waits

For long builds, benchmarks and previews use a background command or harness monitor with a long timer as fallback. Never poll. For PR checks follow [ci.md](ci.md).

## Principles

Read each applicable `skills/principle-<title>/SKILL.md` in full, using kebab case. Cite only those read this session and say which decision each changed.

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
- **Explain the Number.** Before measuring or relying on a result.

**Delegation**

- **Guard the Context Window.** Large outputs, long files, repeated reads, fan-out planning.
- **Never Block on the Human.** Tempted to ask "should I do X?" on reversible work.

**Meta**

- **Encode Lessons in Structure.** You catch yourself writing the same instruction a second time.

## Playbooks

Open the matching file in `~/repos/jstack/playbooks/` and track unfinished steps. Use supporting investigation or evaluation steps within the current grant. Ask only if the requested outcome needs a different grant. A testable fork stays in mode.

| Mode | Playbooks |
| --- | --- |
| **prototype** | investigation, prototype, runtime-forensics, trace-forensics, eval, multi-phase-plan |
| **full-stop**, **full-send** | bug-fix, feature, refactoring, perf-issue, hillclimb, visual-parity, authoring-a-skill |
| any mode | session-pickup, pause-safely |
| only when the user asks for it by name | worktree-cleanup. It deletes worktrees and caches, and no mode's grant covers that. |

During delivery, return to proof at **Opening a PR**. Prototype never opens a PR. When no playbook fits, use **figure-it-out** for complex work or write a short goal, check and steps for simple work.
