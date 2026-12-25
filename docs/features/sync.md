# Sync

Sync is the behaviour of `sync.ps1`, which connects every agent to the hubs, mirrors the hubs into the repository, and exchanges changes with GitHub.

## Modes

| Command | Behaviour |
| :--- | :--- |
| `& "$HOME\dotagents\sync.ps1"` | Repairs the pointers, copies each real path into its repository folder, pulls from GitHub, writes received changes back, and prints the repository status. |
| `& "$HOME\dotagents\sync.ps1" -Publish "message"` | Runs the same steps, then commits everything with the message and pushes. |
| `& "$HOME\dotagents\sync.ps1" -LinkOnly` | Repairs the pointers only. No copying and no network access. |
| `& "$HOME\dotagents\sync.ps1" -BackUpMemory` | Repairs the pointers, then commits and pushes `agents\memory` only. The session-start hooks run it. |
| `& "$HOME\dotagents\sync.ps1" -Restore` | Writes every tracked file from the repository to its real location, then creates the pointers. For a new machine. |

## One run

1. **Repair.** Each pointer is connected.
   - A folder pointer becomes a junction. A real folder or a junction to another target at the link path stops the run with an error.
   - A file pointer is a hard link. When a tool has replaced the link with its own file, the newer of the two files is written into the hub and the link is made again.
   - A pointer whose agent home or target does not exist is skipped.
2. **Mirror.** Each tracked path is copied into its repository folder. Folders use `robocopy /MIR`, so a file deleted at the source is deleted from the mirror. A source that no longer exists removes its mirror.
3. **Receive.** New commits on the remote branch are merged fast-forward. Each file that they add, change or delete under `agents\` or `workspaces\` is written back to its real location and printed as `Received <path>`. Uncommitted changes are stashed during the merge and restored afterwards.
4. **Publish.** With `-Publish`, `git add -A`, `git commit` and `git push` run. A failed commit stops the run before the push.

## Memory backup

`-BackUpMemory` copies `~/.agents/memory` into `agents\memory`, commits that folder as `Update memory` and pushes. Other changes in the repository stay uncommitted. It ends without network access when the memory has not changed, and does nothing when `~/.agents/memory` does not exist.

It stops without committing when GitHub cannot be reached, when origin has newer commits, or when the repository has unpushed commits outside the memory. The entries stay on the machine and the next session start tries again.

## Restore

`-Restore` copies folders with `robocopy /E`, which adds and overwrites files and removes none. Where both a hub file and its pointer exist as separate files, the pointer is deleted first so the hard link can be created. The run ends after the pointers are connected. It does not mirror, fetch or publish.

## Safety checks

| Check | Effect |
| :--- | :--- |
| A source root is missing: `~/.agents` or a workspace `Root` | The run stops before copying, because the mirror of a missing folder would be deleted and pushed. |
| Local and remote changes conflict in the repository | The run stops without writing back. |
| The repository has commits that origin does not | The run stops without writing back. |
| `robocopy` exits with status 8 or higher | The run stops with the path that failed. |
| `settings.local.json` | Excluded from every directory copy. |

## Related settings

`Workspaces` and `InstalledSkills` in `dotagents.config.psd1`. See [Configuration](../configuration.md).
