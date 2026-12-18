---
name: teach
description: "Explain a change or subsystem at the reader's level. Use how for a narrow code trace."
disable-model-invocation: true
metadata:
  group: Understand
  group-order: "2"
---

Start with what the reader is trying to do. Walk one example through the system at their level. Cite code for behavior and the historical record for intent. Preserve uncertainty from the source. Separate why a design was chosen from why it still makes sense. Use a diagram when it makes a relationship easier to understand. Stop when the question is answered.

Define unfamiliar terms before tracing the example. Show the decision the reader will need to make when debugging, reviewing or changing the code. Use how for the runtime path and why for intent when needed.
