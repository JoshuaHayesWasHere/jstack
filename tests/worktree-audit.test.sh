#!/usr/bin/env bash
set -euo pipefail

audit=$(cd "$(dirname "$0")/.." && pwd)/scripts/worktree-audit.sh
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
mkdir -p "$root/bin" "$root/chats"
export PATH="$root/bin:$PATH" TRANSCRIPTS="$root/chats" HOME="$root"
export GIT_CONFIG_NOSYSTEM=1
printf '#!/bin/sh\nexit 1\n' > "$root/bin/origin"
cat > "$root/bin/gh" <<'STUB'
#!/bin/sh
echo '[{"number":7,"state":"MERGED","headRefName":"reused"}]'
STUB
chmod +x "$root"/bin/*
git init -q -b main "$root/repo"
cd "$root/repo"
git config user.name Tester
git config user.email tester@example.invalid
git commit --allow-empty -qm base
git worktree add -qb topic "$root/topic with spaces"
git -C "$root/topic with spaces" commit -qm change --allow-empty
git merge --ff-only -q topic
git worktree add -qb reused "$root/reused"
git -C "$root/reused" commit -qm unpublished --allow-empty
git config status.showUntrackedFiles no
check_bucket() {
    local actual
    actual=$(awk -F '\t' -v path="$1" '$9 == path { print $8 }' <<<"$rows")
    if [[ "$actual" != "$2" ]]; then
        printf 'Expected %s for %s, got %s\n%s\n' "$2" "$1" "$actual" "$rows" >&2
        exit 1
    fi
}
rows=$("$audit" -b main)
check_bucket "$root/topic with spaces" safe
check_bucket "$root/reused" review
git update-ref refs/remotes/origin/main HEAD
rows=$("$audit" -b origin/main 2>"$root/warnings")
check_bucket "$root/topic with spaces" review
git worktree lock "$root/topic with spaces"
rows=$("$audit" -b main)
check_bucket "$root/topic with spaces" review
git worktree unlock "$root/topic with spaces"
touch "$root/topic with spaces/untracked"
rows=$("$audit" -b main)
check_bucket "$root/topic with spaces" hold-untracked
rm "$root/topic with spaces/untracked"
printf '"%s/"\n' "$root/topic with spaces" > "$root/chats/active chat"
rows=$("$audit" -b main)
check_bucket "$root/topic with spaces" verify-recent-chat
printf '#!/bin/sh\nexit 2\n' > "$root/bin/rg"
chmod +x "$root/bin/rg"
rows=$("$audit" -b main)
check_bucket "$root/topic with spaces" review
echo "ok   worktree audit checks complete paths, current commits, files and recent chats"
