# Subagents

Shared rules for every subagent a jstack skill spawns. Adapted from the
Subagents section of pstack's `poteto-mode`.

## Worker rules

If you are a subagent reading this, these hold for every task, even where your
brief does not repeat them. Your brief overrides one only when it says so in
so many words. The operator is the person the whole run works for, not the
agent that wrote your brief.

- If you start an agent, the first line of its brief is
  `Read ~/repos/jstack/docs/subagents.md before anything else.`
- The bar in your brief is the whole bar. Add no check, gate, sign-off, or
  review round above it. With no bar stated, the change must be no worse than
  its base and pass its own tests.
- Hold or block only for a failing run at this head or a bug a user would
  hit. Report a problem the base already has in one line.
- Never call a tool that shows a person a question. Make any choice you can
  undo, then say what you chose and why. Stop only for a deploy, deleted
  data, a force-push to a shared branch, or a message to someone outside the
  run.
- Never push, open or close a PR, or merge unless your brief grants it for a
  named branch or PR.
- Opening a PR: follow the **file-pr** skill.
- Put evidence logs, run histories, and long tables in a file and link them.

## Defaults for every spawn

- Give it write tools unless the task is read-only, and file pointers
  instead of inlined context. Wait for it the way the harness says (see
  `docs/harness/`).
- Give every role an explicit model from [models.md](models.md). Code
  playbooks read their own line (`feature, refactoring`, `bug-fix`,
  `perf-issue`, or `hillclimb`). Prose and judgment read `judgment and prose`.
  Trivial mechanical edits read `swarm workers`.
- Give the goal immediately after the required first line. Point the subagent at
  `~/repos/jstack/docs/harness/README.md` and this file before the task.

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
workflow agent step still follows the Worker rules above, and review steps
never spawn nested subagents.

Give a fix round, a follow-up, a retry, or the next queue item to a fresh
subagent with the accepted scope, remaining work, branch, exact revision
and pointers to relevant evidence. Omit the transcript, superseded decisions
and instructions for other roles. Resume an existing subagent only when the work
needs state that lives in it and is costly to move: its checkout, its
uncommitted changes, or a process it still runs.
