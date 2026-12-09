# Getting started

## Requirements

Windows 11, Git, the GitHub CLI (`gh`), PowerShell 7 and at least one of Claude Code, Codex and Antigravity. Run every command in PowerShell 7 (`pwsh`).

## Set up

1. **Make a private copy.** Select **Use this template** on GitHub and create a **private** repository, because it will hold your rules, plans and task records. Clone it to `~/dotagents`; the hooks expect it there. Delete the `.github` folder from your copy.

   ```powershell
   git clone https://github.com/<you>/dotagents "$HOME\dotagents"
   ```

2. **Start each agent once, then close it.** This creates `~/.claude`, `~/.codex` and `~/.gemini`. An agent that is not installed is skipped.
3. **List your workspaces** in `dotagents.config.psd1` and rename `workspaces\example` to match the first one.

   ```powershell
   Workspaces = @(
       @{ Name = 'work'; Root = 'C:\Code\work' }
   )
   ```

4. **Keep what you have.** The next step overwrites `~/.agents/AGENTS.md`, `~/.claude/CLAUDE.md`, skills of the same name and each workspace's `AGENTS.md`. Move your existing rules into `agents\AGENTS.md` and your skills into `agents\skills` first, then delete the old `~/.claude/skills` and `~/.gemini/config/skills` folders so they can become junctions.
5. **Restore and link.** This writes every file from the repo to its real location and prints a `Linked` line per pointer.

   ```powershell
   & "$HOME\dotagents\sync.ps1" -Restore
   ```

6. **Add the session-start hooks** that repair the pointers. Merge `claude/settings.example.json`, `codex/hooks.example.json` and `antigravity/hooks.example.json` into each agent's own file. `claude/README.md`, `codex/setup.md` and `antigravity/setup.md` have the details.
7. **Fill in "About the user"** at the top of `~/.agents/AGENTS.md`, then sync and publish.

   ```powershell
   & "$HOME\dotagents\sync.ps1" -Publish "Set up dotagents"
   ```

On a second machine, or after a reinstall, run steps 1, 2, 5 and 6 only.

Next: [Architecture](architecture.md).
