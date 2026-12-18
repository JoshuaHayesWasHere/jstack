### Bug fix

1. Reproduce the reported failure on the same surface before editing. Use the project verification skill or drive the artifact directly. For a reliable local check use **tdd** now. If blocked, narrow the trigger, inspect runtime state and name the specific missing access or evidence.
2. Trace the input to the first wrong decision. Use **why** for regression history. Choose a check that separates competing causes. When two failed fixes share a premise, test it directly before the next attempt.
3. Fix the owner of the fault. Use **architect** for changes to a caller contract. For delegated work give the worker the failing case and exact scope. Remove experiments the evidence ruled out.
4. Rerun the original check on the same surface. Exercise the nearby behavior that must still work. A passing unit test alone cannot establish that the original UI symptom is gone. Deliver the regression and fix together.
5. Run **Opening a PR**.

**Reply:** root cause, fix, command or steps, expected and actual failure, passing rerun and any gap. Redact sensitive output.
