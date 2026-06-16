function PsmuxSessionizer {
    # 1. Define where your worktrees / repositories live
    # Change this path to wherever you keep your main dev directories
    $SearchPath = "$home/workspace" 

    # 2. Get directories and pipe them into fzf
    $SelectedPath = Get-ChildItem -Path $SearchPath -Directory | 
                    Select-Object -ExpandProperty FullName | 
                    fzf --prompt="Select Worktree > " --height=40% --reverse

    # If the user pressed ESC or didn't pick anything, exit cleanly
    if (-not $SelectedPath) { return }

    # 3. Create a clean session name (replace dots/spaces with hyphens)
    $SessionName = Split-Path $SelectedPath -Leaf
    $SessionName = $SessionName -replace '\.', '-' -replace ' ', '-'

    # 4. Check if the psmux session already exists
    $SessionExists = psmux list-sessions -F "#S" 2>$null | Where-Object { $_ -eq $SessionName }

    if (-not $SessionExists) {
        # Create a new detached session, explicitly setting the starting directory (-c)
        psmux new-session -d -s $SessionName -c $SelectedPath
        psmux split-window -h -t $SessionName -c $SelectedPath
        psmux split-window -v -t $SessionName -c $SelectedPath
        psmux send-keys -t "$SessionName:1.1" "nvim" Enter
    }

    # 5. Switch or attach to the session
    if ($env:TMUX) {
        # If we are already inside a psmux session, switch the client
        psmux switch-client -t $SessionName
    } else {
        # If we are in a vanilla terminal, attach to it
        psmux attach-session -t $SessionName
    }
}

function psx {
  PsmuxSessionizer
}

Export-ModuleMember -Function psx
