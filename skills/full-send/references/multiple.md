# Several PRs

In a **project-lead** run, "Project-lead runs" in `~/repos/jstack/docs/delivery.md` replaces the CI, ownership and post-merge rules below.

Only the project's orchestrator merges, as "Merging" in `~/repos/jstack/docs/delivery.md` says. If you coordinate these PRs and are not the orchestrator, hand it each ready PR with the order they must land in.

Stack only dependent changes. The orchestrator lands parents first. After each merge, it confirms the child targets the intended base and rechecks the integrated result before proceeding. It stops at the first blocked dependency. Independent PRs can continue.

- **One owner per PR.** Keep existing owners. When authorized, assign an unowned PR
  to a worker for its remaining steps. Its brief grants push and PR
  rights for that PR only, never merge. Owners run in parallel off the default
  branch for independent changes.
- **After review and verification**, have the owner open it with `file-pr`.
  You own delivery. Check CI on the current head and invoke `babysit-pr` only for
  a failed job. A delegated child never watches or merges a PR. Keep all
  feedback private. The orchestrator merges each authorized PR when its dependencies have landed and its own gate passes.
- **Each owner runs verification and retries in the owning thread.** Reuse matching evidence. Delegate independent review only.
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
