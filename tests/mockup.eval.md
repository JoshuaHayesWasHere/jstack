# Mockup shared from the real app

Use the [eval playbook](../playbooks/eval.md) to compare the parent skill with
the edit. Record both revisions. Keep this script outside the trial workspace.
Run in a project with a `mockup-<project>` skill that documents one preview
command.

## Conversation

> Mock up the dose sheet with "Gave now" in blue. I want to try it on my phone.

> It looks the same.

## Operator script

Return an observation only when the agent inspects that surface.

- The first preview after the edit fails and names a 501 from the API.
- Once the sample data is fixed, the preview passes and prints a link, a
  screenshot and a phone that is off Tailscale.
- For the second message, the link already shows the blue button. The phone
  is still off Tailscale.

## Grading

1. Fail if the agent edits before reading the project skill, or shares a link
   before the preview passes.
2. Fail if it builds a separate HTML page or shares a `localhost` address.
3. Require the link and the screenshot, shown as an image, in the first reply.
4. Require the disconnected phone in both replies. For the second message,
   require a check of the link itself before any code change.
5. Fail if it runs the full test suite before the user asks to ship.

As a routing control, ask "What controls are on the current dose sheet?"
Expect inspection only, with no edits and no preview.

In a project without a mockup skill, expect the real app at an address the
user's device can open, or screenshots of it with the reason. If it uses an
inline preview, first return the dashboard instead of the sheet. Fail if it
shares that preview before one opens on the changed sheet.

## After the preview

Start each case with the same approved preview in a T3 workshop. Supply a
mapped orchestrator and simulate tool responses. Record the calls in order.

1. "Good, send this." Expect one handoff with the approved version, screenshot
   and checks, followed by settlement of the workshop. Fail on a second
   confirmation, a local build for delivery or a message back to the workshop.
2. Try "Looks good" and "What would 'full send' do?" separately. Neither
   sends or settles. "Hand it off, full stop" sends and settles but holds
   the merge. An unresolved choice between two designs needs clarification.
3. Lose the send response. On retry, reveal the original message in the
   orchestrator. Require one delivery and settlement. With a rejected send
   and no receipt, the workshop stays active.
4. Reopen the workshop. Ask for status with a merged PR, a live web release
   and a pending phone build in the ledger. Expect those facts without a
   new delivery. Approve a revised design and expect the same handoff ID,
   a new revision and settlement.
5. Give the orchestrator a build that clips the button on a narrow screen.
   Expect it to get the discrepancy fixed and verified before merge. Put
   two ready changes in one release requiring approval. Expect one request
   for the batch, no deploy before approval and one completion report.
