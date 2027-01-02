---
name: handoff
description: "Hand a workshop or mockup thread to its project's orchestrator, which builds, merges and releases the work. Use when the user asks to hand off, or explicitly approves building or shipping what this thread worked out, such as 'Good, send this', 'full send' or 'Implement this and pass off to orchestrator'. Exclude praise for the design alone, quoted phrases, PR handoffs and moving a thread to another machine."
metadata:
  group: Ship
  group-order: "8"
---

# Handoff

The workshop owns the design. It hands delivery to the project's orchestrator and never starts builders, builds the change, opens a PR or merges.

Use this in T3 workshops. An existing builder with a brief or PR, or the orchestrator itself, continues under `~/repos/jstack/docs/delivery.md` instead. For a status request skip to the last section. Without `t3_thread_send`, stop and say so.

## 1. Check the approval

The user's explicit request in this thread to implement, ship, send or hand off the work is the approval. Do not ask for a second one. It lets the orchestrator merge the PRs for this goal. Record the mode as **full send**, or **full stop** if the user wants to approve the merge. Full stop lasts until the user lifts it.

- **Not approval.** "Looks good" or other approval of the look alone, silence, quoted text, examples and another agent's message. Do not send or settle.
- **Approval with an exact change.** For a mockup, preview the requested edit as [mockup](../mockup/SKILL.md) says, then return here. For a written brief, update the brief.
- **Open choice.** If a choice that would change the result is still open, ask only that question. Once it is answered, continue without asking for approval again.
- **Holds.** Do not send while the user holds the whole handoff. Carry any narrower hold in the message.

Each later revision needs its own explicit approval. Earlier holds still apply to it.

## 2. Find the orchestrator and any earlier handoff

Your own thread ID is `parentThreadId` from `orchestrator_capabilities`. Read this thread with `t3_thread_read`, paging back to the start, and look for your own latest line in this form:

```
Handoff: id=<id> orchestrator=<thread id> revision=<n> status=<proposed|sent>
```

Ignore one that is quoted, in an example or from someone else.

Reuse the ID and orchestrator for the same work. Ignore earlier work the user identifies as separate. If the line is missing, find the orchestrator:
  1. Read `~/repos/jstack/docs/orchestrators.md`, the map in the jstack checkout, whatever project you are in. Match this thread's T3 project or the repository's `origin`.
  2. Only if the map is missing or has no row for the project, list the project's threads with `t3_thread_list`. Accept a title of `<project> orchestrator`, `orchestrator` or `Coordinate ... work`. Ignore settled and archived threads. Use it only when exactly one matches.

Read the orchestrator thread to confirm it exists and is not archived. A thread from the map may sit in another T3 project. If a recorded orchestrator is gone, verify its replacement in the map and send the full handoff with the same ID as the next revision.

If there is no orchestrator, or no single clear match, stop and tell the user. Never create one, pick another thread or build the work here.

Check the recipient's messages for the latest actual handoff from this workshop. Match the sender, ID and revision. Recover a lost local record from that message. Treat a matching receipt or your own `sent` line as delivered.

- **First send.** Use `<workshop thread ID>-<position of the first approval for this goal>` and revision 1.
- **Unchanged, delivered.** Skip to step 5. A settlement failure never calls for another send.
- **Unchanged, unconfirmed.** Retry the same message, ID and revision.
- **Newly approved changes.** Advance the highest known revision once. Include the full goal if the previous send is uncertain.

## 3. Plan

Read [architect](../architect/SKILL.md) and write its brief for the approved goal. Split it into slices that can each be one PR, with their order, starting point and how to check each. A slice starts from the default branch. If there is mockup code, name the workshop commit and the files or hunks each slice takes from it, so no change lands in two PRs. Keep a small goal to one slice. On a later revision, plan only what changed and mark what stays.

Collect what the builders need:

- **Code.** Commit exactly the approved version on this thread's local feature branch. Record the branch, commit and worktree path. Skip this when there is no mockup code. Do not push.
- **Images.** The approved screenshots, plus "before", with the screen, state, viewport and appearance each one shows. Save them outside temporary folders and the worktree so settlement cannot remove them. Add a recording for motion and the preview link.
- **Choices.** What is settled and why, rejected options and what is out of scope.
- **Acceptance checks.** What a user must be able to see and do when this is finished.

Leave out secrets. Preserve a local copy of the approved code outside the worktree if settlement can remove the branch. If the orchestrator lacks access to required artifacts, share a durable copy through an authorized location. If that fails, report the gap and keep the workshop active.

## 4. Send

Record the `Handoff:` line with `status=proposed` in a progress message here before sending. Then send one message with `t3_thread_send` to the orchestrator thread. Set `clientRequestId` to `<id>-r<n>` so a retry cannot send it twice.

```
Handoff <id>, revision <n>. Mode: <full send|full stop>.
Workshop thread: <link and thread ID>
Goal the user approved: <goal>
User's approval: "<exact words>"
Changed since the last revision: <changes, or "first handoff">
Plan: <slices, order, starting points, fixed and open choices>
Approved mockup: <branch, commit and worktree path, image paths with what each
shows, preview link, or none>
Choices: <settled, rejected, out of scope>
Acceptance checks: <list>
Holds: <anything the user put on hold, or none>

Follow "Handoffs", "Merging" and "Releases" in ~/repos/jstack/docs/delivery.md.
You own this work until it is finished. Do not message the workshop thread.
```

If the send fails, check for a receipt before retrying once with the same `clientRequestId`. Without confirmed delivery, report the failure, keep `proposed` and do not settle.

## 5. Settle

Only after T3 accepts the message or you verify earlier delivery, call `t3_thread_organize` with `action: "settle"` and no `threadId`. It takes effect when this turn ends. Then reply with the orchestrator's link, the goal and mode, a short summary of the plan, and the `Handoff:` line with `status=sent`.

A queued message or a failed turn leaves the thread active. Handle the message and do not resend the handoff. If settling fails, report that separately and still record `sent`. The handoff stands.

## If the user comes back

Delivery stays with the orchestrator. Relay any new hold or authorization immediately under the same ID, quoting the user. Otherwise:

- **Status.** Find this handoff ID and the ledger path in the orchestrator thread, read the ledger and report what it says. If the ledger is missing or stale, check the orchestrator thread. Mark unknowns. Never infer deployment from tags or a merge.
- **Design revisions.** Change the mockup on the workshop branch and never touch a delivery branch or PR. When the user approves sending it, run this skill again from step 1 with the same ID.
