---
name: file-pr
description: File a pull request that explains why the change is needed and what it does. Use when the user asks to file, open, or create a PR.
metadata:
  group: Ship
  group-order: "8"
---

# File PR

Before filing, check whether a PR for this branch already exists. Review the
diff locally against the base branch (usually `origin/main`) to make sure its
contents match the goal. Push the branch and finish all review rounds and
verification on that head before opening any PR, including a draft.
Once open, limit edits to the
[review-loop correction procedure](../review-loop/SKILL.md#1-scope).
Report review feedback to the user for follow-up.

In T3, check for a successful `t3/review` commit status on the current GitHub head before creating a PR, including through MCP. If missing, return to the independent review step.

Use this format in every repo. Include required issue links under Problem
and any required scope details under Change. Follow the repo's title
convention.

## Writing

Read [unslop](../unslop/SKILL.md) and [bro](../bro/SKILL.md) before you
draft. Apply both to the title and every line of the body. Problem and
Change get the strictest bro pass: one person telling another what went
wrong and what is different now, with no jargon. Before you submit, reread
the whole body against unslop's list. Em dashes are out (unslop rule 13), and
the `no-em-dash` hook blocks a `gh` or `git` command that sends one.

## Title

PR titles usually become commit messages. Write a conventional commit
(`type(scope): ...`) unless the repo's history uses something else. Look at
recently merged PRs. Write the title from the final diff. Never reuse a
truncated request, run label or generic issue title. Describe what the user
now sees or gets.

BAD

> ❌ perf(server): negotiate permessage-deflate on the websocket

GOOD

> ✅ perf(server): cut websocket frame size by 70%+ with gzipping

> ✅ feat(web): resolved review conversations fold into avatars on their diff line

## Body

Always start with T3 Code's two headings in this order. Write one short
paragraph under each.

1. `## Problem` explains why the PR is needed. Who ran into what problem?
2. `## Change` explains what the PR does. What happens now and how does it
   solve the problem?

Use `## Verification` for required checks and before-and-after proof. Give
observed results and any gaps. When the repository requires a dev verdict,
report what ran and the evidence, or explain exactly why it was blocked,
skipped or unnecessary. Never substitute a pending note for a verdict.
Report a Codemagic run that lacks Joshua's OK as skipped, with the note from "Paid simulator and Codemagic runs" in `~/repos/jstack/docs/delivery.md`.
Keep local paths private. Use pinned, accessible proof links when required.
Omit the section when none apply.
Use no other body headings.

Keep review history, scores, findings, commit SHAs and process notes out
of the entire body and PR comments. In each review fix commit, say in plain
words what you fixed and why.

For visual changes, follow [media evidence](references/media.md). PR delivery
includes uploading privacy-checked screenshots to the repository's designated
host and linking them under `## Verification` without asking again.

## Footer

When the repository asks for attribution, end with the public model name and harness that made the changes, for example
`Created with <model> in <harness>.` Include subagent models that wrote part
of the change. Use the model name the harness reports. If model identity is
unavailable, name the harness without guessing a model.

## Before you submit

Check the title, description, quotes, and attachments for secrets and private
details. Never include the user's private email address or a machine
hostname. Look at every screenshot for them too: window titles, terminal
prompts, and file paths.

Open the PR ready for review using the harness PR tool when available. With GitHub CLI write the body to a file and pass it with `--body-file`. If creation times out, check for an existing PR on the branch before retrying. If `gh pr create` fails because the
GraphQL rate limit is used up, open it through REST with
`gh api repos/<owner>/<repo>/pulls -f title=... -f head=... -f base=... -F body=@<file>`.
The delivery owner checks CI and hands the ready PR to the project's orchestrator, which alone merges.
Use `babysit-pr` only for a confirmed CI failure on this head. Never post
PR comments, inline replies or GitHub reviews. Report feedback in chat.
