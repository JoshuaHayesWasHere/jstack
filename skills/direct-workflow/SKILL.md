---
name: direct-workflow
description: Hand standalone unattended builds to T3 direct-task. Use for "run through workflow", "direct workflow", "workflow full send" or "hand to workflow".
metadata:
  group: Modes
  group-order: "1"
---

# Direct Workflow

Hand a direct request in T3 Code (from mobile or desktop, skipping an issue
tracker or external coordinator) off to the durable `direct-task` workflow so
orchestration runs in TypeScript at zero LLM coordinator cost and survives
server restarts.

Use a workflow that pushes the branch, finishes `no-comments`, review and
verification before opening a ready PR. The owner checks CI, invokes repair
only for failed jobs and finishes as soon as the requested gate passes.
Never start a second watcher or post PR comments, replies or GitHub reviews.
If the installed workflow opens a draft first or can merge in review mode, use the in-thread fallback
in step 3.

## Steps

1. Gather parameters from the user's request and current project:
   - `project`: the current project's root folder (not a temporary worktree
     path).
   - `task`: the user's full request verbatim, plus any brief context already
     gathered in this thread.
   - `title`: short 4 to 8 word title for the workflow run.
   - `mode`: `"ship"` if the user explicitly asked for `full send`, `ship it`,
     or `auto-merge`; otherwise `"review"` (leaves the verified PR open
     without a merge choice).
   - `minReviewScore`: pass `9` by default and `10` only when requested.
     Require `APPROVE`, zero blockers and zero shoulds at either score.
   - `builder` and `reviewer`: omit unless the user explicitly overrides the coding or review model or effort. Resolve the requested selection with `orchestrator_capabilities` and pass `{ instanceId, model, options: [{ id, value }] }` for that role.
   - `attachments`: absolute paths of any local screenshots or files attached
     in this thread.
   - `baseRef`: omit for `origin/main`, or pass an explicit branch if stacked
     on unmerged work.
2. Set `request_id` once per authorized request. Persist it before dispatch. Reuse it on retries, even across restarts. A new request gets a new key, including when its wording is identical. Prefer the calling system's stable request ID. Check the existing run before retrying an uncertain dispatch.
3. Start the durable run through the `t3` CLI:
   ```sh
   t3 workflow start direct-task \
     --input '<json>' \
     --key "direct-${request_id:?set the stable request ID}"
   ```
   If the command fails (Workflows off or `direct-task` not installed on this
   machine), say so in one line and fall back to the in-thread `full-send`
   (`mode: "ship"`) or `full-stop` (`mode: "review"`) skill.
4. Once `t3 workflow start` succeeds, do not duplicate the implementation in this
   thread and do not poll or sleep waiting for it.
5. Reply concisely with the returned `runId`, chosen `mode`, and where to track
   it in Workflows. Review mode cannot merge.

## When not to hand off

- Interactive design workshops, open-ended architecture exploration, or
  read-only measurements stay in chat until the user asks to send the finalized
  spec to the workflow.
- Production deploys, live database migrations, and infrastructure ops do not
  run through `direct-task`.
