# Several PRs

For independent PRs, check authorization before launching workers. For a dependent stack, use the parent branch as the base, update children after parent changes and reverify before merging in dependency order.

- **One owner per PR.** Spawn a subagent per PR that builds, proves and
  pushes the change for review. Its brief grants push and PR
  rights for that PR only, never merge. Owners run in parallel off the default
  branch for independent changes.
- **After review and verification**, have the owner open it with `file-pr`.
  Babysit it with `babysit-pr`, one
  watcher per PR, held by you (a delegated child never watches a PR). Give
  each CI fix to a fresh owner with the same push and PR grant. You merge,
  and only after the steps below clear it.
- **Verify before filing with agents that never wrote the code.** Once a branch is
  ready, confirm approval before using **swarm** for independent verification: rerun the gates,
  prove the load-bearing behavior live, audit the diff. Run a full swarm once.
  A rebase, conflict fix, or minor fix gets a single verifier at the new head.
  A wording-only change gets none.
- **Block only for what you can show**: a failing run at the head, a bug a
  user would hit, or a doc line the PR made wrong. A problem the base already
  has goes in a follow-up.
- **Merge only what you verified**, on the base it lands on. Right before
  merging, fetch the default branch and rebase when its changes can affect
  the patch. Green CI alone never authorizes a merge.
- **Anything that loosens a gate** (a raised budget, an allowlist entry)
  needs a verifier's proof first. A disabled or soft-failed check always comes
  out, because it stops guarding every case. Never bypass an approval the
  forge enforces.
- Check each returned diff and its evidence before accepting the result.
