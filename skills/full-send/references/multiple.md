# Several PRs

For independent PRs, check authorization before launching workers. Land a
dependent stack in order. Check each child against its actual target.

- **Plan shared edits first.** Check active work for shared contracts,
  migrations, registries and test fixtures. Give each overlapping edit one
  owner or sequence dependent changes. Keep unrelated implementation and
  verification parallel. Revisit the split if owners keep colliding.
- **One owner per PR.** Spawn a subagent per PR that builds, proves and
  pushes the change for review. Its brief grants push and PR
  rights for that PR only, never merge. Owners run in parallel off the default
  branch for independent changes.
- **After review and verification**, have the owner open it with `file-pr`.
  You own delivery. Check CI on the current head and invoke `babysit-pr` only for
  a failed job. A delegated child never watches or merges a PR. Keep all
  feedback private. Merge each authorized PR as soon as its gate passes.
- **Verify before filing with agents that never wrote the code.** Once a branch is
  ready, confirm approval before using **swarm** for independent verification: rerun the gates,
  prove the load-bearing behavior live, audit the diff. Run a full swarm once.
  A rebase, conflict fix, or minor fix gets one independent verifier at the
  new head. Repeat broad verification for changed behavior or a redesign.
  Every new head still needs required checks and approval.
- **Block only for what you can show**: a failing run at the head, a bug a
  user would hit, or a doc line the PR made wrong. A problem the base already
  has goes in a follow-up.
- Apply the [target branch check](../SKILL.md#target-branch) to each PR.
  Green CI alone never authorizes a merge.
- **Anything that loosens a gate** (a raised budget, an allowlist entry)
  needs a verifier's proof first. A disabled or soft-failed check always comes
  out, because it stops guarding every case. Never bypass an approval the
  forge enforces.
- Check each returned diff and its evidence before accepting the result.
