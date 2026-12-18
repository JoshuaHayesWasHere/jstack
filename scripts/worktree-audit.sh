#!/usr/bin/env bash
# Read-only worktree prune audit. Classifies every git worktree by size, merge
# state, uncommitted work, remote/PR state, and the most recent chat that
# operated in it. Emits a table sorted by size with a suggested bucket. Never
# deletes anything; deletion stays a human-gated step in the playbook.
#
# Usage: worktree-audit.sh [-b|--base <ref>] [repo-path]
#   repo-path defaults to the current repo.
#   -b sets the ref the MERGED column checks against (e.g. origin/integration).
#   Without it the base is origin/HEAD, then origin/main, then origin/master.
#   origin/HEAD is the remote's default branch, not necessarily the branch PRs
#   merge into; pass -b when they differ.
set -u
set -o pipefail

base=""
while [ $# -gt 0 ]; do
	case "$1" in
	-b|--base) [ $# -ge 2 ] || { echo "error: $1 needs a ref" >&2; exit 2; }; base="$2"; shift 2 ;;
	-h|--help) sed -n '2,/^set -u/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 0 ;;
	-*) echo "error: unknown option: $1" >&2; exit 2 ;;
	*) break ;;
	esac
done

repo="${1:-$(git rev-parse --show-toplevel 2>/dev/null)}"
[ -z "$repo" ] && { echo "not in a git repo; pass a repo path" >&2; exit 1; }
cd "$repo" || exit 1
git rev-parse --git-dir >/dev/null 2>&1 || { echo "error: not a git repo: $repo" >&2; exit 1; }

if [ -z "$base" ]; then
	for cand in "$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null)" origin/main origin/master; do
		[ -n "$cand" ] && git rev-parse --verify --quiet "$cand^{commit}" >/dev/null && { base="$cand"; break; }
	done
	[ -z "$base" ] && { echo "error: no base ref (origin/HEAD, origin/main, origin/master all missing); pass -b <ref>" >&2; exit 1; }
	echo "warn: no -b given; MERGED checks against $base" >&2
fi

