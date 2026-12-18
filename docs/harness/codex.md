# pstack skills in Codex

pstack skills use Cursor names. In Codex, map each one with the tables
below. If a Cursor field has no row, drop it and say so. Never pass a field or
value the tool schema rejects.

## Tools

| Cursor | Codex |
| --- | --- |
| `Task` | Use native `spawn_agent` and `wait_agent` when eligible. Follow [model routing](../models.md#running-a-seat) in T3. |
| `AskQuestion` | Use the available question tool, including `request_user_input_async`. If none exists, ask in plain text. |
| Open a todolist, or copy steps into the todolist tool | `update_plan`. |
| Run another pstack skill (`/name` or "the **name** skill") | Read `~/repos/jstack/skills/<name>/SKILL.md` and follow it. |
| `Grep`, `Glob` | `rg` and `fd` in the shell. |

## Subagent fields

| Cursor | Codex |
| --- | --- |
| `subagent_type: generalPurpose` | A default `spawn_agent`. |
| `subagent_type: "comment-sicko"` | After the worker header, tell the agent `Read ~/repos/jstack/agents/comment-sicko.md and act as that agent.` |
| `readonly: true` | Say "do not edit files" in the brief, and check `git status` afterward. |
| `environment: "cloud"` | Request worktree isolation through the harness. Name the intended base. |
| `run_in_background`, `resume`, `file_attachments` | Omit, send the current decision, remaining work and evidence paths. Follow T3 routing when available. |

## Models

Follow [Running a seat](../models.md#running-a-seat) for model and T3 routing.
Use native `spawn_agent` only for eligible Codex work.

## Paths

| Cursor | Codex |
| --- | --- |
| `.cursor/skills/`, `~/.cursor/skills/` | `~/.agents/skills/` |
| `.cursor/rules/*.mdc`, always-applied rules | `AGENTS.md` |
| Transcripts in `~/.cursor/projects/<slug>/agent-transcripts/` | `~/.codex/sessions/`. Read only sessions whose working directory is this workspace. |

## Cursor-only features

Codex has no Cursor Automations, Bugbot, or cloud agents. When a step needs
one, write `Skipped in Codex: <step>. <reason>.` and go on. Keep PR feedback private.
