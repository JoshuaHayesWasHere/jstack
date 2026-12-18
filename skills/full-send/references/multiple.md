# Several PRs

Check authorization before launching workers. Stack only dependent changes
and check each child against its current parent or retargeted base.

- **One owner per PR.** Keep existing owners. When authorized, assign an unowned PR
  to a worker for its remaining steps. Its brief grants push and PR
  rights for that PR only, never merge. Owners run in parallel off the default
  branch for independent changes.
- **After review and verification**, have the owner open it with `file-pr`.
  You own delivery. Check CI on the current head and invoke `babysit-pr` only for
  a failed job. A delegated child never watches or merges a PR. Keep all
  feedback private. Merge each authorized PR as soon as its gate passes.
- **Verify before filing with agents that never wrote the code.** Reuse matching evidence.
  Ask before any **swarm** and scope it to missing proof.
  Recheck affected behavior after a fix. Every new head needs approval.
- **Block only for what you can show**: a failing run at the head, a bug a
  user would hit, or a doc line the PR made wrong. A problem the base already
  has goes in a follow-up.
- Apply the target branch check in `~/repos/jstack/docs/delivery.md` to each PR.
  Green CI alone never authorizes a merge.
- **Anything that loosens a gate** (a raised budget, an allowlist entry)
  needs a verifier's proof first. A disabled or soft-failed check always comes
  out, because it stops guarding every case. Never bypass an approval the
  forge enforces.
- Check each returned diff and its evidence before accepting the result.
