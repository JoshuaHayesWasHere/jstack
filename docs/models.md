# jstack models

One line per role. Skills that read `pstack-models.mdc` read this file
instead. Delete a line to fall back to the skill's default. Edit by hand.

A value is `<provider>/<model> <effort>`. Providers are the T3 Code provider
instances: `claudeAgent` (Claude Code), `codex` (Codex), `cursor` (Cursor),
`antigravity` (Antigravity).
`inherit-parent` runs the role on the parent chat's model.

## Running a seat

Cap runtime effort at `xhigh`, or `high` for Gemini 4 Carbon, even when raising it for a difficult task.

Start **project-lead** builders with `t3_thread_launch` in their own worktree, with the
seat's provider, model and effort. A subagent or delegate cannot watch its PR. This
comes before every rule below and every table in `docs/harness/`. A lead in Antigravity
first reads "Project-lead runs" in `docs/harness/antigravity.md`.

For any other seat in T3, use `delegate_task` for GitHub publication reviews, background work, a separate checkout,
user-specified settings or a request for `delegate_task` by name. Check
`orchestrator_capabilities` once per thread. For remaining cases follow these rules.

1. If the seat's provider is the harness you are running in (`claudeAgent/` in
   Claude Code, `codex/` in Codex, `cursor/` in Cursor, `antigravity/` in
   Antigravity), spawn a native
   subagent with that model and effort, mapped by your harness file in
   `docs/harness/`. Antigravity's native subagents cannot pick a model and
   effort, so there only a seat on the session's own model and effort runs
   natively.
2. Otherwise, in T3 Code, call `orchestrator_capabilities` once, then
   `delegate_task` with that provider instance, model, and effort.
3. Outside T3 Code, run the seat on the session model and say so.
4. In T3, report a rejected or unavailable seat. Get approval before changing its model, provider or effort.

```
# defaults: 3
# budget: standard (high)
feature, refactoring: claudeAgent/claude-opus-5-6 medium
bug-fix: claudeAgent/claude-opus-5-6 medium
perf-issue: claudeAgent/claude-opus-5-6 medium
hillclimb: claudeAgent/claude-opus-5-6 medium
judgment and prose: antigravity/gemini-4-neon xhigh
arena runners: claudeAgent/claude-opus-5-6 medium, claudeAgent/claude-opus-5-6 medium, claudeAgent/claude-opus-5-6 medium
arena cross-judge pool: antigravity/gemini-4-neon medium, codex/gpt-6.2-sol medium, claudeAgent/claude-opus-5-5 medium
swarm workers: claudeAgent/claude-opus-5-6 medium
researcher: claudeAgent/claude-sonnet-5-6 high
interrogate reviewers: claudeAgent/claude-sonnet-5-5 high, antigravity/gemini-4-carbon medium, antigravity/gemini-4-neon medium
council: codex/gpt-6.3-astra high, antigravity/gemini-4-neon high, antigravity/gemini-4-neon high, claudeAgent/claude-sonnet-5-6 high, claudeAgent/claude-sonnet-5-6 high
review-loop reviewer: codex/gpt-6.3-astra high
```

The cross-judge pool lists a non-Claude seat first, because Arena's judge
must come from a vendor other than the parent chat's.
