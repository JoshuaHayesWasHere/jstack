#!/usr/bin/env bash
set -euo pipefail
check=$(cd "$(dirname "$0")/.." && pwd)/skills/full-send/scripts/check-merge
repo=$(mktemp -d)
trap 'rm -rf "$repo"' EXIT
cd "$repo"
git init -q -b main
git config user.name Test
git config user.email test@example.org
git config commit.gpgsign false
printf '%s\n' original middle end >shared
git add shared
git commit -qm start
git branch peer
git branch topic
touch base
git add base
git commit -qm base
git switch -q peer
printf '%s\n' original middle sibling >shared
git add shared
git commit -qm peer
git switch -q topic
printf '%s\n' reviewed middle end >shared
git commit -qam topic
head=$(git rev-parse HEAD)

"$check" main -- bash -ec 'test -f base && grep -qx end shared && grep -qx reviewed shared'
"$check" main peer -- bash -ec 'test -f base && grep -qx sibling shared && grep -qx reviewed shared'
git switch -qc stacked
touch child
git add child
git commit -qm child
git switch -q topic
"$check" main stacked -- bash -ec 'test -f base && test -f child && grep -qx reviewed shared'
status=0
"$check" main -- bash -c 'exit 23' || status=$?
[[ $status == 23 ]]
git switch -q main
echo conflict >shared
git commit -qam conflict
git switch -q topic
if output=$("$check" main -- true 2>&1); then exit 1; fi
[[ $output == *shared* ]]
[[ $(git rev-parse HEAD) == "$head" && $(git branch --show-current) == topic ]]
[[ -z $(git status --porcelain) && $(git worktree list | wc -l) == 1 ]]
echo 'ok   merged checks preserve the reviewed checkout and propagate failures'
