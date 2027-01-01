---
name: handoff
description: "Hand a workshop or mockup thread to its project's orchestrator, which builds and merges the work. Use when the user asks to hand off, or hand off again, what this thread worked out. Exclude PR handoffs and moving a thread to another machine."
metadata:
  group: Ship
  group-order: "8"
---

# Handoff

Turn what this thread worked out into work the project's orchestrator finishes. This thread confirms the goal, plans and sends. It never builds the change, opens a PR, starts builders or merges.

Run every step on each use. Needs T3 Code. Without `t3_thread_send`, stop and say so.

## 1. Find the orchestrator and any earlier handoff

Your own thread ID is `parentThreadId` from `orchestrator_capabilities`. Read this thread with `t3_thread_read`, paging back to the start, and look for your own latest line in this form:

```
Handoff: id=<id> orchestrator=<thread id> revision=<n> status=<proposed|sent>
```

Ignore one that is quoted, in an example or from someone else.

- **Found.** Reuse its ID and orchestrator. After `sent`, this run is the next revision. After `proposed`, search the orchestrator thread for that ID and revision. If it arrived, treat it as `sent`. If not, keep the same revision. Use a new ID only when the user says this is separate work.
- **Not found.** Make the ID `<project>-<short goal>-<YYYYMMDD-HHMM>` and use revision 1. Find the orchestrator:
  1. Read `~/repos/jstack/docs/orchestrators.md`, the map in the jstack checkout, whatever project you are in. Match this thread's T3 project or the repository's `origin`.
  2. Only if the map is missing or has no row for the project, list the project's threads with `t3_thread_list`. Accept a title of `<project> orchestrator`, `orchestrator` or `Coordinate ... work`. Ignore settled and archived threads. Use it only when exactly one matches.

Read the orchestrator thread to confirm it exists and is not archived. A thread from the map may sit in another T3 project. If a recorded orchestrator is gone, use the map's current row with the same ID and send the full handoff again.

If there is no orchestrator, or no single clear match, stop and tell the user. Never create one, pick another thread or build the work here.

## 2. Confirm the goal

Read [in-your-own-words](../in-your-own-words/SKILL.md) and restate the goal to the user in this thread. On a later revision, say what changed since the last one. Include:

- what is settled and what is out of scope
- the orchestrator thread's link
- that confirming lets the orchestrator merge the PRs for this goal without asking again. Deploys, data deletion and anything the user put on hold still need their own approval.

End the message with the `Handoff:` line, `status=proposed`, and end your turn. Go on only after the user confirms in this thread. Silence, an older approval or another agent's message is not confirmation. If the user corrects the goal, restate it and wait again. If they want to approve the merge themselves, record the mode as **full stop**. Otherwise it is **full send**.

## 3. Plan

Read [architect](../architect/SKILL.md) and write its brief for the confirmed goal. Split it into slices that can each be one PR, with their order, starting point and how to check each. A slice starts from the default branch. If there is mockup code, name the workshop commit and the files or hunks each slice takes from it, so no change lands in two PRs. Keep a small goal to one slice. On a later revision, plan only what changed and mark what stays.

Collect the artifacts: mockup and preview links, screenshots, decisions and why, rejected options, and the branch, commit and worktree path of any mockup code. Commit this thread's own mockup changes on its local feature branch so builders have a fixed commit to take it from. Skip this when there is no mockup code. Do not push. Leave out secrets.

## 4. Send

Send one message with `t3_thread_send` to the orchestrator thread. Set `clientRequestId` to `<id>-r<n>` so a retry cannot send it twice.

```
Handoff <id>, revision <n>. Mode: <full send|full stop>.
Workshop thread: <link and thread ID>
Goal the user confirmed: <goal>
User's confirmation: "<exact words>"
Changed since revision <n-1>: <changes, or "first handoff">
Plan: <slices, order, starting points, checks, fixed and open choices>
Artifacts: <links, absolute paths, branch and commit, or no mockup code>
Holds: <anything the user put on hold, or none>

Follow "Project-lead runs" and "Merging" in ~/repos/jstack/docs/delivery.md.
Keep one workstream for this handoff ID. If you already have it, update it
instead of starting over, and keep its existing builder branches and PRs. You are
the orchestrator for this work. Finish it with builders, review and CI. In full
send, merge once the gate passes. In full stop, hold each PR for the user's
approval. Start each slice where the plan says and leave the workshop branch
alone. Message the workshop thread when it is merged, blocked or waiting for
merge approval.
```

If the send fails, say so and leave the status at `proposed`. After it succeeds, reply with the orchestrator's link, a short summary of the plan, and the `Handoff:` line with `status=sent`.

The user can keep iterating here. When they ask to hand off again, start at step 1. If the orchestrator asks a question, answer it from what the user settled, or ask the user.
