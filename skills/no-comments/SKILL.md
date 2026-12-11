---
name: no-comments
description: "Spawn Comment Sicko, fix accepted findings, and offer encodings for claimed constraints."
disable-model-invocation: true
metadata:
  group: Review
  group-order: "7"
---

For Cursor tools or paths, read the `~/repos/jstack/docs/harness/README.md` once per session.

# No comments

Spawn Comment Sicko. Act on accepted findings.

Defer to Comment Sicko's fresh perspective.

## Scope

Use the caller's files or diff. Otherwise use the current diff against the base branch, default `main`, including the working tree.

## Steps

1. Spawn `Task` with `subagent_type: "comment-sicko"`. Pass the scope. Pick each subagent's reasoning level for the job, per `~/repos/jstack/docs/subagents.md`. Do not restate its rules.
2. Check the diff against the scope and exceptions. Restore unintended changes. Trace unclear claims to their symbol or history. Remove narration. Preserve a constraint until you can show it is obsolete or a working check protects it. If the evidence is unclear, flag the exact symbol and the decision it protects. Leave the constraint intact.
3. Fix verified causes within scope. Get approval for new enforcement unless already authorized. Remove a constraint only after proving the replacement catches the failure.
4. Report deletions, restorations, fixes and unresolved constraints with evidence.
