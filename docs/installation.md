# Installation

This page lists the requirements for dotagents and the steps that set it up from the template repository.

## Requirements

| Component | Version |
| :--- | :--- |
| Windows | 11 |
| PowerShell | 7 (`pwsh`) |
| Git | Any current release |
| GitHub CLI (`gh`) | Any current release, signed in |
| Agent | At least one of Claude Code, Codex and Antigravity |

Junctions, hard links, `robocopy` and `fsutil` do the linking and copying, so the sync runs on Windows only. Hard links are used because symbolic links need administrator rights.

## Install

1. Select **Use this template** on GitHub and create a **private** repository. The repository holds rules, plans and task records. The `backup` skill refuses to run against a public repository.
2. Clone the repository to `~/dotagents`. The session-start hooks expect it at that path.

   ```powershell
   git clone https://github.com/<you>/dotagents "$HOME\dotagents"
   ```

3. Delete the `.github` folder from the clone. It belongs to the template repository.
4. Start each installed agent once, then close it. This creates `~/.claude`, `~/.codex` and `~/.gemini`. A pointer whose agent home does not exist is skipped.
5. Set `Workspaces` in `dotagents.config.psd1`, and rename `workspaces\example` to match the first entry.

   ```powershell
   Workspaces = @(
       @{ Name = 'work'; Root = 'C:\Code\work' }
   )
   ```

6. Move existing rules into `agents\AGENTS.md` and existing skills into `agents\skills` in the repository. Step 7 overwrites `~/.agents/AGENTS.md`, `~/.claude/CLAUDE.md`, skills of the same name and each workspace's `AGENTS.md`.
7. Delete the old `~/.claude/skills` and `~/.gemini/config/skills` folders so they can become junctions. The sync stops with an error when either exists as a real folder.
8. Restore and link. This writes every tracked file from the repository to its real location and prints a `Linked` line per pointer.

   ```powershell
   & "$HOME\dotagents\sync.ps1" -Restore
   ```

9. Merge the hook templates into each agent's own file. Each hook runs `sync.ps1 -BackUpMemory` at session start, which repairs the pointers and pushes the [memory](features/memory.md) to the repository.

   | Template | Merge into |
   | :--- | :--- |
   | `claude/settings.example.json` | `~/.claude/settings.json` (replace `<you>` with the Windows user folder name) |
   | `codex/hooks.example.json` | `~/.codex/hooks.json` |
   | `antigravity/hooks.example.json` | `~/.gemini/config/hooks.json` |

   Merge `codex/config.example.toml` into `~/.codex/config.toml` as well, replacing `<you>` with the Windows user folder name. See [Configuration](configuration.md).
10. Fill in the "About the user" section at the top of `~/.agents/AGENTS.md`.
11. Publish.

    ```powershell
    & "$HOME\dotagents\sync.ps1" -Publish "Set up dotagents"
    ```

On a second machine or after a reinstall, run steps 2, 4, 8 and 9. After a reinstall, run the `backup` skill's `Restore` action once `sync.ps1 -Restore` has finished (see [Backup](features/backup.md)).

## Verify

1. `sync.ps1 -Restore` prints one `Linked <path>` line for each pointer that was created.
2. The pointers exist.

   ```powershell
   Get-Item "$HOME\.claude\skills", "$HOME\.gemini\config\skills" | Select-Object FullName, LinkType
   fsutil hardlink list "$HOME\.codex\AGENTS.md"
   ```

   The two folders report `Junction`. The hard link list for `~/.codex/AGENTS.md` includes `~/.agents/AGENTS.md`.
3. A second run of `sync.ps1 -LinkOnly` prints nothing.

## Update

Run `& "$HOME\dotagents\sync.ps1"` to refresh the repository from the real locations and receive changes pushed from other machines. Add `-Publish "<message>"` to commit and push. See [Sync](features/sync.md).

The template's own later changes are not merged by the script. Copy them into the private repository with Git.

## Uninstall

The script has no uninstall command. To remove the setup, delete the junctions and hard links it created, then the hub folders:

| Remove | Path |
| :--- | :--- |
| Junctions | `~/.claude/skills`, `~/.gemini/config/skills`, `<workspace>\.claude\skills` |
| Hard links | `~/.codex/AGENTS.md`, `~/.gemini/AGENTS.md` |
| Session-start hooks | The entries merged in step 9 |

Delete a junction with `[IO.Directory]::Delete(<path>, $false)` so the folder it points to is kept.
