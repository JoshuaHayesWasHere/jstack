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
jq -n --arg parent "${PARENT:-builder}" --arg line "${REPLY:-JSTACK_REVIEW $HEAD_SHA APPROVE 9 0 0}" \
 '{thread:{threadId:"review",parentThreadId:$parent,relationshipToParent:"subagent",status:"completed",runCount:1},messages:[{role:"assistant",text:$line}]}'
T3
chmod +x "$tmp/gh" "$tmp/t3"
record() {
  skills/review-loop/scripts/record-t3 acme/web fix/test review "${1:-9}"
}
reject() {
  if record "$@" 2>/dev/null; then exit 1; fi
  [[ ! -e $LOG ]]
}
PARENT=other reject
REMOTE=old reject
REPLY="JSTACK_REVIEW $(printf '%040d' 1) APPROVE 9 0 0" reject
REPLY="JSTACK_REVIEW $HEAD_SHA CHANGES 9 0 0" reject
REPLY="JSTACK_REVIEW $HEAD_SHA APPROVE 9 0 1" reject
reject 10
record
grep -q "statuses/$HEAD_SHA .*state=success .*context=t3/review" "$LOG"
