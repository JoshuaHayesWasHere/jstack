---
name: mockup
description: "Show a proposed UI change in the existing app. Use for mockups, mock ups, interactive previews and requests like 'show me this button in blue'. Excludes requests to inspect the current UI or just implement a change."
metadata:
  group: Design
  group-order: "4"
---

# Mockup

Everything outside the requested change must match the app. Take creative
liberty only within the part the user opened up for design. A request to
make a button blue leaves its size, label, neighbors and behavior alone.

1. Identify the screen, requested change and starting revision. Create a
   local feature branch from that revision. Use an existing task branch
   for follow-ups or when the workspace already provides one. Preserve
   work in progress and keep the branch available for implementation.
2. Run the unchanged app and capture the screen in the requested state.
   Match the user's device, theme, data and scroll position. Use the
   project's fixtures or mock API for repeatable data when needed.
3. Edit the real components and styles as a maintainable change. Use the
   app's own navigation and rendering. Never substitute a standalone
   imitation, generated image or controls layered over a screenshot.
4. Capture the same state after the edit. Compare the full frames and
   inspect the diff. Fix unrelated differences before presenting. Exercise
   changed interactions and check nearby behavior, including other uses
   of shared components. If you cannot run the app or establish parity,
   report the blocker and what remains unverified. Never fill gaps with a
   lookalike.
5. Before sharing each revision, inspect the first frame the user will
   see in the actual preview. For inline HTML, check the image returned by
   `html_preview` before calling `html_render`. Confirm the requested state
   and changes are visible. If it shows loading, the underlying screen or
   an older version, fix the preview and inspect it again. Use a fresh
   revision if the previous link or embed can still serve stale content.
   For interactive previews, also exercise the changed controls after
   load in that same revision. After a fix, repeat both checks. If you
   cannot verify the result, report the gap and withhold the preview.
6. Show the verified result and name the branch. Return a screenshot or
   a working link to the app or its HTML build. Keep interactive previews
   usable for review. For motion, include a recording when possible.
   Identify any simulated data or behavior.

Iterate on that branch. A mockup alone ends at preview. Leave the work in
place without pushing, opening a PR or asking whether to discard it. If the
user requests delivery, continue from the same code under the delivery rules.
