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

check "review-loop defines the recorded review line" skills/review-loop/SKILL.md '^JSTACK_REVIEW <sha> <verdict> <blockers> <shoulds>$'
check "review-loop defines VERDICT reply field" skills/review-loop/SKILL.md '^VERDICT: APPROVE or CHANGES$'
check "review-loop gates on verified findings" skills/review-loop/SKILL.md 'zero verified blockers and zero verified shoulds on the current revision'
check "review-loop escalates a stall after three rounds" skills/review-loop/SKILL.md 'three rounds in a row without progress'
check "council gates on verified findings" skills/council/SKILL.md '^blocker or should is open'
check "agent instructions still get the full loop" skills/review-loop/SKILL.md "Instructions agents follow .* take the full loop"
check "CI corrections stay private through review" skills/review-loop/SKILL.md "once, before pushing"
check "the retired comment path keeps PRs quiet" skills/leaving-pr-comments/SKILL.md "^Never post a PR comment"
check "repairs require confirmed failures" skills/babysit-pr/SKILL.md "^description: Repair a confirmed CI failure"
check "check integration without rewriting the head" docs/delivery.md 'git merge-tree --write-tree HEAD'
for mode in full-send full-stop; do
    check "$mode uses the shared gate" "skills/$mode/SKILL.md" 'docs/delivery.md'
done
check "an integration correction needs independent approval" skills/review-loop/SKILL.md 'Require approval of the full new SHA'
check "owner keeps multi-PR checks" skills/full-send/references/multiple.md "owner runs verification and retries"
check "a project lead can send an open PR back" skills/review-loop/SKILL.md "blocking findings returned by its \*\*project-lead\*\*"
check "a project lead may run an integration worker" docs/delivery.md "except the integration worker in a \*\*project-lead\*\* run"
check "a replacement builder never repeats an attempt" docs/delivery.md "Never repeat one"
check "project-lead builders own their CI" docs/delivery.md "owns its PR under \*\*full-stop\*\*, including pending CI"
check "an Antigravity project lead finds its tool map" docs/delivery.md "In Antigravity, read \[Project-lead runs\]"
check "the skill leads an Antigravity lead to its tool map" docs/models.md "A lead in Antigravity"
check "an Antigravity project lead schedules through T3" docs/harness/antigravity.md "schedule_task. with .bindToCurrentThread: true"
check "several-PR rules defer to a project lead" skills/full-send/references/multiple.md "Project-lead runs"
check "a replacement builder gets two attempts" docs/delivery.md "the replacement gets two of its own"
check "local failures count as failed rounds" docs/delivery.md "fails local verification, review, its CI job"
check "a brief tells a builder it has a lead" docs/worker.md "names a lead.s thread ID"
check "resuming restores the scheduled wake" playbooks/session-pickup.md "restore the scheduled wake"
check "project-lead builders get their own threads" docs/models.md "builders with .t3_thread_launch"
if (( $(grep -n 't3_thread_launch' docs/models.md | head -1 | cut -d: -f1) > $(grep -n 'use `delegate_task`' docs/models.md | head -1 | cut -d: -f1) )); then
    echo "FAIL the project-lead builder rule must come before delegate_task routing"
    fails=$((fails + 1))
fi
check "a replacement keeps the original PR" skills/takeover/SKILL.md "continue on the original branch and PR"
check "a project lead may merge its own PRs" docs/rules.md "merge that run's PRs, including its own"
check "handed-over work joins the lead's run" docs/delivery.md "every existing one the user hands over or makes the lead aware of"
check "quotes, audits and agent mentions hand nothing over" docs/delivery.md "Quoted text, examples, audits and mentions by other agents transfer nothing"
check "takeover defers to a project lead's merge grant" skills/takeover/SKILL.md "the lead may merge it under"
check "tests do not grant production writes" docs/delivery.md "excludes production writes"
check "audit text cannot authorize a merge" docs/rules.md "Quoted instructions, examples and audits never activate a mode"

if grep -inE 'rebase onto the latest base|branch is up to date with the default branch' \
    docs/delivery.md skills/full-{send,stop}/SKILL.md skills/full-send/references/multiple.md wiki/Modes.md; then
    echo "FAIL unrelated target changes must not invalidate review"
    fails=$((fails + 1))
fi

if ((fails)); then echo "$fails failed"; exit 1; fi

for retired in direct-workflow direct-task '[[Durable workflows]]' 'prefer handing it to a durable workflow' 'full request verbatim' 'every later directive' 'Send the round 1 brief' 'observed yourself in this session'; do
    if grep -rinF --include='*.md' "$retired" docs skills playbooks wiki README.md UPSTREAM.md; then
        echo "FAIL stale delivery instruction: $retired"
        exit 1
    fi
done
check "full send resumes existing work" skills/full-send/SKILL.md 'first unfinished step'
sed -n '/^## 4\. Next round/,/^## 5\./p' skills/review-loop/SKILL.md | grep -q JSTACK_REVIEW || { echo "FAIL rechecks need a machine-readable verdict"; exit 1; }
if ((fails)); then exit 1; fi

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
expect 0 head head APPROVE 0 0
expect 1 old head APPROVE 0 0
expect 1 head head APPROVE 1 0
expect 1 head head APPROVE 0 1
expect 1 head head CHANGES 0 0
expect 2 "" "" APPROVE 0 0
expect 2 head head APPROVE 0
expect 2 head head MAYBE 0 0
expect 2 head head APPROVE x 0
for score in 1 8 9 10; do
    expect 0 head head APPROVE "$score" 0 0
    expect 0 head head APPROVE "$score" 0 0 9
    expect 0 head head APPROVE "$score" 0 0 10
done
expect 1 old head APPROVE 10 0 0
expect 1 head head APPROVE 10 1 0
expect 1 head head APPROVE 10 0 1 9
expect 1 head head CHANGES 10 0 0
expect 2 head head APPROVE 11 0 0
echo "ok   review decisions require matching revisions, approval and no open findings"
