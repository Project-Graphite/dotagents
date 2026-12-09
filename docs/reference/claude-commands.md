# Claude account commands

These commands come from `claude/scripts/claude-accounts.ps1` and `claude/scripts/Sync-ClaudeAccounts.ps1`, which sync mirrors to `~/.claude/scripts`.

## Load the commands

Add this line to the PowerShell profile of every shell in use (Windows PowerShell and PowerShell 7), then open a new terminal.

```powershell
Add-Content $PROFILE '. "$HOME\.claude\scripts\claude-accounts.ps1"'
```

## Commands

| Command | Options | Description |
| :--- | :--- | :--- |
| `claude-as <Name> [claude arguments]` | `<Name>` is `main` or a folder name under `~/.claude-profiles`. | Runs `Sync-ClaudeAccounts.ps1`, then runs `claude` with `CLAUDE_CONFIG_DIR` set to the profile. The variable is restored afterwards. |
| `claude-<name>` | One per folder under `~/.claude-profiles`, with the folder name in lower case. | Shortcut for `claude-as '<Name>'`. |
| `cc-switch <Name>` | `<Name>` is `main` or a profile name. | Sets or removes `CLAUDE_CONFIG_DIR` in the `claudeCode.environmentVariables` array of VS Code's user `settings.json` at `%APPDATA%\Code\User\settings.json`. Reload the window to apply. |
| `pwsh -NoProfile -File "$HOME\.claude\scripts\Sync-ClaudeAccounts.ps1"` | None | Repairs the links of every account. See [Claude accounts](../features/claude-accounts.md). |
| `claude-as <Name> auth status` | Arguments after the name go to `claude`. | Shows the login that an account holds. |

`cc-switch` requires `"claudeCode.environmentVariables": []` to exist in VS Code's user `settings.json` and stops when it is missing.

## Add an account

```powershell
New-Item -ItemType Directory "$HOME\.claude-profiles\<Name>"
pwsh -NoProfile -File "$HOME\.claude\scripts\Sync-ClaudeAccounts.ps1"
claude-as <Name>
```

Run `/login` once in the session. Check the result with `claude-as main auth status` and `claude-as <Name> auth status`.
