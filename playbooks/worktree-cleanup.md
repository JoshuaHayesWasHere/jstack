### Worktree and simulator cleanup

Run only on explicit request. A request for an audit is read-only.

1. Record free space on the affected filesystem. Run `~/repos/jstack/scripts/worktree-audit.sh [-b <base-ref>] [repo-path]`. Use the real target base. A bucket is a suggestion. Never feed the table directly to a deletion command.
2. Match candidates against active and pinned chats, workers, processes and their sibling worktrees. Hold the main and current checkout, locked or detached trees and anything of uncertain ownership or activity.
3. Verify the exact head reached the intended base. For squash merges match the merged PR's repository, target and final source commit. A reused branch name proves nothing. Hold open PRs, unmerged work, stale refs and unknown results.
4. Immediately before removal recheck the full path, branch, head and `git status --porcelain --untracked-files=all --ignored --ignore-submodules=none`. Hold local changes, untracked or valuable ignored files and any failed inspection. Identify disposable build output separately. Report what would be lost before requesting any additional destructive action.
5. Within the granted cleanup scope use `git worktree remove -- "$path"` for confirmed idle, merged, disposable trees. If Git refuses, stop on that tree. Never force removal or recursively delete a residual directory. Preserve branch refs. Simulators, caches and transcripts each require their own scope.

**Reply:** worktrees removed, space before and after, and a reason for each hold.
