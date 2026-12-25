# Skill scripts

The scripts shipped inside skills are `Invoke-Agent.ps1` and `Get-AgentSession.ps1` (skill `delegate`), `Get-Reactions.ps1` (skill `memory-sweep`) and `Backup-Content.ps1` (skill `backup`). The first three require PowerShell 7.

## Invoke-Agent.ps1

`~/.agents/skills/delegate/Invoke-Agent.ps1` runs one job as a headless session of another agent.

```powershell
pwsh -NoProfile -File "$HOME\.agents\skills\delegate\Invoke-Agent.ps1" -Agent codex -PromptFile "<prompt file>" -WorkingDirectory "<project directory>"
```

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `-Agent` | `claude`, `codex`, `antigravity` | required | Target agent. |
| `-PromptFile` | path | required | File that holds the self-contained prompt. |
| `-WorkingDirectory` | path | Current directory | Directory the job runs in. |
| `-Account` | string | `main` | Claude account, for `-Agent claude`. |
| `-AllowEdits` | switch | off | Permits the target to change files. |
| `-OwnSetup` | switch | off | Runs the target with its own shell, MCP servers, connectors, plugins and hooks. |
| `-Show` | switch | off | Opens a terminal that follows the job. |
| `-Model` | string | target default | Model name. `agy models` lists Antigravity's. |
| `-ResumeSessionId` | string | none | Continues the session with this id. |

The output ends with `[agent=<name> session=<id> model=<model>]`; Codex reports no model, so its line has none. For Claude the session value also carries `account=<Name>`.

## Get-AgentSession.ps1

`~/.agents/skills/delegate/Get-AgentSession.ps1` lists, searches and reads saved sessions.

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `-Agent` | `claude`, `codex`, `antigravity` | all | Restricts the agents searched. |
| `-Search` | string | none | Words from the title, first request or path. |
| `-Id` | string | none | A session id, or the start of one. Prints the session. |
| `-Limit` | int | 15 | Number of sessions listed. |

```powershell
pwsh -NoProfile -File "$HOME\.agents\skills\delegate\Get-AgentSession.ps1" -Search "<words>"
```

## Get-Reactions.ps1

`~/.agents/skills/memory-sweep/Get-Reactions.ps1` prints the user's past messages that read like a reaction, from the saved sessions of all three agents.

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `-Since` | date | required | Reads messages written on or after this date. |
| `-Context` | int | 120 | Characters shown before the first match. Up to twice as many follow it. |

```powershell
pwsh -NoProfile -File "$HOME\.agents\skills\memory-sweep\Get-Reactions.ps1" -Since 2026-01-05
```

Each result is two lines: the date, agent, folder and session id, then the words around the match.

## Backup-Content.ps1

`~/.agents/skills/backup/Backup-Content.ps1` saves, lists and restores folder backups.

| Parameter | Type | Description |
| :--- | :--- | :--- |
| `-Action` | `Save`, `List`, `Restore` | Required. |
| `-Path` | path | Folder to save. Used by `Save`. |
| `-Name` | string | Backup name. Optional for `Save`, which otherwise derives it from the folder. Optional for `Restore`, which otherwise restores every backup. |

| Command | Description |
| :--- | :--- |
| `& "$HOME\.agents\skills\backup\Backup-Content.ps1" -Action Save -Path "<folder>"` | Zips the folder and uploads it. |
| `& "$HOME\.agents\skills\backup\Backup-Content.ps1" -Action List` | Prints `Name`, `Source`, `MB` and `Saved` for each backup. |
| `& "$HOME\.agents\skills\backup\Backup-Content.ps1" -Action Restore -Name <name>` | Restores one backup to the folder it came from. |
| `& "$HOME\.agents\skills\backup\Backup-Content.ps1" -Action Restore` | Restores every backup. |
| `gh release delete-asset backups <name>.zip -R <owner>/<repo>` | Deletes a backup. |
