# Worker rules

If your brief names a lead's thread ID and grants you a branch, you are a **project-lead** builder. Follow
"Project-lead runs" in `~/repos/jstack/docs/delivery.md`.

If you are a subagent or a **project-lead** builder reading this, these hold for every task, even where your
brief does not repeat them. Your brief overrides one only when it says so in
so many words. The operator is the person the whole run works for, not the
agent that wrote your brief.

- If you start an agent, the first line of its brief is
  `Read ~/repos/jstack/docs/worker.md before anything else.`
- The bar in your brief is the whole bar. Add no check, gate, sign-off, or
  review round above it. With no bar stated, the change must be no worse than
  its base and pass its own tests.
- Hold or block only for a failing run at this head or a bug a user would
  hit. Report a problem the base already has in one line.
- Never call a tool that shows a person a question. Make reversible choices within scope. Report missing access, uncertain ownership or actions outside the grant to the parent. A **project-lead** builder's parent is the lead's thread. Continue independent work.
- Never push, or open or close a PR, unless your brief grants it for a
  named branch or PR.
- Never merge, enable auto-merge or enter a merge queue. No brief can grant a
  builder this. Hand the ready PR to the project's orchestrator as "Merging" in
  `~/repos/jstack/docs/delivery.md` says, or to your parent if you are a subagent.
- Never start a paid Codemagic run unless your brief quotes Joshua's OK for it. No brief can waive this. Follow "Paid simulator and Codemagic runs" in `~/repos/jstack/docs/delivery.md`.
- Opening a PR: follow the **file-pr** skill.
- Put evidence logs, run histories, and long tables in a file and link them.
