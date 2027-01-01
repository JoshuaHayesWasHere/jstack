# Upstream

jstack vendors skills from three MIT-licensed repos. Their licenses are in
[`licenses/`](licenses/). To update, diff each upstream path between the
recorded commit and its latest, port the changes by hand, then record the new
commit here.

| Source | Commit | Date |
| --- | --- | --- |
| [cursor/plugins](https://github.com/cursor/plugins), `pstack/` (Lauren Tan) | `e1cc03121a0e71129a4fb730d7c5528a0a3e43c8` | 2026-11-16 |
| [t3dotgg/tstack](https://github.com/t3dotgg/tstack) (Theo Browne) | `11e37a74d0a6868c121cd0910ab2b3bd9873b92a` | 2026-11-11 |
| [pingdotgg/t3code](https://github.com/pingdotgg/t3code), `skills/t3-workflows/` | `bc0f04da94` (`v0.1.13`) | 2026-11-26 |

These are the original import points. Later selective ports use these revisions.

| Source | Revision | Adapted material |
| --- | --- | --- |
| [pstack](https://github.com/cursor/plugins/tree/6ddd43568b1b1629fa4a51a7e834324e8fae88eb/pstack) | `6ddd43568b1b1629fa4a51a7e834324e8fae88eb` | eval, no-prose, reframe, figure-it-out, worker split and selected guidance on evidence, writing, tests, design alternatives, recovery and principles |
| [tstack](https://github.com/t3dotgg/tstack/tree/b4260d887cf22bd26617cdf86847138577d46414) | `b4260d887cf22bd26617cdf86847138577d46414` | modernize, takeover, catch-up checks in session pickup, delivery and review simplification |

## What came from where

| Here | Upstream |
| --- | --- |
| `skills/<name>/`, 29 skills plus 24 `principle-*` | `pstack/skills/<name>/` |
| `skills/{full-send,full-stop,file-pr,babysit-pr,leaving-pr-comments,council,modernize,takeover,review-loop}/` | `tstack/skills/<name>/` (`review-loop` adapted from `sol-loop`) |
| `skills/t3-workflows/` | `pingdotgg/t3code/skills/t3-workflows/` |
| `agents/comment-sicko.md` | `pstack/agents/comment-sicko.md` |
| `playbooks/*.md`, 16 playbooks | `pstack/skills/poteto-mode/playbooks/` (not `babysit`, `shipping`, `opening-a-pr`, `autonomous-run`, `autopilot-full`, `autopilot-stack`) |
| `scripts/worktree-audit.sh` | `pstack/skills/poteto-mode/scripts/worktree-audit.sh` |
| `docs/rules.md`, `docs/subagents.md`, `docs/worker.md` | `pstack/skills/poteto-mode/SKILL.md` and `worker.md`, adapted |
| `docs/harness/claude-code.md` | `harness/pstack/claude-code/docs/harness/claude-code.md` |

## Local changes

- The T3 workflow API examples live in `skills/t3-workflows/references/authoring.md`.

- Keep the harness map link only where a standalone skill needs Cursor translations.
- Every skill's frontmatter gets `metadata.group` and `metadata.group-order`,
  its group from the README's skill table, for T3 Code's `/` menu.
- `docs/harness/claude-code.md` maps to this install: paths, no `pstack:`
  prefix, `docs/models.md` in place of `setup-pstack`, and cross-provider seats
  through T3 Code.
- `docs/harness/README.md`, `docs/harness/codex.md`, `docs/models.md`, and
  `docs/subagents.md` are jstack's own. `docs/subagents.md` adapts the
  Subagents section of `poteto-mode`.
- `file-pr` holds the PR description standard for every repo, modeled on T3
  Code maintainer PRs. Explain the problem and change. Keep review fixes in
  commit messages. It applies `unslop` and `bro` by path. `full-send`, `full-stop`,
  `babysit-pr`, `review-loop`, `technical-writing`, and `docs/rules.md` point at
  it instead of restating parts of it.
- Em dashes are replaced in `create-verification-skill` and
  `maintain-verification-skill`.
- `poteto-mode` is merged into the modes. Its rules, principles index,
  autonomy and permissions live in `docs/rules.md`. Parents read `docs/subagents.md`
  and workers read `docs/worker.md`. Both PR modes share `docs/delivery.md`,
  with waiting and recovery in `docs/ci.md`. Multi-PR rules live in
  `skills/full-send/references/multiple.md`.
- `architect` adds a section on writing the brief for the agent that builds the design,
  adapted from [Getting the most out of Opus 5.6](https://claude.dev/blog/getting-the-most-out-of-opus-5-6/).
- `skills/prototype/` is jstack’s mode for exploration on `proto/` branches.
- `skills/project-lead/` is jstack's own. It runs builders under `full-stop` and merges their PRs.
- `skills/handoff/` and `docs/orchestrators.example.md` are jstack's own.
- Only a project's orchestrator merges. Upstream's `full-send` merged its own PR. Here it
  hands the PR over. `docs/delivery.md` has the rule and its emergency fallback.
- `skills/t3-workflows/` is ported from `pingdotgg/t3code` with `metadata.group:
  Ship` added and em dashes replaced.
- `review-loop` replaces its fixed 3-round budget with a deterministic 1-10
  score and `APPROVE` convergence gate (9/10 by default, 10/10 on request, zero blockers
  and zero shoulds). Review finishes on the pushed branch before filing.
- Playbooks: Cursor names replaced (`/loop`, the control skill, model slugs,
  transcript paths, `create-skill`), and mode handoffs added.
- `arena`, `swarm`, `interrogate` (through arena), `council`, and `review-loop`
  (adapted from upstream `sol-loop` to be model-agnostic, defaulting to GPT-6.3 Astra via `docs/models.md`)
  read their seats from `docs/models.md`, with cross-provider seats through T3
  Code's `delegate_task`.
- `scripts/worktree-audit.sh` searches Claude Code, Codex, Cursor, and
  Antigravity transcripts. It holds untracked files (`hold-untracked`), requires base reachability and branch history for `safe`, and reads the branch reflog so a branch
  that never had a commit of its own is `no-commits`, not merged. The worktree-cleanup playbook runs only when the user asks.
- `docs/harness/cursor.md` and `docs/harness/antigravity.md` are jstack's own. `docs/models.md` has one
  "Running a seat" rule that arena, swarm, and the adapters point at.
- `full-send`'s condensed autopilot section keeps upstream's rule that a
  disabled or soft-failed check always comes out.
- Not brought over: the rest of `poteto-mode` (`references/bugbot-triage.md`,
  `scripts/watch-pr`, `bootstrap.ts`), `poteto-help`, `setup-pstack`, `automate-me`,
  `ketchup-video`, `make-bot-ui`, `typescript-best-practices`, `poteto-agent`,
  the benny automations and the destructive actions in tstack's `catch-up`.
