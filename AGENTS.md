# Agent Guide

## Project Summary

This repository centers on a single PowerShell module, `sessionizer.psm1`.

The module currently exports `wts`, which calls `WorktreeSessionizer` to:

- read the current repository's worktrees with `git worktree list`
- keep only entries that end with a branch marker like `[branch-name]`
- let the user pick one in `fzf`
- use the selected branch name as the `psmux` session name
- create that session when it does not already exist
- attach to it, or switch the active client when already inside a multiplexer session

When a new session is created, the layout is currently:

- window `nvim`: starts `pwsh -NoExit -Command nvim`
- window `agent`: starts `pwsh -NoExit -Command pi`
- a horizontal split in `agent` creating an extra shell pane in the same worktree

## Problem It Solves

The workflow is centered on Git worktrees plus `psmux` sessions.

Instead of manually changing directories in multiple panes when switching context, the module treats a Git worktree as the session selection unit. You choose a worktree once, then land in a session already rooted at that worktree.

## Files

- `sessionizer.psm1`: source of truth for module behavior
- `README.md`: user-facing usage and behavior notes
- `AGENTS.md`: contributor and agent guidance

## Current Behavior Notes

- Discovery is driven by `git worktree list` from the current working directory's repository. There is no workspace-root scan in the current implementation.
- The public command is `wts`.
- `wts` does not currently declare parameters.
- Session names are the selected branch names extracted from `git worktree list` output.
- Only worktree entries matching `\[.+\]$` are selectable, so detached or differently formatted entries are ignored.
- If the user cancels `fzf`, the function exits without error.
- Before creating a session, the code temporarily clears `$env:PSMUX_SESSION` so a new session can be spawned from inside an existing one.
- After selection, the code uses `psmux switch-client` when `$env:TMUX` is set; otherwise it uses `psmux attach`.

## External Dependencies

The module currently checks for these commands before continuing:

- `git`
- `psmux`
- `fzf`
- `awk`
- `tr`
- `pwsh`
- `nvim`
- `pi`

Keep docs and changes aligned with the real runtime behavior.

## Editing Guidance

- Keep the module ASCII unless the file already requires Unicode.
- Preserve the `wts` entrypoint unless the user explicitly asks to change the public command.
- Preserve the current worktree-driven flow unless the user asks for different discovery behavior.
- Be careful with `git worktree list` parsing; the current implementation depends on shell tools like `awk` and `tr`.
- Be careful with `psmux` target syntax, especially `${selectedBranch}:agent.0` when editing session layout behavior.
- If you change session naming, remember that names are currently derived directly from branch names.
- If you change interactive behavior, keep the no-selection path non-fatal.
- If you add new runtime tools, update both the dependency notes and any preflight checks if appropriate.

## Validation

Use these checks after editing:

```powershell
Import-Module .\sessionizer.psm1 -Force
Get-Command -Module sessionizer
(Get-Command wts).Parameters.Keys
$null = [System.Management.Automation.Language.Parser]::ParseFile((Resolve-Path .\sessionizer.psm1), [ref]$null, [ref]$null)
```

Manual verification is still required for the interactive `fzf` and `psmux` flow, especially:

- selecting a worktree from `git worktree list`
- confirming cancel/no-selection exits cleanly
- creating a new session with the expected `nvim` and `agent` windows
- confirming the `agent` window is split as expected
- reusing an existing session
- switching from inside an active multiplexer client
