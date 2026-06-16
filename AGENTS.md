# Agent Guide

## Project Summary

This repository contains a single PowerShell module, `sessionizer.psm1`.

Its exported entrypoint is `psx`, which calls `PsmuxSessionizer` to:

- list directories under `$HOME/workspace`
- let the user choose one with `fzf`
- create a `psmux` session for that directory if needed
- attach or switch to that session
- launch `nvim` in one pane for a new session

## Problem It Solves

The intended workflow is a multi-pane `psmux` setup where the user often works across multiple Git worktrees for the same repository.

The main pain point is that switching branches by changing worktrees normally requires manually `cd`-ing each pane into the new worktree. This module is meant to reduce that friction by making the worktree the unit of session selection, so changing context means switching to a prepared `psmux` session instead of re-pointing several existing panes by hand.

## Files

- `sessionizer.psm1`: source of truth for module behavior

## External Dependencies

The module assumes these executables are available on `PATH`:

- `psmux`
- `fzf`
- `nvim`

## Editing Guidance

- Keep the module ASCII unless the file already requires Unicode.
- Preserve the `psx` entrypoint unless the user explicitly asks to change the public command.
- Prefer configurable inputs over hard-coded machine-specific paths.
- Optimize for fast worktree switching in a multi-pane session workflow.
- Be careful with `psmux` target syntax for sessions, windows, and panes; avoid hard-coded pane assumptions when possible.
- If you change interactive behavior, keep the no-selection path non-fatal.

## Validation

Use these checks after editing:

```powershell
Import-Module .\sessionizer.psm1 -Force
Get-Command -Module sessionizer
$null = [System.Management.Automation.Language.Parser]::ParseFile((Resolve-Path .\sessionizer.psm1), [ref]$null, [ref]$null)
```

Manual verification is still required for the interactive `fzf` and `psmux` flow.
