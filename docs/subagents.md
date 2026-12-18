# Starting subagents

If you received this file as a worker, read [worker.md](worker.md) first. The instructions below apply only when dispatching agents.

Open each brief with `Read ~/repos/jstack/docs/worker.md before anything else.` Then give the goal and scope.

## Defaults for every spawn

- Give it write tools unless the task is read-only, and file pointers
  instead of inlined context. Wait for it the way the harness says (see
  `docs/harness/`).
- Give every role an explicit model from [models.md](models.md). Code
  playbooks read their own line (`feature, refactoring`, `bug-fix`,
  `perf-issue`, or `hillclimb`). Prose and judgment read `judgment and prose`.
  Trivial mechanical edits read `swarm workers`.
- Only send the [harness map](harness/README.md) for unfamiliar Cursor tools or paths.

## Match the model to the job

For coding, fixes, and verification, keep the configured model and effort
unless the user specifies otherwise. Verification uses the `swarm workers` model.

For other roles, keep the configured model. Raise effort one step, up to
`xhigh`, for the hardest or subtlest work. Lower one
step for judgment, and two or more for routine work. No role runs above
`xhigh`.

Fable 5.2 runs outside a panel only when the user named it for this task, or
when two Opus 5.5 `xhigh` runs of the same brief failed their check. Say which.
Difficulty alone never qualifies.

For unavailable seats follow [Running a seat](models.md#running-a-seat).

## Ownership

You own every subagent's work. Review the diff and write your own summary. A
second opinion is the same prompt on another vendor's model.

When a T3 Code durable workflow starts an `agent(...)` step, the workflow
engine owns orchestration, retries, and journaled state across steps. Each
workflow agent step still follows [worker rules](worker.md), and review steps
never spawn nested subagents.

Give a fix round, a follow-up, a retry, or the next queue item to a fresh
subagent with the accepted scope, remaining work, branch, exact revision
and pointers to relevant evidence. Omit the transcript, superseded decisions
and instructions for other roles. Resume an existing subagent only when the work
needs state that lives in it and is costly to move: its checkout, its
uncommitted changes, or a process it still runs.
