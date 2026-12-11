# Plugin for ZSH who display the number of git stash entries

Plugin creates a global variable `pr_git_stash` with the number of stash entries of the current repository that can be displayed in prompts, for example `≡ 2`.

The count is the number of lines of `logs/refs/stash` in the git directory. It is read without forking and only again when the file's modification time or size changes. Repositories whose `.git` is a file (worktrees, submodules) are followed to their git directory; linked worktrees use the shared stash of the main repository. The segment is hidden outside a repository and when the stash is empty.

### Example

```sh
PROMPT='$pr_git_stash ...REST OF PROMPT'
```

## Settings

Set these before the prompt is drawn; they are read on every prompt.

| Variable | Default | Description |
|---|---|---|
| `PR_GIT_STASH_SYMBOL` | `≡` (U+2261, identical to) | Symbol before the number |

## Limitations

Repositories that use the reftable ref backend (`git init --ref-format=reftable`) have no `logs/refs/stash` file, so the segment stays hidden there. Reading the stash would need a `git` fork on every prompt.

## Installation

### This plugin depends on [zsh-colors](https://github.com/zpm-zsh/colors)

If you don't use [zpm](https://github.com/zpm-zsh/zpm), install it manually and activate it before this plugin.

### If you use my [ZPM](https://github.com/zpm-zsh/zpm)

* Add `zpm load zpm-zsh/pr-git-stash` into your `.zshrc`
