#!/usr/bin/env bash
set -u

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
repo="$work/repo"
mkdir -p "$repo"
tar -C "$(dirname "$0")/.." --exclude=.git --exclude=./settings.json -cf - . | tar -C "$repo" -xf -
export HOME="$work/home"
export CODEX_HOME="$HOME/.codex"
mkdir -p "$HOME/.codex" "$HOME/.cursor" "$HOME/.gemini/config"
touch "$HOME/.codex/config.toml"
echo '{"version": 1, "hooks": {"stop": [{"command": "mine"}]}}' >"$HOME/.cursor/hooks.json"
echo '{"mine": {"Stop": [{"command": "mine"}]}}' >"$HOME/.gemini/config/hooks.json"

fails=0
check() {
    local desc=$1; shift
    if "$@" >/dev/null 2>&1; then echo "ok   $desc"; else echo "FAIL $desc"; fails=$((fails + 1)); fi
}
not() { ! "$@"; }
install() { "$repo/install" "$@" 2>&1; }
only_would() { ! grep -v '^would: ' <<<"$1" | grep -q .; }
hook_count() { jq "[.. | objects | select(.command? // \"\" | test(\"/hooks/no-em-dash \"))] | length" "$1"; }
has_codex() { command -v codex >/dev/null; }

if has_codex && [[ -z ${CODEX_BIN:-} ]]; then
    while IFS= read -r candidate; do
        if "$candidate" --version >/dev/null 2>&1; then
            export CODEX_BIN="$candidate"
            break
        fi
    done < <(type -aP codex)
fi

cp -a "$HOME" "$work/before"
check "reject a mistyped dry run" not install --dry-rnu
check "reject positional arguments" not install extra
check "reject empty arguments" not install ""
check "reject trailing arguments" not install --dry-run extra
check "reject repeated flags" not install --dry-run --dry-run
check "invalid arguments leave HOME alone" diff -qr "$work/before" "$HOME"
check "invalid arguments create no settings" not test -e "$repo/settings.json"

out=$(install --dry-run)
check "a dry run only says what it would do" only_would "$out"
check "a dry run creates nothing" not test -e "$HOME/.claude"
check "a dry run copies no settings" not test -e "$repo/settings.json"

install >/dev/null
check "skills are linked" test -L "$HOME/.claude/skills/full-send"
check "Antigravity gets the skills" test -L "$HOME/.gemini/config/skills/full-send"
check "Claude gets both hooks" test "$(hook_count "$HOME/.claude/settings.json")" = 2
check "Codex gets both hooks" test "$(hook_count "$HOME/.codex/hooks.json")" = 2
check "Cursor gets both hooks" test "$(hook_count "$HOME/.cursor/hooks.json")" = 2
check "a Cursor hook that is not ours survives" grep -q '"mine"' "$HOME/.cursor/hooks.json"
check "Antigravity gets both hooks" test "$(hook_count "$HOME/.gemini/config/hooks.json")" = 2
check "under one jstack name" jq -e 'keys == ["jstack-no-em-dash", "mine"]' "$HOME/.gemini/config/hooks.json"
check "an Antigravity hook that is not ours survives" jq -e '.mine.Stop[0].command == "mine"' "$HOME/.gemini/config/hooks.json"
if has_codex; then
    check "Codex trusts both hooks" test "$(grep -c trusted_hash "$HOME/.codex/config.toml")" = 2
fi
check "a second run prints nothing" test -z "$(install)"

settings="$repo/settings.json"
jq '.permissions.allow = ["Bash(ls)"] | .hooks.Stop = [{hooks: [{type: "prompt", prompt: "p"}]}]' "$settings" >"$work/s"
cat "$work/s" >"$settings"
install >/dev/null
check "Claude permissions survive a hook without a command" jq -e '.permissions.allow == ["Bash(ls)"]' "$settings"
check "a prompt hook survives" jq -e '.hooks.Stop[0].hooks[0].prompt == "p"' "$settings"
echo '{not json' >"$HOME/.cursor/hooks.json"
check "a file jq cannot read stops install" not install
check "and is left as it was" grep -q '^{not json$' "$HOME/.cursor/hooks.json"
echo '{"version": 1, "hooks": {"stop": [{"command": "mine"}]}}' >"$HOME/.cursor/hooks.json"
install >/dev/null

