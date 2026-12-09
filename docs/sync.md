# Sync

`sync.ps1` takes three parameters.

| Command | What it does |
| --- | --- |
| `& "$HOME\dotagents\sync.ps1"` | Repairs the pointers, copies each real path into its repo folder, pulls from GitHub and writes received changes back, then prints the repo status |
| `& "$HOME\dotagents\sync.ps1" -Publish "message"` | The same, then commits everything with that message and pushes |
| `& "$HOME\dotagents\sync.ps1" -LinkOnly` | Repairs the pointers only: no copying, no network |
| `& "$HOME\dotagents\sync.ps1" -Restore` | New machine only: writes every tracked file from the repo to its real location, then creates the pointers |

## One run, step by step

1. **Repair.** Each pointer is connected. A folder pointer becomes a junction. For a file pointer, if the hard link was replaced by a tool, the newer copy is written into the hub and the link is made again. A pointer whose agent home does not exist is skipped.
2. **Mirror.** Each tracked path is copied into its repo folder. Directories are mirrored with `robocopy`; a source that no longer exists removes its mirror.
3. **Receive.** New commits on the remote are merged fast-forward. Files they add, change or delete under `agents/` and `workspaces/` are written back to their real locations and printed as `Received <path>`.
4. **Publish.** With `-Publish`, everything is committed and pushed.

## Safety checks

- The sync stops before copying anything when a source root is missing, because the mirror of a missing folder would be deleted and pushed.
- It stops without writing back when local and remote changes conflict in the repo, or when the repo has commits that origin does not.
- `settings.local.json` is excluded from every directory copy.
