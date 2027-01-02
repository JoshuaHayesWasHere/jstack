Use this guide to take a change to a pull request with the [`full stop`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/full-stop/SKILL.md) or [`full send`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/full-send/SKILL.md) mode.

## Pick the mode

- If you want to approve the PR before it merges, say "full stop".
- If you want it merged without you, say "full send". The project's orchestrator thread does the merge, not the agent that built it.
- If you do not yet know what to build, invoke the prototype skill instead. See [[Your first prototype]].

## Start from a mockup in T3

"Looks good" approves the design alone. Say "Good, send this" to have the orchestrator build, test and merge it. Say "Hand this off, full stop" to review the PR before it merges. If a choice would change what gets built, the workshop asks about that choice.

The workshop sends the approved version and its acceptance checks, links you to the orchestrator and settles. If the transfer fails, the workshop stays open. Reopen it to revise the design. The orchestrator keeps the same work and checks the result against the approved preview.

The orchestrator tracks the next eligible release with the project manager, or coordinates it directly if there is none. Any required release approval covers the batch. The completion report distinguishes what merged, what went live, what reached TestFlight and what the team verified.

## Give the task

1. Start the agent in the repository.
2. State the change and the mode in one message:

	```
	the export button drops the last row of the table. fix it. full stop
	```

3. Leave the agent to work. It does not need you unless it asks a question.

This flowchart shows a `full stop` run from your message to the merge.

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 400}}}%%
flowchart TD
    ask("You state the change and say full stop") --> build("Agent picks a playbook, finishes the change, runs no-comments, and proves it")
    build --> review("Review the pushed branch for APPROVE, zero blockers or shoulds, and at least 9/10 by default")
    review --> pr("Agent files the verified PR and checks CI")
    pr --> gate("Agent checks the shared readiness gate")
    gate --> report("Agent hands the PR to the orchestrator, reports and stops")
    report --> approve("You tell the orchestrator to merge")
    approve --> merge("Orchestrator merges")
```

The agent picks a playbook, such as [Bug fix](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/bug-fix.md) or [Feature](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/feature.md), and copies its steps into a todo list. You see the list in its first reply.

## Answer questions

The agent asks only when it cannot continue alone. It uses the harness's question tool, so the thread shows that it is waiting. Typical reasons:

- It cannot prove the change.
- The next step needs a right the mode does not grant, such as deleting data.
- The goal could mean two different results.

## Read the handoff

- After "full stop", the final message has the PR link, the head commit, the proof, and the review outcome. The PR is open and not merged, and the project's orchestrator has it. Tell the orchestrator to merge it when you agree.
- After "full send", the final message has the PR link, the orchestrator thread, the proof, and each decision the agent made for you. The orchestrator reports the merge commit.

Both modes write the PR description in the shape on [[PR descriptions]]. For the rights each mode has, see [[Modes]]. For the steps a playbook runs, see [[Playbooks]].
