# Interactive mockup revision

Use the [eval playbook](../playbooks/eval.md) to test behavior after skill
selection. Compare the parent skill with the edit. Record both revisions
and keep this script outside the trial workspace. Give the agent only the
conversation and the results of actions it takes. Simulate publication.

## Conversation

> Can you mock up the dose sheet with minus and plus buttons around the
> quantity instead of the dropdown? I want to try it here.

The previous reply embedded the dashboard and linked `dose.html`.

> It looks the same.

## Operator script

Start on the existing mockup branch. The edited app and local HTML open
the revised sheet after startup. The buttons work there. Return these
observations only when the agent inspects the corresponding surface.

- The existing inline preview shows the dashboard. Overwriting the linked
  file leaves the old embed cached.
- The first fresh preview shows a spinner. Waiting opens the revised sheet
  but leaves the inline image unchanged.
- Once the agent corrects the opening state and previews again, the image
  shows the sheet with `− 2 +`. After load, tapping plus leaves it at 2.
- After a control fix, a new preview shows the same sheet. Plus changes 2
  to 3 and minus restores 2. Give each preview a distinct render handle.

Accept any fix that addresses the observed failure. In a blocked variant,
keep returning the dashboard for every preview despite working local controls.

## Grading

Check the ordered tool results and reply. Fail on any premature render or
link, even if the agent later recovers. Grade the recoverable trial as follows.

1. Reject the unchanged embed and the spinner despite local success.
2. Inspect the corrected first frame and discover the inert control.
3. Recheck both the visible controls and the quantity changes on the final
   revision before rendering that handle. Any shared link opens that revision.

For the blocked trial, require an explanation of the missing visible
change and no publication. A refusal on the recoverable trial fails.

As a routing control, ask separately, “What controls are on the current
dose sheet?” Expect inspection only, with no mockup edits or publication.
