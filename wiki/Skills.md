jstack has three layers:

1. **Modes.** [`prototype`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/prototype/SKILL.md), [`full-stop`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/full-stop/SKILL.md), [`full-send`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/full-send/SKILL.md) take a request from start to finish. See [[Modes]].
2. **Library.** [[Playbooks]] and [[Principles]] are what the modes read. You can also ask for a playbook by name.
3. **Skills.** The skills on this page. A mode calls them as it works, and you can start any of them on your own.

This diagram shows how the three layers connect.

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 400}}}%%
flowchart TD
    you("You") -->|say a phrase| modes("Modes: prototype, full-stop, full-send")
    modes -->|read| library("Library: playbooks and principles")
    modes -->|call| skills("Skills")
```

The groups follow the work, in order. A bug starts at [Understand](#understand) and [Triage](#triage). A feature starts at [Understand](#understand) and goes to [Design](#design). The `prototype` mode works like [Hypothesize](#hypothesize) on a larger scale. `full-stop` and `full-send` run [Prove](#prove), [Review](#review), and [Ship](#ship). [Write](#write) and [Learn](#learn) apply at any point.

This flowchart shows the skill groups that a bug or a feature passes through, in order. Hypothesize, Write, and Learn sit outside it. The `prototype` mode works like Hypothesize, and Write and Learn apply at any point.

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 400}}}%%
flowchart TD
    understand("Understand") -->|a bug| triage("Triage")
    understand -->|a feature| design("Design")
    triage --> prove("Prove")
    design --> prove
    prove --> review("Review")
    review --> ship("Ship")
```

In the **Starts** column:

- **Typed** means the skill runs only when you type its name, such as `/how`.
- **Phrase** means it also starts when you say its phrase.
- **Automatic** means the agent runs it on its own when it applies.

## Understand

Find out what is going on. None of these change code.

| Skill | Starts | Does | Source |
| --- | --- | --- | --- |
| [`how`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/how/SKILL.md) | Typed | Explains how a subsystem works, where code lives, and which layer owns it. | pstack |
| [`why`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/why/SKILL.md) | Typed | Explains why code is the way it is, from the commits and PR discussions. Marks its own guesses. | pstack |
| [`teach`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/teach/SKILL.md) | Typed | Explains the work at the reader's level with a concrete example and sources. | pstack |
| [`recall`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/recall/SKILL.md) | Typed | Reconstructs recent work, including reversals and later reports that contradict the original outcome. | pstack |
| [`ketchup`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/ketchup/SKILL.md) | Typed | Catches you up on what changed in the chat since your last message. Compares what each open option gains and costs. | pstack |

## Triage

Pin down what is broken.

| Skill | Starts | Does | Source |
| --- | --- | --- | --- |
| [`tdd`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/tdd/SKILL.md) | Typed | Names the failing check, expected and actual results and the passing rerun. | pstack |

## Design

Decide what to build before you build it.

| Skill | Starts | Does | Source |
| --- | --- | --- | --- |
| [`reframe`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/reframe/SKILL.md) | Typed | Finds terms and examples from related fields and rewrites the request. | pstack |
| [`figure-it-out`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/figure-it-out/SKILL.md) | Typed | Builds a verifiable plan when no playbook fits. | pstack |
| [`sharpen`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/sharpen/SKILL.md) | Typed | Rewrites your prompt to ask for more depth: what an expert would also do, the material they would start from, and how to check the result. It does not do the task. | pstack |
| [`in-your-own-words`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/in-your-own-words/SKILL.md) | Typed | Restates your goal and the problem behind it before any work starts. | pstack |
| [`architect`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/architect/SKILL.md) | Typed | Compares ownership, caller knowledge and migration costs for hard-to-reverse designs. Writes the brief when another agent will build the design. | pstack |
| [`statechart`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/statechart/SKILL.md) | Typed | Checks a TLA+ model of a system that moves between states and draws it as a Mermaid statechart. Shows the shortest path to each state that breaks a rule. | pstack |
| [`mockup`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/mockup/SKILL.md) | Automatic | Shows a requested change in the real app and keeps the feature branch for follow-up work. | jstack |

## Hypothesize

Try several approaches at once and compare them.

| Skill | Starts | Does | Source |
| --- | --- | --- | --- |
| [`swarm`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/swarm/SKILL.md) | Typed | Starts N parallel workers on separate slices, then returns one report. | pstack |
| [`arena`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/arena/SKILL.md) | Typed | Compares independent candidates against a common rubric and reports ties. | pstack |

`swarm` and `arena` choose their models from `docs/models.md`. See [[Models and seats]].

## Prove

Show that the change works, with evidence you can rerun.

