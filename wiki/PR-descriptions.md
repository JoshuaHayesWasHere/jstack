Every pull request an agent opens follows the shape that [`file-pr`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/file-pr/SKILL.md) sets, in every repository. The [`full-stop`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/full-stop/SKILL.md) and [`full-send`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/full-send/SKILL.md) modes file their PRs with it. This page describes that shape. The skill is the source, so when the two disagree, the skill wins.

A description explains why the PR is needed and what it does.

## Repository rules

- Include required issue links under Problem and any required scope details under Change.
- When the repository's title convention differs, the agent follows the repository.

## Voice

The agent reads [`unslop`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/unslop/SKILL.md) and [`bro`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/bro/SKILL.md) before it drafts, and applies both to the title and to every line of the body.

- The Problem and Change paragraphs get the strictest `bro` pass. They read like one person telling another what went wrong and what is different now, with no jargon.
- The agent rereads the whole body against the `unslop` list before it submits.
- Em dashes are not allowed. The `no-em-dash` hook blocks a `gh` or `git` command that sends one.

## Title

The title is a conventional commit, `type(scope): ...`, unless the repository's merged PRs use another style. Read the final diff and describe what the user now sees or gets. Never reuse a truncated request, run label or generic issue title.

| Bad | Good |
| --- | --- |
| `perf(server): negotiate permessage-deflate on the websocket` | `perf(server): cut websocket frame size by 70%+ with gzipping` |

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
Keep local paths private. Use pinned, accessible proof links when required.
Omit the section when none apply.
Use no other body headings.

Keep review history, scores, findings, commit SHAs and process notes out
of the entire body and PR comments. In each review fix commit, say in plain
words what you fixed and why.

If the repository asks for attribution, end with the public model and harness names. Never guess a model.

## Evidence

- Link to the before and after screenshots or recordings under `## Verification`. Authorization to deliver the PR covers uploading safe screenshots to the repository's designated host and linking them without asking again. Recordings still require explicit permission for the destination and contents.
- Before uploading, inspect screenshots for private details and secrets. Recapture or redact sensitive content and check again. Anyone with the link can view a secret GitHub gist. Keep evidence local and report the gap if it cannot be shared safely or lacks an authorized destination.
- The agent captures evidence from the real app at the final head commit. If a later push changes what the evidence shows, the agent captures it again and updates the description.
- Images and videos go to hosting that GitHub can reach, never into the repository. The usual host is a secret gist, with each file linked at a URL pinned to the gist commit.
- When the harness preview window cannot be captured, the agent uses headless Playwright with saved storage state.

## Before the agent submits

- The agent checks the title, the body, quotes, and attachments for secrets and private details, such as a private email address or a machine hostname.
- The agent also looks at every screenshot for those details, including window titles, terminal prompts, and file paths.
- The agent writes the body to a file and passes it with `--body-file`.
- The agent pushes the branch and finishes all review rounds and verification before opening a ready PR. Only confirmed CI failures, necessary integration updates and blocking findings from a [`project-lead`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/project-lead/SKILL.md) permit corrections after opening. Each correction needs fresh independent approval before the owner pushes it. Review feedback stays in chat.
- When the GraphQL rate limit is used up, the agent opens the PR through the REST API.
- The agent keeps feedback in chat. It never posts comments, replies or GitHub reviews.
