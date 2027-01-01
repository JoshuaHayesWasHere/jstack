# jstack harness map

For Cursor tools and paths in pstack skills, use the mappings below and the adapter for your harness.

- Claude Code: [claude-code.md](claude-code.md)
- Codex: [codex.md](codex.md)
- Cursor: [cursor.md](cursor.md). pstack skills already use Cursor names, so it only covers models.
- Antigravity: [antigravity.md](antigravity.md)

`<jstack>` is `~/repos/jstack`. Every skill lives flat in `<jstack>/skills/<name>/`.

## Names this install changes

| A skill says | In jstack |
| --- | --- |
| `<pstack>`, or a path under the pstack plugin | `<jstack>` |
| `~/.cursor/rules/pstack-models.mdc`, or `/setup-pstack` | [`<jstack>/docs/models.md`](../models.md). Read it before you pick a model. Edit it by hand to change a role. There is no setup skill. |
| The Subagents section of the **poteto-mode** skill | [`<jstack>/docs/subagents.md`](../subagents.md) |
| **poteto-mode**, as the mode that runs playbooks | One of jstack's three modes: **prototype** (explore on throwaway branches), **full-stop** (PR, never merged), or **full-send** (PR, merged by the project's orchestrator). Their shared rules are [`<jstack>/docs/rules.md`](../rules.md). |
| A playbook, such as `session-pickup` or `bug-fix` | `<jstack>/playbooks/<title>.md`. [`rules.md`](../rules.md) says which mode runs it. Use **full-send** for shipping, **file-pr** for publication and **babysit-pr** only for failed CI. Autonomous run, Autopilot-full, and Autopilot-stack are folded into **full-send** and **full-stop**. |
| `subagent_type: "poteto-agent"`, or a brief that starts with `Read <path>/worker.md` | A general subagent whose brief opens with `Read <jstack>/docs/worker.md before anything else.` |
| `subagent_type: "comment-sicko"` | The `comment-sicko` agent, installed from `<jstack>/agents/comment-sicko.md`. |
| `/deslop` | Not installed. Use **unslop** for prose and **no-comments** for code, and say so in one line. |
| `control-ui`, `control-cli`, or "the control skill" | The project's `verify-*` skill when it has one, otherwise the harness's browser, computer-use, or shell tools. |
| Cursor's `/loop` command | For pending PR checks follow the [CI wait procedure](../ci.md). For other work use a background command or monitor the harness offers. Never use a sleep loop. |
| Anything else from `cursor-team-kit` | Not installed. Skip the step and say so in one line. |
| **figure-it-out** | Use the installed **figure-it-out** skill. |
| **automate-me**, **typescript-best-practices**, **poteto-help** | Not installed. Skip the reference and say so in one line. |

## Models from other vendors

See "Running a seat" in [`docs/models.md`](../models.md). Its **project-lead** builder and required `delegate_task` cases come before the model tables in the harness files.
