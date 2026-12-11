#!/usr/bin/env zsh

0="${${ZERO:-${0:#$ZSH_ARGZERO}}:-${(%):-%N}}"
0="${${(M)0:#/*}:-$PWD/$0}"

: ${PR_GIT_STASH_SYMBOL:='≡'}

if (( $+functions[zpm] )); then zpm load zpm-zsh/colors; fi

zmodload -F zsh/stat b:zstat

typeset -g pr_git_stash=''
typeset -g _pr_git_stash_key=''
typeset -gi _pr_git_stash_count=0

function _pr_git_stash() {
  pr_git_stash=''
  setopt localoptions extendedglob

  # Find the nearest .git (a directory, or a file pointing to the git dir).
  local dir=$PWD gitdir='' line
  while true; do
    if [[ -d $dir/.git ]]; then
      gitdir=$dir/.git
      break
    elif [[ -f $dir/.git ]]; then
      read -r line < $dir/.git 2>/dev/null
      [[ $line == gitdir:* ]] || return 0
      gitdir=${line#gitdir:}
      gitdir=${gitdir##[[:space:]]#}
      [[ $gitdir == /* ]] || gitdir=$dir/$gitdir
      break
    fi
    [[ $dir == / || -z $dir ]] && return 0
    dir=${dir:h}
  done

  # A linked worktree keeps the shared stash in its common git dir.
  if [[ -f $gitdir/commondir ]]; then
    local common
    read -r common < $gitdir/commondir 2>/dev/null
    if [[ -n $common ]]; then
      [[ $common == /* ]] && gitdir=$common || gitdir=$gitdir/$common
    fi
  fi

  local log=${gitdir:A}/logs/refs/stash
  [[ -f $log ]] || return 0

  # The log is counted again only when its path, modification time or size changes.
  local -A st
  zstat -H st -- $log 2>/dev/null || return 0
  local key="$log|${st[mtime]}|${st[size]}"
  if [[ $key != "$_pr_git_stash_key" ]]; then
    _pr_git_stash_count=0
    if (( st[size] > 0 )); then
      local -a lines=( "${(@f)$(<$log)}" )
      _pr_git_stash_count=${#lines}
    fi
    _pr_git_stash_key=$key
  fi

  (( _pr_git_stash_count > 0 )) || return 0

  pr_git_stash=" %{${c[yellow]}${c[bold]}%}${PR_GIT_STASH_SYMBOL//\%/%%} ${_pr_git_stash_count}%{${c[reset]}%}"
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _pr_git_stash
add-zsh-hook chpwd _pr_git_stash
_pr_git_stash
