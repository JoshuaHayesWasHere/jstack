# pstack skills in Antigravity

pstack skills use Cursor names. In Antigravity, map each one with the tables
below. If a Cursor field has no row, drop it and say so. Never pass a field or
value the tool schema rejects.

## Tools

| Cursor | Antigravity |
| --- | --- |
| `Task` | `invoke_subagent` with `TypeName: "self"`, a short `Role`, and the brief as `Prompt`. |
| `AskQuestion` | `ask_question`. Without it, ask in plain text. |
| Open a todolist, or copy steps into the todolist tool | Keep the list in your reply and update it at each phase. |
| Run another pstack skill (`/name` or "the **name** skill") | Read `~/repos/jstack/skills/<name>/SKILL.md` and follow it. |
| `Grep`, `Glob` | `rg` and `fd` through `run_command`. |

## Subagent fields

| Cursor | Antigravity |
| --- | --- |
| `subagent_type: generalPurpose` | `invoke_subagent` with `TypeName: "self"`. |
| `subagent_type: "comment-sicko"` | `TypeName: "self"`, after the worker header include `Read ~/repos/jstack/agents/comment-sicko.md and act as that agent.` |
| `readonly: true` | Say "do not edit files" in the brief, and check `git status` afterward. |
| `environment: "cloud"` | `Workspace: "branch"`. Name the branch or commit the worker checks out. |
| `environment: "local"` | Omit `Workspace`. |
| `run_in_background`, `resume`, `file_attachments` | Omit, send the current decision, remaining work and evidence paths. Follow T3 routing when available. |

## Models

`invoke_subagent` takes only `Model: "inherit"`, `"flash_lite"`, `"flash"`, or
`"pro"`, with no effort. Run seats from [`docs/models.md`](../models.md) as its
"Running a seat" section says:

| models.md value | Antigravity |
| --- | --- |
| `antigravity/<model> <effort>` naming the session's own model and effort | `invoke_subagent` with `Model: "inherit"`. |
| Any other `antigravity/` seat, or a `claudeAgent/`, `codex/`, or `cursor/` seat | T3 Code's `delegate_task` with that provider. Outside T3 Code, the session model, and say so. |
| `inherit-parent` | `Model: "inherit"`. |

## Paths

| Cursor | Antigravity |
| --- | --- |
| `.cursor/skills/`, `~/.cursor/skills/` | `.agents/skills/`, `~/.gemini/config/skills/` (jstack links its skills there). |
| `.cursor/rules/*.mdc`, always-applied rules | `AGENTS.md` or `GEMINI.md`, and `~/.gemini/AGENTS.md` for every project. |
| Transcripts in `~/.cursor/projects/<slug>/agent-transcripts/` | `~/.gemini/antigravity-cli/conversations/<id>.db`, one SQLite file per conversation, with its files in `~/.gemini/antigravity-cli/brain/<id>/`. Find this workspace's with `rg -l --binary <workspace path>`, and read only those. |

## Project-lead runs

Lead a **project-lead** run from a T3 Code thread. The lead's own model does not
change the seats in [`docs/models.md`](../models.md). In a run, the table below
overrides the Tools, Subagent fields and Models tables above.

T3 Code loads most of its tools on demand. Find one with its `tool_search` and
run it with its `tool_call`. Only call a tool missing after searching for its
exact name.

| The skill needs | Use | Never |
| --- | --- | --- |
| A builder | `t3_thread_launch`. Typing `/project-lead` is the user's request for these threads. | `invoke_subagent`, `swarm`, `run_workflow` |
| A researcher, reviewer or integration worker | `delegate_task` | `swarm`, even for the `swarm workers` seat |
| The hourly automation | `schedule_task` with `bindToCurrentThread: true` | The built-in `automation` skill or `schedule` tool. Its automations start disabled and open a fresh conversation. |
| Your thread ID, for builder briefs | `parentThreadId` from `orchestrator_capabilities` | |

If `t3_thread_launch` or `schedule_task` is missing, stop and tell the user the
run needs T3 Code.

## Cursor-only features

Antigravity has no Cursor Automations, Bugbot, or cloud agents. When a step
needs one, write `Skipped in Antigravity: <step>. <reason>.` and go on. Keep PR feedback private.
T3 Code's `schedule_task` is not a Cursor Automation, so never skip a step that
asks for a T3 automation.

Antigravity has its own `swarm` tool. "The **swarm** skill" means
`~/repos/jstack/skills/swarm/SKILL.md`, never that tool.
