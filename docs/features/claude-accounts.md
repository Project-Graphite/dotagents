# Claude accounts

Claude accounts let several Claude Code logins on one Windows machine share the same rules, settings, skills, plugins and chat history, with only the login differing per account.

## Layout

`~/.claude` belongs to the `main` account and holds the only real copy of everything shared. Every other account is a folder under `~/.claude-profiles`.

| Location | Contents |
| :--- | :--- |
| `~/.claude`, `~/.claude.json` | The `main` account and all shared configuration. |
| `~/.claude-profiles\<Name>\.credentials.json`, `.claude.json` | That account's login and per-account state. |
| `~/.claude-profiles\<Name>\backups` | Backups of that account's `.claude.json`. |
| Every other folder in a profile | Junction to the folder of the same name in `~/.claude`. |
| `CLAUDE.md`, `settings.json`, `history.jsonl`, `keybindings.json` in a profile | Hard link to the file in `~/.claude`. |

Any folder under `~/.claude-profiles` is an account. No further configuration is needed.

## Behaviour

`Sync-ClaudeAccounts.ps1` runs at the start of every Claude Code session through the `SessionStart` hook, and before `claude-as` and each delegated Claude job.

- Creates and repairs the junctions and hard links.
- Merges what an account wrote into its own folder back into `~/.claude`. The newest file wins.
- Copies the `mcpServers` of the main account's `~/.claude.json` into each profile's `.claude.json`.
- Rewrites account-specific paths in `plugins\installed_plugins.json` and `plugins\known_marketplaces.json` to `~/.claude`.
- Prints the changes it made, or nothing.
- Runs `~/dotagents/sync.ps1 -BackUpMemory`.

A folder that is in use and cannot be renamed is reported as `still separate (in use, retried next session)` and is retried at the next session.

## Limits

| Limit | Detail |
| :--- | :--- |
| Shared files can drift briefly | A tool that replaces a file instead of editing it, as Claude Code does for `settings.json`, leaves other accounts on the old copy until the next sync. |
| The default model is shared | `"model"` in `~/.claude\settings.json` applies to every account, and `/model` in any session rewrites it. An account that cannot use the shared model fails at startup. |
| claude.ai connectors are per account | They are configured on claude.ai. MCP servers added to the main account with `claude mcp add -s user` are copied by the sync. |
| Plugin lists record absolute paths | The sync rewrites them to `~/.claude`. |

## Removing an account

Remove the junctions first so nothing in `~/.claude` is deleted with the profile.

```powershell
$account = "$HOME\.claude-profiles\<Name>"
Get-ChildItem $account -Directory -Force | Where-Object LinkType -eq 'Junction' | ForEach-Object { [IO.Directory]::Delete($_.FullName, $false) }
Remove-Item $account -Recurse -Force
```

Commands are in [Claude account commands](../reference/claude-commands.md).
