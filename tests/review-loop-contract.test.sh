#!/usr/bin/env bash
set -u
cd "$(dirname "$0")/.." || exit 1

fails=0
check() {
    local label=$1 file=$2 pattern=$3
    local range=${4:-1,$}
    if sed -n "${range}p" "$file" | grep -qE "$pattern"; then
        echo "ok   $label"
    else
        echo "FAIL $label ($file missing /$pattern/)"
        fails=$((fails + 1))
    fi
}

check "review-loop defines 1-10 SCORE reply field" skills/review-loop/SKILL.md '^SCORE: <1-10>/10$'
check "review-loop defines VERDICT reply field" skills/review-loop/SKILL.md '^VERDICT: APPROVE or CHANGES$'
check "review-loop defaults target score to 9/10" skills/review-loop/SKILL.md 'Target score defaults to \*\*9/10\*\*'
check "direct workflow passes 9 by default" skills/direct-workflow/SKILL.md "minReviewScore.*pass \`9\` by default"
check "CI corrections stay private through review" skills/review-loop/SKILL.md "once, before pushing"
check "the retired comment path keeps PRs quiet" skills/leaving-pr-comments/SKILL.md "^Never post a PR comment"
check "repairs require confirmed failures" skills/babysit-pr/SKILL.md "^description: Repair a confirmed CI failure"
check "check integration without rewriting the head" skills/full-send/SKILL.md 'git merge-tree --write-tree HEAD'
check "handoff checks the actual target too" skills/full-stop/SKILL.md 'full-send/SKILL.md#target-branch'
check "an integration correction needs independent approval" skills/review-loop/SKILL.md 'Require approval of the full new SHA'

for skill in review-loop council; do
    brief='/^> Score/,/^$/'
    answer='/^As implementer/,/^$/'
    if [[ $skill == review-loop ]]; then
        brief='/^Review only\./,/^Reply:/'
        answer='/^## 3\./,/^## 4\./'
    fi
    file=skills/$skill/SKILL.md
    check "$skill requires a run" "$file" 'blocker or should.*minimal repro you ran' "$brief"
    check "$skill requires evidence" "$file" 'failing test.*command.*output.*screenshot.*expected result' "$brief"
    check "$skill protects the score" "$file" 'nit at most.*cannot lower the score' "$brief"
    check "$skill reruns before fixing" "$file" 'rerun each repro before fixing' "$answer"
    check "$skill records failed attempts" "$file" 'decline.*output in the ledger' "$answer"
done

for file in skills/full-send/{SKILL.md,references/multiple.md} skills/review-loop/SKILL.md; do
    range='1,$'
    case $file in
        skills/full-send/SKILL.md) range='/^## Target branch/,/^## Merge gate/' ;;
        skills/review-loop/*) range='/^## 1\./,/^## 2\./' ;;
    esac
    check "test merged result" "$file" 'full check on the merged result' "$range"
    check "test overlapping branches together" "$file" 'overlapping files.*together before either merges' "$range"
done
check "use latest base" skills/full-send/SKILL.md "latest \`origin/<base>\`"
check "use the tested merge helper" skills/full-send/SKILL.md "scripts/check-merge.*-- make check"
check "keep reviewed commits" skills/review-loop/SKILL.md 'Never rebase or rewrite the reviewed head'
check "repeat mistakes become checks" docs/rules.md 'twice in review.*lint rule.*type.*guard test'

proof=skills/principle-prove-it-works/SKILL.md
check "runtime evidence" "$proof" 'real artifact.*before and after'
check "builds alone cannot prove fixes" "$proof" 'build.*type check.*snapshot test.*proof'
check "permanent guard" "$proof" 'permanent regression or guard test.*full check'
for file in skills/full-send/SKILL.md playbooks/{bug-fix,perf-issue,visual-parity}.md; do
    range='1,$'
    if [[ $file == skills/full-send/SKILL.md ]]; then
        range='/^## Proof/,/^## Target branch/'
        check "observe features as well as fixes" "$file" 'every UI or runtime behavior change.*run the app' "$range"
    fi
    check "apply runtime proof" "$file" 'principle-prove-it-works/SKILL.md' "$range"
    check "capture both runs" "$file" 'before and after' "$range"
    check "wire in regression coverage" "$file" 'full check' "$range"
done

if grep -inE 'rebase onto the latest base|branch is up to date with the default branch' \
    skills/full-{send,stop}/SKILL.md skills/full-send/references/multiple.md skills/review-loop/SKILL.md wiki/Modes.md; then
    echo "FAIL unrelated target changes must not invalidate review"
    fails=$((fails + 1))
fi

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
