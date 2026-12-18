### Authoring or modifying a skill

**You own the skill's voice.**

1. Use the harness's skill-authoring skill: `anthropic-skills:skill-creator` in Claude Code, `skill-creator` in Codex, `create-skill` in Cursor, `agy-customizations` in Antigravity.
2. In jstack run `bash tests/catalog.test.sh` and `bash tests/skill-groups.test.sh`. Elsewhere validate frontmatter and references with the project’s tools.
3. For routing changes check an intended request and a near miss such as a quoted trigger. For a changed instruction, exercise the behavior it should alter on a fresh task. Use [eval](eval.md) when competing versions need comparison. Check the full path of files the agent must read.
4. Run **Opening a PR**.

When in doubt, delete. Keep only prose that changes a decision. Tell it to do the thing and skip the reason. Explain only when the rule is confusing without one. Match tone to scope. Point at structural sources (types, READMEs, config) per the **encode-lessons-in-structure** principle skill. Delegate to other skills by path. Don't restate. A workflow you keep hitting but isn't captured → propose a new skill.

**Reply:** summary of the skill, key design decisions, validation notes.
