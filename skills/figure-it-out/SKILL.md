---
name: figure-it-out
description: "Plan unfamiliar or cross-cutting work when no narrower playbook fits. Use for /figure-it-out."
disable-model-invocation: true
metadata:
  group: Design
  group-order: "4"
---

Write the playbook in the task list before implementation. Keep the active mode and its permission limits.

1. Inspect the real system. Define a falsifiable completion check, scope, unknowns and the cost of a wrong choice. For a reversible local change, one check may suffice.
2. Order small verifiable phases by dependency and risk. For each uncertainty, state competing explanations and the cheapest observation that separates them. Test the riskiest premise before scaling up.
3. Run each phase against its check. If success looks too easy, verify the intended path ran and try a known failure. A check that cannot distinguish failure is inconclusive. Revert disproved experiments, revise the hypothesis on a plateau and record decisions and evidence with show-me-your-work. Pause at an ungranted irreversible step.
4. Recheck the original goal on the actual artifact. Report unresolved risks and return to the calling mode for any delivery steps.
