---
name: claude-accounts
description: "Saved commands for running Claude Code under several accounts that share one configuration - start a session as another account, switch the VS Code panel, repair account links, add an account. Use when working with a Claude account other than the main one."
---

# Claude accounts

`~/.claude` is the `main` account and holds everything shared. Every other account is a folder
under `~/.claude-profiles` holding only its login; `claude/README.md` in the dotagents repo explains
the layout.

Start a terminal session on another account. Each profile folder also gets a shortcut named
`claude-<folder name in lower case>`.

```powershell
claude-as <Name>
claude-as main
```

Point the VS Code Claude panel at an account, then reload the window.

```powershell
cc-switch <Name>
cc-switch main
```

Repair every account's links to `~/.claude` and mirror the main account's user-scope MCP servers
(runs by itself on every session start).

```powershell
pwsh -NoProfile -File "$HOME\.claude\scripts\Sync-ClaudeAccounts.ps1"
```

Add an account: create its folder, link it, then log in once with `/login`.

```powershell
New-Item -ItemType Directory "$HOME\.claude-profiles\<Name>"; pwsh -NoProfile -File "$HOME\.claude\scripts\Sync-ClaudeAccounts.ps1"; claude-as <Name>
```

Show which login an account folder holds.

```powershell
claude-as <Name> auth status
```

Run a headless job on another account, only when the user asks for that account (read-only unless `-AllowEdits`).

```powershell
pwsh -NoProfile -File "$HOME\.agents\skills\delegate\Invoke-Agent.ps1" -Agent claude -Account <Name> -PromptFile <file> -WorkingDirectory <dir>
```
