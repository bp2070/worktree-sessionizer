# worktree-sessionizer

A small PowerShell module for jumping between Git worktrees by creating or reusing `psmux` sessions.

## What it does

The module exports a single public command, `wts`.

Running `wts` from inside a Git repository:

1. reads worktrees from `git worktree list`
2. filters to entries that end with a branch marker like `[feature/x]`
3. opens an `fzf` picker
4. uses the selected branch name as the `psmux` session name
5. creates the session if it does not already exist
6. attaches to the session, or switches the active client when already inside a multiplexer session

When a session is created, it currently sets up:

- a `nvim` window running `pwsh -NoExit -Command nvim`
- an `agent` window running `pwsh -NoExit -Command pi`
- an extra horizontally split pane in the `agent` window

## Requirements

The module currently checks for these commands on `PATH` before continuing:

- `git`
- `psmux`
- `fzf`
- `awk`
- `tr`
- `pwsh`
- `nvim`
- `pi`

## Usage

Import the module:

```powershell
Import-Module .\sessionizer.psm1 -Force
```

Run it from inside a repository that has Git worktrees:

```powershell
wts
```

## Current behavior details

- Worktree discovery is based on `git worktree list` in the current repository.
- `wts` currently takes no parameters.
- Session names are derived directly from the selected branch name.
- Entries that do not match the expected trailing `[branch]` format are ignored.
- If you cancel the `fzf` picker, the command exits without error.
- While creating a new session, the module temporarily clears `$env:PSMUX_SESSION` so session creation can work from inside an existing session.
- If `$env:TMUX` is set, the module uses `psmux switch-client`; otherwise it uses `psmux attach`.

## Development

Repository files:

- `sessionizer.psm1` - module source
- `AGENTS.md` - contributor and coding-agent guidance

Quick validation:

```powershell
Import-Module .\sessionizer.psm1 -Force
Get-Command -Module sessionizer
(Get-Command wts).Parameters.Keys
$null = [System.Management.Automation.Language.Parser]::ParseFile((Resolve-Path .\sessionizer.psm1), [ref]$null, [ref]$null)
```

Interactive behavior still needs manual verification, especially `fzf` selection and `psmux` session creation or attachment.
