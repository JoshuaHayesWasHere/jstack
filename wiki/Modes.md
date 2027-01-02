The three modes read `docs/rules.md` before their first step. PR work defaults to `full-stop`. Only explicit authorization to merge this change selects `full-send`. The project's orchestrator does every merge, in every mode. Typing `/project-lead` lets the lead merge that run's PRs, including its own and any existing ones you hand over or make it aware of. Its builders stay on `full-stop`.

For a preview of an existing app change, ask for a **mockup**. The agent edits the app on a feature branch, compares the same screen before and after, and returns a screenshot or working preview. The branch stays available for further edits. Only an explicit request to use the prototype skill starts disposable experiments.

In a T3 workshop, approving the design alone keeps the preview open. Asking the workshop to hand it off for implementation lets the orchestrator merge once checks pass, unless you hold the merge. The workshop settles after sending. See [[Ship a change]] for release approvals.

| | [`prototype`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/prototype/SKILL.md) | [`full-stop`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/full-stop/SKILL.md) | [`full-send`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/full-send/SKILL.md) |
| --- | --- | --- | --- |
| Phrase | `$prototype` or `/prototype` | "full stop" | "full send" |
| Purpose | Explore a vague or open request | Build one change to a ready PR | Build one change that the orchestrator merges |
| Branches | `proto/<slug>/<route>`, one per route, cut from your current branch | One feature branch | One feature branch |
| Opens a PR | Never | Yes | Yes |
| Merges | Never | Never. The orchestrator merges after you approve | Never itself. The orchestrator merges when the shared readiness gate passes |
| Playbooks | [investigation](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/investigation.md), [prototype](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/prototype.md), [runtime-forensics](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/runtime-forensics.md), [trace-forensics](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/trace-forensics.md), [eval](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/eval.md), [multi-phase-plan](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/multi-phase-plan.md) | [bug-fix](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/bug-fix.md), [feature](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/feature.md), [refactoring](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/refactoring.md), [perf-issue](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/perf-issue.md), [hillclimb](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/hillclimb.md), [visual-parity](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/visual-parity.md), [authoring-a-skill](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/authoring-a-skill.md) | Same as `full-stop` |
| Ends with | A route report, then a question: throw away, harvest, or promote | PR link, head, proof, review outcome, orchestrator thread | The same, plus decisions. The orchestrator reports the merge commit |
| Source | [`skills/prototype/SKILL.md`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/prototype/SKILL.md) | [`skills/full-stop/SKILL.md`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/full-stop/SKILL.md) | [`skills/full-send/SKILL.md`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/full-send/SKILL.md) |

This flowchart shows a `prototype` run and the three answers you can give for each route.

```mermaid
flowchart TD
    req("Vague or open request") --> routes("Two or more routes, each on its own proto/ branch")
    routes --> report("Route report with a recommendation")
    report --> throw("Throw away: delete the branch")
    report --> harvest("Harvest: keep it for parts")
    report --> promote("Promote: continue with full-stop or full-send")
```

The [session-pickup](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/session-pickup.md) and [pause-safely](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/pause-safely.md) playbooks run in any mode. The [worktree-cleanup](https://github.com/JoshuaHayesWasHere/jstack/blob/main/playbooks/worktree-cleanup.md) playbook runs only when you ask for it by name.

## Rights each mode has

| Action | `prototype` | `full-stop` | `full-send` |
| --- | --- | --- | --- |
| Commit and push its own branches | Yes | Yes | Yes |
| Force-push its own branch with `--force-with-lease` | No | Yes | Yes |
| Run tests, the app, browsers, and screenshots without asking | Yes | Yes | Yes |
| Open a PR | No | Yes | Yes |
| Merge a PR or enable auto-merge | No | No | No. The orchestrator does |
| Delete branches or worktrees | Only after you answer | No | No |
| Disable or skip a check | No | No | No |
| Deploy, delete data, message people outside the run | Asks first | Asks first | Asks first |

## Shared steps in `full-stop` and `full-send`

Both modes read [delivery.md](https://github.com/JoshuaHayesWasHere/jstack/blob/main/docs/delivery.md). For watcher notifications, quota limits and pending or incomplete checks, use the [CI procedure](https://github.com/JoshuaHayesWasHere/jstack/blob/main/docs/ci.md). For an old PR, use `modernize` to decide whether the goal still applies. Use `takeover` for an explicit transfer of ownership. Neither grants permission to merge, except that work you hand to a project lead or make it aware of joins its run.

1. Pick the playbook.
2. Finish the change with the playbook's steps. Run [`no-comments`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/no-comments/SKILL.md) on the diff.
3. Prove every change.
4. Push the branch and finish review from [`review-loop`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/review-loop/SKILL.md). Add [`interrogate`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/interrogate/SKILL.md) for a contested design.
5. File the PR with [`file-pr`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/file-pr/SKILL.md). See [[PR descriptions]] for the shape.
6. Check CI on the reviewed head. Use [`babysit-pr`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/babysit-pr/SKILL.md) only for a failed job. Keep PR discussion empty.
7. Hand the PR to the project's orchestrator. It merges a `full-send` PR without asking you again, and holds a `full-stop` PR for your approval.
8. Report.

This flowchart shows the shared steps and where the two modes part after the handover to the orchestrator.

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 400}}}%%
flowchart TD
    s1("1. Pick the playbook") --> s2("2. Finish the change, run no-comments")
    s2 --> s3("3. Prove every change")
    s3 --> s4("4. Review with review-loop")
    s4 --> s5("5. File the PR with file-pr")
    s5 --> s6("6. Check CI and repair confirmed failures")
    s6 --> gate{"Shared readiness gate passes"}
    gate --> hand("7. Hand the PR to the orchestrator")
    hand --> s8("8. Report")
    hand -->|full-stop| hold("Orchestrator waits for your approval")
    hand -->|full-send| merge("Orchestrator merges")
    hold --> merge
```

## Shared readiness gate

Both modes use the [shared readiness gate](https://github.com/JoshuaHayesWasHere/jstack/blob/main/docs/delivery.md#readiness-gate). The orchestrator merges only when all of these are true on the latest commit:

- The proof covers every change in the diff. An independent reviewer approved the current commit. On T3 GitHub builds, that commit has a successful `t3/review` status.
- Repository-required jobs have run and passed. Missing, pending or incomplete results block delivery. A review status alone cannot establish this.
- Enforced approval requirements are met. No blocking feedback remains.
- No human review still requests changes.
- The target can merge cleanly, all branch rules pass and the checks cover interactions with incoming changes. Unrelated updates leave the reviewed commit intact.

## Who merges

Only the project's orchestrator merges. Builders never do. If the orchestrator is sluggish or blocked, you or a coordinating thread that did not build the PR may merge it as an emergency fallback. The gate still applies, and the merge goes in the project's status record with its reason. See [Merging](https://github.com/JoshuaHayesWasHere/jstack/blob/main/docs/delivery.md#merging).
