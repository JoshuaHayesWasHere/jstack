#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export PATH="$tmp:$PATH" T3CODE_THREAD_ID=builder HEAD_SHA LOG="$tmp/status"
HEAD_SHA=$(git rev-parse HEAD)
cat >"$tmp/gh" <<'GH'
#!/bin/bash
case $2 in
  repos/acme/web/git/ref/heads/fix%2Ftest) echo "${REMOTE:-$HEAD_SHA}" ;;
  repos/acme/web/statuses/"$HEAD_SHA") echo "$*" >> "$LOG" ;;
  *) exit 2 ;;
esac
GH
cat >"$tmp/t3" <<'T3'
#!/bin/bash
default=$(printf 'VERDICT: APPROVE\nJSTACK_REVIEW %s APPROVE 0 0' "$HEAD_SHA")
jq -n --arg state "${STATE:-completed}" --arg parent "${PARENT:-builder}" --arg line "${REPLY:-$default}" \
 '{thread:{threadId:"review",parentThreadId:$parent,relationshipToParent:"subagent",status:$state,runCount:1},messages:[{role:"assistant",text:$line}]}'
T3
chmod +x "$tmp/gh" "$tmp/t3"
record() {
  skills/review-loop/scripts/record-t3 acme/web fix/test review "$@"
}
reject() {
  if record "$@" 2>/dev/null; then exit 1; fi
  [[ ! -e $LOG ]]
}
accept() {
  record "$@"
  grep -q "statuses/$HEAD_SHA .*state=success .*context=t3/review" "$LOG"
  rm "$LOG"
}
current="JSTACK_REVIEW $HEAD_SHA APPROVE 0 0"
REPLY=$'VERDICT: CHANGES\n'"$current" reject
REPLY="$current" reject
REPLY=$'VERDICT: APPROVE\nS1 [blocker] wrong result\n'"$current" reject
REPLY=$'VERDICT: APPROVE\nS1 [should] regression\n'"$current" reject
REPLY=$'VERDICT: APPROVE\n'"$current"$'\n'"$current" reject
REPLY='VERDICT: APPROVE' reject
REPLY=$'VERDICT: APPROVE\n'"JSTACK_REVIEW $(printf '%040d' 1) APPROVE 0 0" reject
REPLY=$'VERDICT: APPROVE\n'"JSTACK_REVIEW $HEAD_SHA CHANGES 0 0" reject
REPLY=$'VERDICT: APPROVE\n'"JSTACK_REVIEW $HEAD_SHA APPROVE 1 0" reject
REPLY=$'VERDICT: APPROVE\n'"JSTACK_REVIEW $HEAD_SHA APPROVE 0 1" reject
# Without its SCORE line, a third count could be a blocker.
REPLY=$'VERDICT: APPROVE\n'"JSTACK_REVIEW $HEAD_SHA APPROVE 1 0 0" reject
approval="JSTACK_REVIEW $HEAD_SHA APPROVE 9 0 0"
REPLY=$'VERDICT: CHANGES\nSCORE: 5/10\nS1 [blocker] wrong result\n'"$approval" reject
REPLY=$'VERDICT: APPROVE\nSCORE: 9/10\nS1 [should] regression\n'"$approval" reject
REPLY=$'VERDICT: APPROVE\nSCORE: 10/10\n'"$approval" reject
REPLY=$'VERDICT: APPROVE\nVERDICT: APPROVE\nSCORE: 9/10\n'"$approval" reject
REPLY="$approval" reject
STATE=running reject
REPLY=$'VERDICT: APPROVE\nSCORE: 9/10\nS1 [blocker] wrong result\n'"$approval" reject
REPLY=$'VERDICT: APPROVE\nSCORE: 9/10\n'"$approval"$'\n'"$approval" reject
PARENT=other reject
REMOTE=old reject
REPLY=$'VERDICT: APPROVE\nSCORE: 9/10\n'"JSTACK_REVIEW $(printf '%040d' 1) APPROVE 9 0 0" reject
REPLY=$'VERDICT: APPROVE\nSCORE: 9/10\n'"JSTACK_REVIEW $HEAD_SHA CHANGES 9 0 0" reject
REPLY=$'VERDICT: APPROVE\nSCORE: 9/10\n'"JSTACK_REVIEW $HEAD_SHA APPROVE 9 0 1" reject
accept
accept 9
accept 10
REPLY=$'VERDICT: APPROVE\nS1 [nit] naming\n'"$current" accept
REPLY=$'VERDICT: APPROVE\nSCORE: 9/10\n'"$current" accept
for score in 8 9 10; do
  REPLY=$'VERDICT: APPROVE\n'"SCORE: $score/10"$'\n'"JSTACK_REVIEW $HEAD_SHA APPROVE $score 0 0" accept
done
REPLY=$'VERDICT: APPROVE\nSCORE: 9/10\n'"$approval" accept 10
