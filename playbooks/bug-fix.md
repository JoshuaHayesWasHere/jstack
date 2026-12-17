### Bug fix

**You own this task. Plan, review, verify.** Delegate investigation and the fix to subagents, stay in the lead. Pick each subagent's reasoning level for the job, per `docs/subagents.md`.

Revert changes based on a hypothesis the evidence rules out. Ship only the smallest fix the evidence supports. Drop unproven changes that "might help".

1. Reproduce it yourself on the matching surface via the project's verify skill (Non-negotiables in `docs/rules.md`), even when a debug or instrumentation protocol says to ask the user to reproduce. Ask the user only with a stated, specific reason the control surface cannot reach the target, and only after driving it as far as it goes. If it won't reproduce directly, synthesize the trigger, tighten conditions, or instrument until it fires.
2. Binary-search the cause. Form the candidate hypotheses, then rule them out until one survives. Seed them with a trace of the affected subsystem and the **why** skill for regression history. Each pass, take the split that cuts the most remaining problem space, get runtime evidence, eliminate. When program state is unclear, add instrumentation or logging and read it as the code runs. Don't guess. Drive a long or stubborn hunt with a background command or monitor the harness offers, never a sleep loop. Confirm the surviving *mechanism* with runtime evidence before step 3's `architect` or an `interrogate` fan-out.
3. Plan the fix. If it crosses a function boundary, `architect` first. Delegate implementation to a subagent on the `bug-fix` model from `docs/models.md` with a specific scope.
4. Apply [Prove It Works](../skills/principle-prove-it-works/SKILL.md). Run the original repro on the real artifact before and after the fix. Confirm it now passes. Flag inconclusive or wrong-surface results as unverified. Unit tests alone cannot prove the bug is gone. For a leak, measure retained resources after the same number of cycles.
5. Use **tdd** to turn every caught bug into a permanent regression or guard test in the repo's full check. Deliver the test with the fix.
6. Run **Opening a PR**.

**Reply:** what was broken, root cause, fix, how you verified. Paste failing-then-passing repro output verbatim.
