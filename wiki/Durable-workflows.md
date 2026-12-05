Durable workflows move multi-stage orchestration out of a chat thread's context window and into TypeScript files under `~/.t3/workflows/*.ts` that T3 Code's server replays durably on Effect v4.

## Why split skills from workflows

- **Keep interactive thinking in chat skills.** Exploration (`prototype`), design (`architect`, `sharpen`), and ad-hoc debugging belong in a live chat thread where you steer every turn.
- **Run repeatable, multi-stage pipelines in durable workflows.** Implementing in a worktree, running [`no-comments`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/no-comments/SKILL.md), looping through a score-driven [`review-loop`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/review-loop/SKILL.md), serializing heavy verification behind a pool lock, pausing at **Needs you** approval cards, and waiting on CI (`pullRequests.wait`) survive server restarts and cost zero orchestrator LLM tokens.

## Three-tier storage split

jstack is a public repository, so machine-local config and project-specific rules stay out of it:

| Layer | Location | Visibility | Holds |
| --- | --- | --- | --- |
| Portable agent brain | `~/repos/jstack` | Public | Skills (`direct-workflow`, `t3-workflows`, `review-loop`, modes), `docs/rules.md`, `docs/models.md`, and these wiki pages. |
| Machine-local workflows | `~/.t3/workflows/` (backed by your private dotfiles or infra repo) | Private | Live `*.ts` workflow definitions, watched repo paths, provider instance IDs for account rotation, and external coordinator prompts. |
| Per-repo contracts | Each repository (`AGENTS.md`, `t3.json`) | Per-repo | Project-specific style guides, verification commands, worktree setup scripts, and proof checklists. |

## Standard workflow set

| Workflow | Trigger | What it runs |
| --- | --- | --- |
| `issue-to-pr` | New issue with an opt-in label (or manual start) | Account rotation + failover, isolated worktree, draft PR, `no-comments`, score-driven `review-loop` (to 10/10), serialized `verify`, **Needs you** ship gate, zero-token CI wait, merge. |
| `direct-task` | [`direct-workflow`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/direct-workflow/SKILL.md) skill, `t3 workflow start`, or external MCP `t3_workflow` | Same pipeline for direct chat requests without an issue (`mode: "review"` pauses at **Needs you**; `mode: "ship"` auto-merges once checks pass). |
| `pr-babysit` | Non-draft PR opened (manually or outside `issue-to-pr` / `direct-task`) | Zero-token `pullRequests.wait` loop, bounded auto-fixes on CI failure or conflicts, and **Needs you** escalation. Draft PRs opened by `issue-to-pr` or `direct-task` are skipped on open because those parent workflows own their own CI wait and merge after marking the PR ready. |
| `arena` | Manual start | Parallel multi-model worktree fan-out (`Effect.all`), cross-vendor judge scorecard, **Needs you** winner pick, and grafting. |
| `worktree-hygiene` | Weekly schedule | Runs `scripts/worktree-audit.sh` and surfaces stale worktrees only when cleanup is needed. |

## Driving workflows

- **From a direct chat in T3 Code:** use [`direct-workflow`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/direct-workflow/SKILL.md) ("run through workflow" or "workflow full send").
- **From an external coordinator over MCP:** T3 Code exposes `t3_workflow` (`start`, `list`, `read`, `questions`, `signal`, `resume`, `cancel`) directly to outside MCP clients.
- **From a terminal or authoring new workflows:** see [`t3-workflows`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/t3-workflows/SKILL.md).

## Single source of truth for model seats

Workflows read `docs/models.md` for their implementer, reviewer, and arena seats. Updating a role in `docs/models.md` updates both interactive skills and durable workflows together. See [[Models and seats]] and [[Change a model seat]].
