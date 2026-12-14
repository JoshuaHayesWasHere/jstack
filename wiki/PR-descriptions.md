Every pull request an agent opens follows the shape that [`file-pr`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/file-pr/SKILL.md) sets, in every repository. The [`full-stop`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/full-stop/SKILL.md) and [`full-send`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/full-send/SKILL.md) modes file their PRs with it. This page describes that shape. The skill is the source, so when the two disagree, the skill wins.

A description explains why the PR is needed and what it does.

## Repository rules come first

- When the repository's PR template or contributing guide asks for more, such as a linked issue or a scope section, the agent adds it.
- When the repository's title convention differs, the agent follows the repository.

## Voice

The agent reads [`unslop`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/unslop/SKILL.md) and [`bro`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/bro/SKILL.md) before it drafts, and applies both to the title and to every line of the body.

- The Problem and Change paragraphs get the strictest `bro` pass. They read like one person telling another what went wrong and what is different now, with no jargon.
- The agent rereads the whole body against the `unslop` list before it submits.
- Em dashes are not allowed. The `no-em-dash` hook blocks a `gh` or `git` command that sends one.

## Title

The title is a conventional commit, `type(scope): ...`, unless the repository's merged PRs use another style. It says what the user sees or gets, not the mechanism.

| Bad | Good |
| --- | --- |
| `perf(server): negotiate permessage-deflate on the websocket` | `perf(server): cut websocket frame size by 70%+ with gzipping` |

## Body

Use two short paragraphs, with T3 Code's headings when helpful.

- **Problem.** Who hit the problem and what happened?
- **Change.** What happens now and how does that solve the problem?

Keep review findings, scores, commit SHAs and process notes out of the description and comments. Each review fix commit explains what it fixed and why.

When the repository requires **Verification**, include the focused checks, observed results and gaps. If it asks for attribution, end with the public model and harness names. Never guess a model.

## Evidence

| Change | Evidence |
| --- | --- |
| Visual | A before and after table. |
| Motion or interaction | A GIF inline, with the mp4 linked below it as `Recording as mp4: <url>`. |

- The agent captures evidence from the real app at the final head commit. If a later push changes what the evidence shows, the agent captures it again and updates the description.
- Images and videos go to hosting that GitHub can reach, never into the repository. The usual host is a secret gist, with each file linked at a URL pinned to the gist commit.
- When the harness preview window cannot be captured, the agent uses headless Playwright with saved storage state.

## Before the agent submits

- The agent checks the title, the body, quotes, and attachments for secrets and private details, such as a private email address or a machine hostname.
- The agent also looks at every screenshot for those details, including window titles, terminal prompts, and file paths.
- The agent writes the body to a file and passes it with `--body-file`.
- The agent pushes the branch and finishes all review rounds and verification before opening a ready PR, including in durable workflows. Only CI failures prompt edits after opening. The agent reports review feedback in chat.
- When the GraphQL rate limit is used up, the agent opens the PR through the REST API.
- The agent posts a follow-up comment only when the request needs one, and formats it with [`leaving-pr-comments`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/leaving-pr-comments/SKILL.md).
