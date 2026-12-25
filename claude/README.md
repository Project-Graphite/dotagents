# Claude Code: several accounts, one configuration

This folder mirrors `~/.claude`. It also carries a setup that lets several Claude Code logins share
one configuration on a Windows machine: the same rules, settings, skills, plugins and chat history,
with only the login differing per account. With one account, you still want the session-start hook,
because it repairs the hub's pointers.

The rules and skills themselves live in the shared hub, `~/.agents`, which Codex and Antigravity
read too: `~/.claude/CLAUDE.md` only imports `~/.agents/AGENTS.md`, and `~/.claude/skills` is a
junction to `~/.agents/skills`.

## How it is laid out

`~/.claude` belongs to the `main` account and is the only real copy of everything shared. Every
other account is a folder under `~/.claude-profiles` that holds its login and links back.

| Location | What it holds |
| --- | --- |
| `~/.claude` and `~/.claude.json` | The `main` account and all shared configuration |
| `~/.claude-profiles\<Name>\.credentials.json`, `.claude.json` | That account's login and per-account state |
| `~/.claude-profiles\<Name>\backups` | Claude's backups of that account's `.claude.json` |
| Every other folder in a profile | Junction to the same folder in `~/.claude` |
| `CLAUDE.md`, `settings.json`, `history.jsonl`, `keybindings.json` in a profile | Hard link to the file in `~/.claude` |

- `scripts\Sync-ClaudeAccounts.ps1` creates and repairs the links, merges anything an account
  wrote into its own folder back into `~/.claude` (newest file wins), copies the main account's
  user-level MCP servers into each profile, and runs `~/dotagents/sync.ps1 -BackUpMemory`, which
  repairs the pointers and pushes the memory. The `SessionStart` hook in `settings.example.json`
  runs it at the start of every session.
- `scripts\claude-accounts.ps1` defines `claude-as`, one `claude-<name>` shortcut per profile
  folder, and `cc-switch` for VS Code.
- The `delegate` skill lets a session hand a job to another account, or to Codex or Antigravity.

## Set it up

Needs PowerShell 7 (`pwsh`) and Claude Code; the commands you type also work in Windows PowerShell
5.1.

1. Merge `settings.example.json` into `~/.claude\settings.json`, replacing `<you>` with your
   Windows user folder name. It adds the session-start hook and turns off AI attribution in commits
   and pull requests.
2. Load the commands in every shell you use. Run this once in Windows PowerShell and once in
   PowerShell 7, then open a new terminal.

   ```powershell
   Add-Content $PROFILE '. "$HOME\.claude\scripts\claude-accounts.ps1"'
   ```

3. For `cc-switch`, add this line to VS Code's user `settings.json`; `cc-switch` edits it and stops
   if it is missing.

   ```json
   "claudeCode.environmentVariables": []
   ```

4. Add each extra account, then log it in once with `/login`.

   ```powershell
   New-Item -ItemType Directory "$HOME\.claude-profiles\<Name>"
   pwsh -NoProfile -File "$HOME\.claude\scripts\Sync-ClaudeAccounts.ps1"
   claude-as <Name>
   ```

5. Check it. Each line should show the right login, and the sync should print nothing.

   ```powershell
   claude-as main auth status
   claude-as <Name> auth status
   pwsh -NoProfile -File "$HOME\.claude\scripts\Sync-ClaudeAccounts.ps1"
   ```

## Daily use

| To do this | Run |
| --- | --- |
| Start a terminal session as another account | `claude-as <Name>` or `claude-<name>` |
| Make an account the one VS Code uses | `cc-switch <Name>`, then **Developer: Reload Window** |
| Go back to the main account in VS Code | `cc-switch main`, then reload the window |
| Hand a job to another account | Ask Claude to "use <Name> for this" |

## Things to know

- **Shared files can drift for a short time.** Symbolic links need admin rights on Windows, so the
  shared files are hard links. A tool that replaces a file instead of editing it in place (Claude
  Code does this when it writes `settings.json`) leaves the other accounts on the old copy. The
  sync repairs it at the next session start, and `claude-as` and hand-offs run the sync before
  they launch.
- **The default model is shared.** `"model"` in `~/.claude\settings.json` applies to every account,
  and `/model` in any session rewrites it for all of them. Pick a model every account may use: an
  account that cannot use the shared default fails at startup.
- **claude.ai connectors are per account.** They are configured on claude.ai and cannot be shared
  from this machine. MCP servers added with `claude mcp add -s user` on the main account are
  copied to the other accounts by the sync.
- **Plugin lists record absolute paths.** Whichever account last refreshed its plugins writes its
  own profile folder into the shared plugin lists. The sync rewrites those paths to `~/.claude`.
- **New accounts need no configuration.** Any folder under `~/.claude-profiles` is an account.

## Remove an account

Remove the junctions first so nothing in `~/.claude` is deleted with the profile.

```powershell
$account = "$HOME\.claude-profiles\<Name>"
Get-ChildItem $account -Directory -Force | Where-Object LinkType -eq 'Junction' | ForEach-Object { [IO.Directory]::Delete($_.FullName, $false) }
Remove-Item $account -Recurse -Force
```
