#!/usr/bin/env zsh
source "${PROMPT_BUILDER:?set PROMPT_BUILDER to a zpm-zsh/prompt-builder checkout}/ci/harness.zsh"

load_plugin colors

local stat_before=$(whence -w stat)

local root="$(mktemp -d)"
trap 'command rm -rf "$root"' EXIT

mkdir -p "$root/repo/.git/logs/refs" "$root/repo/sub" "$root/plain"
cd "$root/plain"
load_plugin pr-git-stash

run_hooks
assert_eq '' "$pr_git_stash" 'hidden outside a repository'

cd "$root/repo/sub"
run_hooks
assert_eq '' "$pr_git_stash" 'hidden when there is no stash log'

print -r -- $'a\nb' >| "$root/repo/.git/logs/refs/stash"
run_hooks
assert_eq ' ' "${pr_git_stash[1]}" 'output starts with one space'
assert_eq '≡ 2' "$(plain "${pr_git_stash# }")" 'two entries counted from a subdirectory'

print -r -- 'c' >> "$root/repo/.git/logs/refs/stash"
touch -d '+5 seconds' "$root/repo/.git/logs/refs/stash"
run_hooks
assert_eq '≡ 3' "$(plain "${pr_git_stash# }")" 'change of the log is picked up'

: >| "$root/repo/.git/logs/refs/stash"
touch -d '+10 seconds' "$root/repo/.git/logs/refs/stash"
run_hooks
assert_eq '' "$pr_git_stash" 'hidden when the log is empty'

mkdir -p "$root/repo/.git/worktrees/wt" "$root/wt"
print -r -- '../..' >| "$root/repo/.git/worktrees/wt/commondir"
print -r -- "gitdir: $root/repo/.git/worktrees/wt" >| "$root/wt/.git"
print -r -- $'a\nb\nc\nd' >| "$root/repo/.git/logs/refs/stash"
cd "$root/wt"
run_hooks
assert_eq '≡ 4' "$(plain "${pr_git_stash# }")" 'linked worktree uses the shared stash'

mkdir -p "$root/rel/real/logs/refs"
print -r -- 'a' >| "$root/rel/real/logs/refs/stash"
print -r -- 'gitdir: real' >| "$root/rel/.git"
cd "$root/rel"
run_hooks
assert_eq '≡ 1' "$(plain "${pr_git_stash# }")" 'relative gitdir pointer is followed'

PR_GIT_STASH_SYMBOL='%'
run_hooks
assert_eq '% 1' "$(plain "${pr_git_stash# }")" 'a literal % in the symbol is shown'
assert_eq 0 "$(plain "$pr_git_stash" | grep -c '%{')" 'a literal % does not open a prompt escape'
PR_GIT_STASH_SYMBOL=S
run_hooks
assert_eq 'S 1' "$(plain "${pr_git_stash# }")" 'PR_GIT_STASH_SYMBOL set after load takes effect'

assert_eq "$stat_before" "$(whence -w stat)" 'loading the plugin leaves the stat command unchanged'

harness_finish