alt="$work/alt"
cp -a "$HOME" "$alt"
mkdir -p "$work/elsewhere"
in_alt() { HOME="$alt" CODEX_HOME="$alt/.codex" "$repo/install" "$@" 2>&1; }
dirs=(.claude/skills .agents/skills .gemini/config/skills .claude/agents .cursor/agents)
for rel in "${dirs[@]}"; do
    d="$alt/$rel" kind=${rel##*/} name=full-send stale=gone
    if [[ $kind == agents ]]; then name=comment-sicko.md stale=gone.md; fi
    ln -s "$repo/$kind/$stale" "$d/$stale"
    ln -s /nowhere/foreign "$d/foreign"
    ln -s ../gone-relative "$d/relative"
    ln -s "$repo-sibling/$kind/sibling" "$d/sibling"
    ln -s "$repo/$kind/gone-alias" "$d/alias"
    ln -s "$repo/$kind/newline"$'\n' "$d/newline"
    ln -s "$work/elsewhere" "$d/live"
    ln -sfn "/nowhere/$name" "$d/$name"
done
cp -a "$alt" "$work/alt-before"
out=$(in_alt --dry-run)
same_links() { for rel in "${dirs[@]}"; do diff -qr --no-dereference "$1/$rel" "$2/$rel" || return 1; done; }
check "a dry run over foreign links changes nothing" same_links "$work/alt-before" "$alt"
first=$(in_alt)
for rel in "${dirs[@]}"; do
    d="$alt/$rel" kind=${rel##*/} name=full-send stale=gone
    if [[ $kind == agents ]]; then name=comment-sicko.md stale=gone.md; fi
    check "$rel: previews stale removal" grep -Fq "would: pruned  $d/$stale " <<<"$out"
    check "$rel: previews the conflict" grep -Fq "conflict: $d/$name " <<<"$out"
    check "$rel: never previews linking over the conflict" not grep -Fq "would: linked  $d/$name" <<<"$out"
    check "$rel: a stale jstack link is pruned" not test -L "$d/$stale"
    for l in foreign relative sibling alias live newline; do
        check "$rel: a foreign $l link survives" diff --no-dereference "$work/alt-before/$rel/$l" "$d/$l"
    done
    check "$rel: a broken foreign link with a jstack name is kept" test "$(readlink "$d/$name")" = "/nowhere/$name"
    check "$rel: and reported" grep -q "^conflict: $d/$name " <<<"$first"
done
check "a repeat run only repeats the conflicts" test -z "$(in_alt | grep -v '^conflict: ')"
ln -sfn "$work/elsewhere" "$alt/.claude/skills/full-send"
in_alt >/dev/null
check "a live link with a jstack name is still replaced" \
    test "$(readlink "$alt/.claude/skills/full-send")" = "$repo/skills/full-send"

if has_codex; then
    sed -i '0,/trusted_hash = "[^"]*"/s//trusted_hash = "sha256:0"/' "$HOME/.codex/config.toml"
    check "a dry run says it would renew a stale trust" only_would "$(install --dry-run)"
    check "a stale Codex trust is renewed" grep -q '^codex   trusted ' <<<"$(install)"
    check "and the run after is quiet again" test -z "$(install)"
fi

dash=$'\u2014'
hook() { "$repo/hooks/no-em-dash" "$1" <<<"$2" >/dev/null 2>&1; }
blocked() { not hook "$@"; }
says() { "$repo/hooks/no-em-dash" "$1" <<<"$2" 2>/dev/null | grep -q "$3"; }
edit() { jq -nc --arg e "$1" --arg t "$2" --arg o "$3" --arg n "$4" \
    '{hook_event_name: $e, tool_name: $t, tool_input: {file_path: "/f", old_string: $o, new_string: $n}}'; }
shell() { jq -nc --arg e "$1" --arg c "$2" '{hook_event_name: $e, tool_name: "Bash", tool_input: {command: $c}}'; }
patch() { jq -nc --arg p "$1" '{hook_event_name: "PostToolUse", tool_name: "apply_patch", tool_input: {command: $p}}'; }

check "an edit that writes an em dash is flagged" blocked claude "$(edit PostToolUse Edit a "a $dash b")"
check "an edit that removes one passes" hook claude "$(edit PostToolUse Edit "a $dash b" "a, b")"
check "a commit message with one is blocked" blocked claude "$(shell PreToolUse "git commit -m 'a $dash b'")"
check "git -C before commit is still blocked" blocked claude "$(shell PreToolUse "git -C /r commit -m '$dash'")"
check "git -c before tag is still blocked" blocked claude "$(shell PreToolUse "git -c a=b tag -m '$dash' v1")"
check "a search for one is allowed" hook claude "$(shell PreToolUse "grep '$dash' f")"
check "a Codex patch adding one is flagged" blocked codex "$(patch "*** Begin Patch
+a $dash b
*** End Patch")"
check "a Codex patch removing one passes" hook codex "$(patch "*** Begin Patch
-a $dash b
+a, b
*** End Patch")"
check "Cursor hears about an edit through additional_context" \
    says cursor "$(edit postToolUse StrReplace a "a $dash b" | jq -c '.cursor_version = "3"')" additional_context
check "Cursor is denied a commit with one" \
    says cursor "$(shell preToolUse "git commit -m '$dash'" | jq -c '.cursor_version = "3" | .tool_name = "Shell"')" '"deny"'
check "the Claude entry steps aside inside Cursor" \
    hook claude "$(edit postToolUse Write a "a $dash b" | jq -c '.cursor_version = "3"')"

agy() { jq -nc --arg t "$1" --argjson a "$2" '{hookEventName: "PreToolUse", cwd: "/", toolCall: {name: $t, args: $a}}'; }
check "Antigravity is denied a write with one" \
    says antigravity "$(agy write_file "$(jq -nc --arg c "a $dash b" '{Path: "/f", Content: $c}')")" '"deny"'
check "Antigravity is denied an edit that adds one" \
    says antigravity "$(agy edit_file "$(jq -nc --arg r "a $dash b" '{Path: "/f", Target: "a", Replacement: $r}')")" '"deny"'
check "Antigravity may edit one away" \
    not says antigravity "$(agy edit_file "$(jq -nc --arg t "a $dash b" '{Path: "/f", Target: $t, Replacement: "a, b"}')")" deny
check "Antigravity is denied a commit with one" \
    says antigravity "$(agy run_command "$(jq -nc --arg c "git commit -m '$dash'" '{CommandLine: $c}')")" '"deny"'
mkdir -p "$work/wt" && printf 'a %s b\n' "$dash" >"$work/wt/body.md"
check "Antigravity reads a body file from the command's own Cwd" \
    says antigravity "$(agy run_command "$(jq -nc --arg w "$work/wt" '{CommandLine: "gh pr create --body-file body.md", Cwd: $w}')")" '"deny"'
check "Antigravity runs other commands untouched" \
    test -z "$("$repo/hooks/no-em-dash" antigravity <<<"$(agy run_command '{"CommandLine": "echo ok"}')")"

if [ "$fails" -ne 0 ]; then echo "$fails failed"; exit 1; fi
echo "all passed"
