jstack is one repository that decides how every coding agent on this machine works. Claude Code, Codex, Cursor, and Antigravity all read the same skills, rules, and playbooks from it.

You pick how far an agent goes by the phrase you use:

| You say | The agent | It stops at |
| --- | --- | --- |
| "Mock up this change" | Edits the actual app on a feature branch. | A screenshot or interactive preview. |
| [`/prototype`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/prototype/SKILL.md) | Tries several approaches on throwaway branches. | A report, then asks you what to keep. |
| ["full stop"](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/full-stop/SKILL.md) | Builds one change, proves it, and opens a PR. | A ready PR, handed to the project's orchestrator and held for your approval. |
| ["full send"](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/full-send/SKILL.md) | Does the same, unattended. The project's orchestrator merges the PR. | A merged PR. |
| [`/project-lead`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/project-lead/SKILL.md) | Runs a project through several builders and merges their PRs. | The finish condition you gave it. |

In a T3 workshop, say "Good, send this" to approve implementation and merge. The [handoff](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/handoff/SKILL.md) runs automatically and the workshop settles. See [[Ship a change]] for how to revise the design or hold the merge.

This decision tree shows which phrase to use for a task.

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 400}}}%%
flowchart TD
    preview{"Preview a change in the existing app?"}
    preview -->|Yes| mock("Ask for a mockup")
    preview -->|No| q1{"Explore disposable ideas?"}
    q1 -->|Yes| proto("Invoke the prototype skill")
    q1 -->|No| q2{"Approve the merge yourself?"}
    q2 -->|Yes| stop("Say full stop")
    q2 -->|No| send("Say full send")
```

## Start here

- New to jstack: follow [[Your first prototype]].
- Setting up a machine: [[Install jstack]].
- Looking for a skill: start at [[Modes]], then [[Skills]].
- Want the reasons behind the design: [[Why jstack exists]].

## Where things come from

jstack takes skills from [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan and [tstack](https://github.com/t3dotgg/tstack) by Theo Browne. Both are MIT licensed. [[Update from upstream]] says how jstack tracks them.
