`docs/models.md` assigns a model to each role that a skill fills. Edit it by hand. See [[Change a model seat]].

## Value format

Each value is `<provider>/<model> <effort>`.

- The provider is a T3 Code provider instance: `claudeAgent`, `codex`, `cursor`, or `antigravity`.
- `inherit-parent` runs the role on the model of the chat that started it.
- No role runs above `xhigh`. Gemini 4 Carbon goes up to `high`.

## How a seat runs

Builders in a [`project-lead`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/project-lead/SKILL.md) run always get their own T3 thread, because a subagent or delegate cannot watch its PR.

Every other seat follows the first step that applies.

1. In T3 Code, GitHub publication reviews, background work, a separate checkout, settings you asked for and requests for `delegate_task` by name start with `delegate_task`, whatever the provider.
2. If the seat's provider matches the tool you are in, the skill starts a native subagent. A `claudeAgent/` seat runs natively in Claude Code, a `codex/` seat in Codex, and a `cursor/` seat in Cursor. In Antigravity, only a seat on the session's own model and effort runs natively, since its subagents cannot pick either.
3. Otherwise, in T3 Code, the skill starts the seat with `delegate_task`.
4. Outside T3 Code, the seat runs on the current model, and the skill says so.

In T3 the agent reports unavailable seats and asks before substituting.

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 400}}}%%
flowchart TD
    seat("A skill fills a seat") --> lead{"Builder in a project-lead run?"}
    lead -->|Yes| thread("Start its own T3 thread")
    lead -->|No| must{"In T3 Code, and a publication review, background work, separate checkout, your settings or delegate_task by name?"}
    must -->|Yes| delegate("Start the seat with delegate_task")
    must -->|No| match{"Seat provider matches your tool?"}
    match -->|Yes| native("Start a native subagent")
    match -->|No| t3{"In T3 Code?"}
    t3 -->|Yes| delegate
    t3 -->|No| current("Run on the current model and say so")
```

## Roles

See [current defaults](https://github.com/JoshuaHayesWasHere/jstack/blob/main/docs/models.md) for model IDs and effort.

| Role | Used by |
| --- | --- |
| `feature, refactoring` | [Feature](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/feature.md) and [Refactoring](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/refactoring.md) playbooks |
| `bug-fix` | [Bug fix](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/bug-fix.md) playbook |
| `perf-issue` | [Perf issue](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/perf-issue.md) playbook |
| `hillclimb` | [Hillclimb](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/hillclimb.md) playbook |
| `judgment and prose` | Writing and judgment calls |
| `arena runners` | [`arena`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/arena/SKILL.md), [`eval`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/eval.md) |
| `arena cross-judge pool` | [`arena`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/arena/SKILL.md) judge |
| `swarm workers` | [`swarm`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/swarm/SKILL.md), verification, trivial edits |
| `researcher` | Research, exploration, bulk reads and log triage |
| `interrogate reviewers` | [`interrogate`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/interrogate/SKILL.md) |
| `council` | [`council`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/council/SKILL.md) |
| `review-loop reviewer` | [`review-loop`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/review-loop/SKILL.md) |

The arena judge never comes from the same vendor as the chat that started it. Fable counts as Claude for that rule.

## Choosing effort

Coding, fixes, verification and every `project-lead` assignment keep the configured effort unless you override it. Other roles start from the configured effort. They raise it one step for the hardest work and lower it for routine work. Fable 5.2 runs outside a panel only when you name it, or after two Opus 5.5 runs of the same task fail their check. The full rules are in `docs/subagents.md`.
