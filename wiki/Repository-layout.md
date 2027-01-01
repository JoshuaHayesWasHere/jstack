## Files

| Path | Holds |
| --- | --- |
| `skills/<name>/` | One folder per skill, all at one level. Skills open each other by relative path. |
| `playbooks/<title>.md` | The playbooks. See [[Playbooks]]. |
| `agents/comment-sicko.md` | The comment reviewer that [`no-comments`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/no-comments/SKILL.md) starts. |
| `agents/web-fetch.md` | The web reader. It replaces Claude Code's built-in `web-fetch` agent and sets its model, effort and tools. |
| `hooks/<script>`, `hooks/hooks.json` | Hook scripts, and the event and matcher each runs on per harness. |
| `docs/rules.md` | Shared rules that the three in-thread modes read first. |
| `docs/subagents.md` | Rules for starting subagents. |
| `docs/worker.md` | Instructions for each worker. |
| `docs/delivery.md`, `docs/ci.md` | Shared PR steps and the procedure for pending or incomplete checks. |
| `docs/models.md` | The model for each role. See [[Models and seats]]. |
| `docs/orchestrators.example.md` | The published template for the orchestrator map. |
| `docs/orchestrators.md` | The live map from each project to its orchestrator thread. Not tracked, because it names private projects. |
| `docs/harness/` | Maps pstack's Cursor names to Claude Code, Codex, Cursor, and Antigravity. |
| `scripts/worktree-audit.sh` | Sorts worktrees into cleanup buckets. |
| `scripts/publish-wiki` | Copies `wiki/` to the GitHub wiki. |
| `scripts/codex-trust-hooks.mjs` | Trusts the Codex hooks that `install` wrote. |
| `wiki/` | The source of these pages. |
| `settings.example.json` | The published settings template. |
| `settings.json` | The live settings. Not tracked, because it names private config paths. |
| `UPSTREAM.md` | Source commits and every local change. |
| `licenses/` | The MIT licenses for pstack, tstack, and t3code. |
| `install` | Links everything into place. |

To count the skills, run `ls ~/repos/jstack/skills | wc -l`.

## What `install` links

| Source | Link |
| --- | --- |
| `settings.json` | `~/.claude/settings.json` |
| `~/.claude/settings.json` | `settings.json` in `~/.claudius` |
| `~/.claude/skills`, `~/.claude/agents` | `skills` and `agents` in `~/.claudius` |
| `skills/<name>/` | `~/.claude/skills/<name>` for Claude Code, `~/.agents/skills/<name>` for Codex, and `~/.gemini/config/skills/<name>` for Antigravity |
| `agents/<name>.md` | `~/.claude/agents/<name>.md` and `~/.cursor/agents/<name>.md` |
| `hooks/hooks.json` | Hook entries in `~/.claude/settings.json`, `~/.codex/hooks.json`, `~/.cursor/hooks.json`, and `~/.gemini/config/hooks.json` |

Cursor reads both `~/.claude/skills` and `~/.agents/skills`.

## Installer behavior

- It copies `settings.example.json` to `settings.json` when `settings.json` is missing.
- It removes its own dead links in the skill and agent folders before it links. Its own links are the ones it writes: `<folder>/<name>` to `skills/<name>` or `agents/<name>` in this checkout.
- It never replaces a real file or folder, or a broken link in a skill or agent folder that is not its own. It prints `conflict` and skips that path.
- `--dry-run` prints the changes without making them. A second run reports any remaining conflicts and otherwise prints nothing.
- It rewrites only the hook entries it owns, and trusts its own Codex hooks, since Codex skips an untrusted hook without a word.
