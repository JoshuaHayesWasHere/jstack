---
name: mockup
description: "Show a proposed UI change in the existing app. Use for mockups, mock ups, interactive previews and requests like 'show me this button in blue'. Excludes requests to inspect the current UI or just implement a change."
metadata:
  group: Design
  group-order: "4"
---

# Mockup

Let the user try the real app with only their change in it, then hand that
same code to the project's orchestrator to ship. Everything outside the request
stays as it is. Take creative liberty only within the part the user opened up
for design.

This skill covers how a mockup is made and judged. The project's own mockup
skill covers how to run and share the app. Find it as `mockup-<project>` in
the repository's skill directory, such as `.claude/skills/`, and read it
before you start. Its commands replace any preview setup you would write.

1. Work on a local feature branch, or the task branch if there is one.
   Preserve work in progress. Fetch the default branch and check that it does
   not already have this change.
2. Run the project's preview before editing, in the state the user
   described. Keep that screenshot as "before".
3. Edit the real components and styles as code you would ship.
4. Run the preview again. Its own check must pass. Open what you will share,
   not a copy. An image or inline preview must open on the requested change,
   not a loading state, the screen before it or an older version. A link to
   the app may open on an earlier screen if the screenshot sent with it shows
   the change and you say which taps reach it. Try each changed control at
   what you will share. Compare the screenshot with "before" and fix unrelated
   differences. After any fix, repeat this step. If you cannot verify the
   change, say so and hold the preview.
5. Reply with the link, the screenshot shown as an image, what changed and
   what you did not check, such as a real phone. Name other screens the change
   also reaches. Pass on any warning the preview printed. Add a video only for
   motion.

For a small, exact edit such as wording, color or spacing, before and after
screenshots are enough. Send the link too when there is one.

For each revision repeat steps 3 to 5 and send the same link. Use a new one if
the old link or embed can still show the previous version. Leave type checks and
tests to the builders.

If the project has no mockup skill, run the app and share a link the user's
device can open, never `localhost`. Suggest adding a project skill once the
setup has been needed twice. Never build a standalone copy, mount components
in a separate page or layer controls over a screenshot. If the real app cannot
be shared, send screenshots of it and say why.

A mockup ends at the preview. Do not push or open a PR. When the user explicitly
approves building or shipping it, such as "Good, send this", "full send" or
"Implement this and pass off to orchestrator", run [handoff](../handoff/SKILL.md)
right away. Do not ask again and do not build it here. Approval of the look alone,
such as "looks good", is not a request to ship.

If this thread is the project's orchestrator, or already owns the change as its
builder through a brief or an open PR, continue under the delivery rules instead.
