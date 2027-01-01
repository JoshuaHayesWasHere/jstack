An agent that works unattended needs clear limits. A question it asks while you are away goes unread, so the limits must be written down before the run starts. jstack sets them in four places.

## Each mode grants only what it names

A mode lists what the agent may do without asking. When you request parallel work or an evaluation, the agent can start it without asking again. Workers inherit the task limits. [`full-send`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/full-send/SKILL.md) gets this task's PRs merged by the project's orchestrator, and never merges them itself. [`full-stop`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/full-stop/SKILL.md) may open a PR, which the orchestrator holds for your approval. Typing [`/project-lead`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/project-lead/SKILL.md) lets the lead merge that run's PRs, including existing ones you hand over or make it aware of, while its builders never merge. [`prototype`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/prototype/SKILL.md) may never open a PR. These actions need separate authorization in every mode: deploys, deleted data, a force-push to a shared branch, and messages to people outside the run.

One rule has no exception. No agent may disable, skip, or soft-fail a check to get a green result. A disabled check stops guarding every case, not only the one it blocked.

## Subagents get less than their parent

A mode often starts subagents to do parts of the work. Every subagent reads `docs/worker.md` first. It may not push, open a PR, or close a PR unless its brief grants that for a named branch or PR. It may never merge.

When `full-send` runs several PRs, each PR gets an owner subagent. The owner builds and pushes the change. The owner runs checks and retries and obtains independent review before opening the PR. The parent holds the only watcher and hands the PR to the project's orchestrator after the checks pass. The orchestrator merges it.

This flowchart shows one PR in a several-PR `full-send` run.

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 400}}}%%
flowchart TD
    brief("Parent briefs an owner: push and PR rights for one PR, never merge") --> build("Owner builds and pushes the change")
    build --> verify("Owner runs checks and requests independent review")
    verify --> ready("Owner opens the reviewed PR")
    ready --> watch("Parent holds the only watcher on the PR")
    watch --> hand("Parent hands the PR to the orchestrator")
    hand --> merge("Orchestrator merges")
```

In a `/project-lead` run, each builder has its own thread and watches its own PR. It sends questions and blockers to the lead, and the lead merges.

[Shared delivery](https://github.com/JoshuaHayesWasHere/jstack/blob/main/docs/delivery.md#merging) has one emergency fallback for an orchestrator that is sluggish or blocked. Even then, the builder does not merge.

## Questions go where you see them

A plain message at the end of an unattended run looks like a finished thread. jstack modes ask through the harness's question tool instead, so the thread shows that it waits for you. If no question tool exists, `full-send` leaves the PR open and starts its final message with the question.

## Deletion needs proof

The [`worktree-cleanup`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/worktree-cleanup.md) playbook deletes worktrees and caches. No mode's grant covers it, so it runs only when you ask for it by name.

Its audit script is careful about what it calls safe. A branch whose head is reachable from the base looks merged, but so does a branch that never had a commit of its own. The audit checks both reachability and the branch reflog. A merged PR with a matching branch name can belong to an earlier use of that name. Check the exact head before cleanup. Untracked files, a detached head, or a missing reflog all put the worktree in a bucket that needs your review.

## Earlier review

Three models from three providers reviewed these rules over four rounds. Each round fixed the findings that the files proved, then checked the fixes. The final scores were 9, 10, and 10 out of 10. [[Why reviews cross providers]] explains why the reviewers come from different providers.