| Skill | Starts | Does | Source |
| --- | --- | --- | --- |
| [`blast-radius`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/blast-radius/SKILL.md) | Typed | Traces affected callers and provides a runnable reproduction for confirmed breaks. | pstack |
| [`benchmark-checklist`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/benchmark-checklist/SKILL.md) | Typed | Checks a measured number before anyone reports it or acts on it. | pstack |
| [`create-verification-skill`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/create-verification-skill/SKILL.md) | Typed | Writes a project skill that drives your app the way a user does, so agents can prove changes. | pstack |
| [`maintain-verification-skill`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/maintain-verification-skill/SKILL.md) | Typed | Brings that project skill back in line with the app. Opens at most one PR of proven corrections. | pstack |
| [`create-formal-verification-skill`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/create-formal-verification-skill/SKILL.md) | Typed | Proves one property of hard code, such as a race or a retry, with a model checker or proof tool. Writes a project skill that checks it again on each change. | pstack |
| [`maintain-formal-verification-skill`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/maintain-formal-verification-skill/SKILL.md) | Typed | Updates the formal model after the code changes. Says whether each failure is drift or a real bug. | pstack |

## Review

Get a second opinion before the change ships.

| Skill | Starts | Does | Source |
| --- | --- | --- | --- |
| [`review-loop`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/review-loop/SKILL.md) | Phrase: "review loop", "`<model>` loop", or "`<model>` loop review" (such as "neon loop", "sol loop", "sol loop review", "opus loop", "fable loop") | Gets review from the named model (defaulting to the `review-loop reviewer` seat) in a deterministic score-driven loop until `APPROVE` and the target score (9/10 by default, 10/10 on request) with zero blockers or shoulds. A PR that only changes documentation for people gets one round. Escalates on genuine dispute or stall. | tstack |
| [`no-prose`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/no-prose/SKILL.md) | Typed | Checks which instructions can be enforced, shortened or removed. | pstack |
| [`council`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/council/SKILL.md) | Phrase: "council" | Collects independent reviews and reports disagreements. Rechecks fixes when changes are authorized. | tstack |
| [`interrogate`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/interrogate/SKILL.md) | Typed | Has models from different vendors try to break a diff. Keeps only the findings a run proves. | pstack |
| [`no-comments`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/no-comments/SKILL.md) | Typed | Starts the `comment-sicko` agent to strip comments from a diff, then fixes the findings you accept. | pstack |

`review-loop`, `council`, and `interrogate` take their models from `docs/models.md`. See [[Models and seats]].

## Ship

Take the change to a pull request and through to merge.

| Skill | Starts | Does | Source |
| --- | --- | --- | --- |
| [`modernize`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/modernize/SKILL.md) | Phrase | Checks whether an old PR still belongs before updating it. | tstack |
| [`takeover`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/takeover/SKILL.md) | Phrase | Continues inherited work while preserving authorship and permission limits. | tstack |
| [`file-pr`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/file-pr/SKILL.md) | Phrase: "file a PR" | Opens a PR after branch review. Explains why the PR is needed and what it does. Written through `unslop` and `bro`. See [[PR descriptions]]. | tstack |
| [`babysit-pr`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/babysit-pr/SKILL.md) | Confirmed CI failure | Reproduces a failed job and privately verifies a correction before the owner publishes it. | tstack |
| [`leaving-pr-comments`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/leaving-pr-comments/SKILL.md) | Older instructions | Keeps feedback private and prevents PR comments, replies and GitHub reviews. | tstack |
| [`show-me-your-work`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/show-me-your-work/SKILL.md) | Typed | Keeps a TSV log with one row per decision on long or unattended runs, so a reviewer can follow the choices. | pstack |
| [`t3-workflows`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/t3-workflows/SKILL.md) | Typed | Authors, edits, runs, and debugs durable T3 Code workflows (`~/.t3/workflows/*.ts`). | t3code |
| [`project-lead`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/project-lead/SKILL.md) | Typed | Leads a long-running project. Assigns slices to builders, handles small tweaks with you, reviews the builders' PRs, merges the ones that pass and reports hourly. Typing it authorizes those merges, including PRs from existing threads you hand over or make it aware of. | jstack |
| [`handoff`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/handoff/SKILL.md) | Phrase: "hand this off" | Sends a workshop or mockup thread to the project's orchestrator. Confirms the goal with you, plans it, then sends the goal, plan and artifacts. Run it again after more changes to update the same work. | jstack |

The delivery owner checks CI and hands the ready PR to the project's orchestrator, which alone merges.

## Write

Make prose clear. Use these at any point.

| Skill | Starts | Does | Source |
| --- | --- | --- | --- |
| [`technical-writing`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/technical-writing/SKILL.md) | Typed | The writing standard for docs, READMEs, PR descriptions, and commit messages. | pstack |
| [`unslop`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/unslop/SKILL.md) | Typed | Removes signs of AI writing from text. | pstack |
| [`bro`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/bro/SKILL.md) | Typed | Restates the last message in plain words. | pstack |

## Learn

Make agents do better next time.

| Skill | Starts | Does | Source |
| --- | --- | --- | --- |
| [`reflect`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/reflect/SKILL.md) | Typed | Proposes updates to the active source. Edits only when requested. | pstack |
| [`correct`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/correct/SKILL.md) | Typed | Finds mistakes that agents keep repeating in a repository and makes each one impossible. Tries architecture, then types, then a lint, then a test, and writes docs last. | pstack |
