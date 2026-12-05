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
check "review-loop defaults target score to 10/10" skills/review-loop/SKILL.md 'Target score defaults to \*\*10/10\*\*'
check "file-pr review-loop footer includes Score trajectory" skills/file-pr/SKILL.md 'Reviewed with review-loop: <N> rounds with <model> at <effort>\. Score: <r1> -> \.\.\. -> <rN>/10\. Reviewer verdict: <verdict>\.'
check "wiki PR-descriptions footer matches file-pr" wiki/PR-descriptions.md 'Reviewed with review-loop: <N> rounds with <model> at <effort>\. Score: <r1> -> \.\.\. -> <rN>/10\. Reviewer verdict: <verdict>\.'

if ((fails)); then echo "$fails failed"; exit 1; fi
echo "ok   review-loop, file-pr, and PR-descriptions agree on score and footer"