# The base drives the merge check. The fetch is best-effort (stale is fine for
# a first pass) and runs before the check, since -b may name a branch not
# fetched yet. The explicit refspec creates it even in a single-branch clone.
fresh=yes
case "$base" in
origin/*) git fetch origin "+refs/heads/${base#origin/}:refs/remotes/$base" --quiet 2>/dev/null \
	|| { fresh=no; echo "warn: could not fetch $base; merged column may be stale" >&2; } ;;
esac
git rev-parse --verify --quiet "$base^{commit}" >/dev/null 2>&1 || { echo "error: base ref not found: $base" >&2; exit 1; }

# GNU coreutils (Linux, Homebrew gnubin) reads `stat -f` as file system status
# and `date -r` as a file, so pick the stat and date flags once.
if stat -c %Y / >/dev/null 2>&1; then
	stat_fmt=(-c '%Y'); fmt_day() { date -d "@$1" '+%Y-%m-%d'; }
else
	stat_fmt=(-f '%m'); fmt_day() { date -r "$1" '+%Y-%m-%d'; }
fi

# PR state by branch, fetched once as [{number, state, head}] with a lowercase
# state. Origin when its CLI can read this repo's PRs, otherwise gh. Empty when
# neither can.
prs=$(mktemp) || exit 1
trap 'rm -f "$prs"' EXIT
if command -v origin >/dev/null 2>&1 \
	&& raw=$(origin pr list --author "@me" --state all --limit 1000 \
		--json number,status,headRef 2>/dev/null); then
	printf '%s' "$raw" | jq '[.[] | {number, state: .status, head: .headRef}]' > "$prs" 2>/dev/null
elif raw=$(gh pr list --author "@me" --state all --limit 1000 \
	--json number,state,headRefName 2>/dev/null); then
	printf '%s' "$raw" | jq '[.[] | {number, state: (.state | ascii_downcase), head: .headRefName}]' > "$prs" 2>/dev/null
fi
[ -s "$prs" ] || echo "[]" > "$prs"

# Transcripts dir. Claude Code keeps one folder per working directory, and a
# worktree's chats live under the worktree's own slug, so search them all.
# Antigravity keeps each conversation in a SQLite file, which rg reads only with --binary.
# Override with TRANSCRIPTS=<dir> (for Cursor: ~/.cursor/projects/<slug>/agent-transcripts).
if [ -n "${TRANSCRIPTS:-}" ]; then
	if [ -d "$TRANSCRIPTS" ]; then roots=("$TRANSCRIPTS")
	else read -r -a roots <<<"$TRANSCRIPTS"; fi
else
	roots=("$HOME/.claude/projects" "$HOME/.codex/sessions" "$HOME/.cursor/projects" "$HOME/.gemini/antigravity-cli/conversations")
fi
dirs=()
for d in "${roots[@]}"; do [ -d "$d" ] && dirs+=("$d"); done
now=$(date +%s)

echo "# base: $base"
printf "SIZE\tAGE\tMERGED\tDIRTY\tREMOTE\tPR\tLAST_CHAT\tBUCKET\tWORKTREE\n"

main=true
git worktree list --porcelain -z | while IFS= read -r -d '' field; do
	case "$field" in
		'worktree '*) wt=${field#worktree }; held=no; continue ;;
		locked*|prunable*) held=yes; continue ;;
		'') ;;
		*) continue ;;
	esac
	if "$main"; then main=false; continue; fi
	if [[ "$wt" == *$'\n'* || "$wt" == *$'\t'* ]]; then
		printf 'warn: hold path outside table format: %q\n' "$wt" >&2
		continue
	fi
	size=$(du -sh "$wt" 2>/dev/null | awk '{print $1}')
	head=$(git -C "$wt" rev-parse HEAD 2>/dev/null)
	head_ts=$(git -C "$wt" log -1 --format='%ct' HEAD 2>/dev/null || echo 0)
	age=$([ "$head_ts" -gt 0 ] 2>/dev/null && echo "$(( (now - head_ts) / 86400 ))d" || echo "?")

	# Reachable from the base is not proof of a merge: a branch that never had
	# a commit of its own is also reachable, from any base it was cut from.
	# Count it merged only with positive proof in its reflog that a commit was
	# made on it. Renames, resets, fast-forwards, and rebases prove nothing. A
	# detached HEAD or a missing reflog is unknown, never YES.
	merged=no
	if git merge-base --is-ancestor "$head" "$base" 2>/dev/null; then
		br=$(git -C "$wt" symbolic-ref --quiet --short HEAD 2>/dev/null || echo "")
		log=$([ -n "$br" ] && git -C "$wt" reflog show --format=%gs "refs/heads/$br" 2>/dev/null)
		if [ -z "$log" ]; then merged=unknown
		elif grep -qE '^(commit( \((amend|merge|initial)\))?|cherry-pick|merge [^:]*: Merge made)' <<<"$log"; then merged=YES
		else merged=no-commits; fi
	fi

	# Tracked edits are WIP. Untracked files may be new source, so they hold too.
	if ! porcelain=$(git -C "$wt" status --porcelain --untracked-files=normal --ignore-submodules=none 2>/dev/null); then dirty=unknown
	elif [ -z "$porcelain" ]; then dirty=clean
	elif grep -qv '^??' <<<"$porcelain"; then
		dirty="wip:$(printf '%s\n' "$porcelain" | grep -cv '^??')"
	else dirty="untracked:$(printf '%s\n' "$porcelain" | grep -c '^??')"; fi

	branch=$(git -C "$wt" symbolic-ref --quiet --short HEAD 2>/dev/null || echo "")
	if [ -z "$branch" ]; then remote=detached
	elif git -C "$wt" show-ref --verify --quiet "refs/remotes/origin/$branch"; then
		[ "$(git -C "$wt" rev-parse "origin/$branch" 2>/dev/null)" = "$head" ] \
			&& remote=pushed \
			|| remote="ahead$(git -C "$wt" rev-list --count "origin/$branch..HEAD" 2>/dev/null)"
	else remote=no-remote; fi

	pr=$([ -n "$branch" ] && jq -r --arg b "$branch" \
		'.[] | select(.head==$b) | "#\(.number)/\(.state)"' "$prs" 2>/dev/null | head -1)
	[ -z "$pr" ] && pr="-"

	# Most recent chat whose transcript operated in this worktree. Match path
	# followed by "/" or a quote so glint-482 does not match glint-482-r37.
	last="-"; last_ts=0
	if [ "${#dirs[@]}" -gt 0 ]; then
		if ! newest=$(
			{ rg -0 -l -F --binary -e "${wt}/" -e "${wt}\"" -- "${dirs[@]}" || [ "$?" = 1 ]; } |
				xargs -0 -r stat "${stat_fmt[@]}" | awk '$1 > max {max=$1} END {printf "%.0f\n", max+0}'
		); then
			held=yes
			last=unknown
		elif [ "$newest" -gt 0 ]; then
			last_ts=$newest
			last=$(fmt_day "$last_ts" 2>/dev/null)
		fi
	fi
	recent=$([ "$last_ts" -gt 0 ] 2>/dev/null && [ $(( (now - last_ts) / 86400 )) -le 4 ] && echo yes || echo no)

	case "$dirty" in unknown) bucket=review ;; wip:*) bucket=hold-wip ;; untracked:*) bucket=hold-untracked ;; *)
		case "$pr" in */open|*/draft) bucket=hold-open-pr ;; *)
			if [ "$held" = yes ] || [ "$remote" = detached ]; then bucket=review
			elif [ "$recent" = yes ]; then bucket=verify-recent-chat
			elif [ "$fresh" = yes ] && [ "$merged" = YES ]; then bucket=safe
			else bucket=review; fi ;;
		esac ;;
	esac

	printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n" \
		"$size" "$age" "$merged" "$dirty" "$remote" "$pr" "$last" "$bucket" "$wt"
done | sort -t$'\t' -k1,1 -rh
