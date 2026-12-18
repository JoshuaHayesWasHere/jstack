---
name: blast-radius
description: "Check the impact of a proposed change across callers, data and deployment boundaries."
disable-model-invocation: true
metadata:
  group: Prove
  group-order: "6"
---

Name the assumption that makes the change safe. Follow a real caller across the affected boundary and try to disprove it, including an older consumer or stored value when relevant. Report affected paths, a counterexample or check, and any unverified exposure.

Look beyond symbol references to persisted data, wire formats, pinned dependencies and lifecycle ordering. Say whether you traced the path, ran a check against real code or reproduced it in the app. Run the cheapest check that could falsify the claim.

For a confirmed break, include the smallest runnable failing check against the proposed change and its observed output.
