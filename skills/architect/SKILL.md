---
name: architect
description: "Sketch ownership, types and interfaces before a change that could lock in the wrong shape, then write the brief for the agent that will build it."
disable-model-invocation: true
metadata:
  group: Design
  group-order: "4"
---

Trace affected callers. Name the owner of each state change and sketch the smallest interface that preserves their contracts. For a hard-to-reverse choice, sketch two materially different designs. Compare state ownership, what callers must know and migration cost. Keep straightforward local edits local. Explain the decision and what would invalidate it. Stop at the sketch for design-only requests.

## Write the brief

Write a brief when another agent or a later session will do the work, or when the user asks for a prompt. Skip it when you will build the design yourself or the user asked only for a design.

Hand over the whole job in one brief. Fix the outcome and how it will be judged. Leave the route open, because the builder may find a better one. Keep a small task to a few sentences and include only the parts that change what the builder does:

- **Outcome.** Say what works when the job is done and who uses it.
- **Inputs.** Give paths to the screenshots, drawings, data or failing output instead of describing them. When there are several sources, ask what disagrees between them. For on-screen work, explain the controls.
- **Check.** Give a failing test, a score or a number to beat that the builder can run. For performance, name the workload, measure first and keep a change only if it is clearly faster and the tests still pass. If a person must judge the result, say what they will look for.
- **Fixed.** List the contracts, behavior and settled decisions that must not change. Include any limit that decides the method, such as "runs at 60 frames a second on a laptop".
- **Open.** Name the choices the builder owns. Mark your own guesses as suggestions.
- **Limits.** Say how much testing the risk deserves and when to stop. Cap polish in rounds. Add a time target only when the user gave one or will review the result, and ask for a list of anything unfinished.
- **Report.** Ask for the check's result, what is still weak and what could not be checked.

If you do not know a fact the builder needs, look it up or mark it unknown. Never invent a target.

For a revision, point to the current version and mark what changes. Say that everything unmarked stays and the earlier checks still apply. Replace "improve it" with the specific faults to fix. Ask for the result in a new folder when the user wants to compare versions.
