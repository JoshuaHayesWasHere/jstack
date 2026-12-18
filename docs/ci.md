# Pending checks and incomplete results

The delivery owner alone handles pending CI. When a durable workflow owns
the PR, let it finish. Otherwise in T3, read the live head and checks first.
If checks are still pending use `watch_pull_request` with the full PR `url`
and `until: "merged"` for an authorized merge or `until: "checks"` for handoff.
Never pass a PR number by itself.
Confirm `watching: true` before ending the turn. If registration fails, correct
the arguments or report the blocker. On a wake, reread the actual jobs and
head. A required-check notification alone cannot establish readiness. Use
`unwatch_pull_request` at handoff, on a blocker, or after delivery. Never wait for optional
review feedback or leave a green PR under passive observation.

Outside T3, use one bounded check notification or background command from
the host. Set its deadline to the repository's CI timeout plus the normal
queue allowance. Reread the head and jobs on completion. If the deadline
expires, name any missing or unfinished jobs in chat and stop. Never start
a second watcher or wait for the PR to merge itself.

If GitHub's GraphQL quota runs out, read the PR, check runs and commit
statuses through REST. Use `repos/<owner>/<repo>/pulls/<number>` for the head,
then `repos/<owner>/<repo>/commits/<sha>/check-runs` and
`repos/<owner>/<repo>/commits/<sha>/status`. Follow pagination. Incomplete
evidence blocks delivery.
