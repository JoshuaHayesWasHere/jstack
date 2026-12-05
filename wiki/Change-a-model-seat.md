Use this guide to change which model a skill uses for a role, such as an arena runner or a council member.

1. Open `~/repos/jstack/docs/models.md`.
2. Find the line for the role. For example:

	```
	council: antigravity/gemini-4-neon high, codex/gpt-6.2-sol high, antigravity/gemini-4-carbon medium
	```

3. Change the value. Each entry is `<provider>/<model> <effort>`.
	- The provider is a T3 Code provider instance: `claude`, `codex`, `cursor`, or `antigravity`.
	- To list the models a provider offers, ask an agent in T3 Code to call `orchestrator_capabilities`.
	- Keep the effort at `xhigh` or below. Gemini 4 Carbon goes up to `high`.
4. To fall back to the skill's default, delete the line.
5. Commit and push. The next session (and durable workflow runs that read `docs/models.md`) picks up the new value on its next run.

For every role and its default, see [[Models and seats]].
