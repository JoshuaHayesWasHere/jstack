#!/usr/bin/env bash
set -u
cd "$(dirname "$0")/.." || exit 1

fails=0
check() {
    local label=$1 file=$2 pattern=$3
    if grep -qE "$pattern" "$file"; then
        echo "ok   $label"
    else
        echo "FAIL $label ($file missing /$pattern/)"
        fails=$((fails + 1))
    fi
}

check "review-loop defines 1-10 SCORE reply field" skills/review-loop/SKILL.md '^SCORE: <1-10>/10$'
check "review-loop defines VERDICT reply field" skills/review-loop/SKILL.md '^VERDICT: APPROVE or CHANGES$'
check "review-loop defaults target score to 9/10" skills/review-loop/SKILL.md 'Target score defaults to \*\*9/10\*\*'
check "direct workflow passes 9 by default" skills/direct-workflow/SKILL.md 'minReviewScore.*pass `9` by default'
check "CI corrections stay private through review" skills/review-loop/SKILL.md "once, before pushing"
check "the retired comment path keeps PRs quiet" skills/leaving-pr-comments/SKILL.md "^Never post a PR comment"
check "repairs require confirmed failures" skills/babysit-pr/SKILL.md "^description: Repair a confirmed CI failure"

if ((fails)); then echo "$fails failed"; exit 1; fi

gate=skills/review-loop/scripts/approve
expect() {
    local expected=$1 status=0
    shift
    bash "$gate" "$@" >/dev/null 2>&1 || status=$?
    if [[ $status != "$expected" ]]; then
        echo "FAIL $* returned $status, expected $expected"
        exit 1
    fi
}
expect 0 head head APPROVE 10 0 0
expect 0 head head APPROVE 9 0 0
expect 1 head head APPROVE 8 0 0
expect 1 head head APPROVE 9 0 0 10
expect 0 head head APPROVE 10 0 0 10
expect 0 head head APPROVE 9 0 0 9
expect 1 old head APPROVE 10 0 0
expect 1 head head APPROVE 10 1 0
expect 1 head head APPROVE 10 0 1
expect 1 head head CHANGES 10 0 0
expect 1 head head CHANGES 8 0 1 9
expect 1 head head APPROVE 8 0 0 9
expect 2 head head APPROVE 10 0 0 8
expect 2 head head APPROVE 11 0 0
expect 2 "" "" APPROVE 10 0 0
expect 2 head head APPROVE 10 0
echo "ok   review decisions require matching revisions, approval and no open findings"
