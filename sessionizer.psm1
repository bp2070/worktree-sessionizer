function WorktreeSessionizer {
  $requiredCommands = @("git", "psmux", "fzf", "awk", "tr", "pwsh", "nvim", "pi")

  $missing = Test-CommandsExist -Commands $requiredCommands
  if ($missing) {
    Write-Warning "Dependency check failed!"
    foreach ($Cmd in $missing) {
      Write-Host "  [X] Missing required command: $Cmd" -ForegroundColor Red
    }
    
    return 1
  }

  $worktrees = git worktree list
  if($LASTEXITCODE) {
    return $LASTEXITCODE
  }

  $selectedEntry = $worktrees | `
    Where-Object { $_ -match '\[.+\]$' } | `
    fzf `
      --delimiter '\s+' --with-nth '-1' `
      --no-sort `
      --height 40% `
      --layout=reverse `
      --border `
      --preview 'git log --graph --decorate --color=always -n 2' `
      --preview-window 'right:70%:wrap' `
      --prompt 'Select worktree > '

  if (-not $selectedEntry) {
    return
  }

  $selectedPath = $selectedEntry | awk '{print $1}'
  $selectedBranch = $selectedEntry | awk '{print $3}' | tr -d '\[\]'

  psmux has-session -t $selectedBranch
  $sessionExists = $LASTEXITCODE -eq 0

  # clear session env var - this is necessary to
  # spawn a new session while already in a session
  $envPmuxSession = $env:PSMUX_SESSION
  $env:PSMUX_SESSION = $null

  # if session does not exist create it
  if(-not $sessionExists) {
    psmux new -d -s $selectedBranch -c $selectedPath -n "nvim" "pwsh -NoExit -Command nvim"
    psmux new-window -d -t $selectedBranch -c $selectedPath -n "agent" "pwsh -NoExit -Command pi"
    psmux split-window -d -h -t "${selectedBranch}:agent.0" -c $selectedPath
  }
  
  # restore session env var
  $env:PSMUX_SESSION = $envPmuxSession

  if($env:TMUX) {
    psmux switch-client -t $selectedBranch
  } else {
    psmux attach -t $selectedBranch
  }
}

function Test-CommandsExist {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string[]]$Commands
    )

    # Filter the list and return ONLY the commands that do not exist
    $Missing = foreach ($Command in $Commands) {
        if (-not (Get-Command -Name $Command -ErrorAction SilentlyContinue)) {
            $Command
        }
    }

    return $Missing
}

function wts {
  WorktreeSessionizer
}

Export-ModuleMember -Function wts
