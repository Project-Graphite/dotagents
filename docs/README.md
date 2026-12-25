# dotagents

dotagents is a template that keeps one set of rules and skills for Claude Code, Codex and Antigravity on Windows, mirrors it to a private GitHub repository with a PowerShell script, and rebuilds it on a new machine.

## Capabilities

- One global hub of rules (`~/.agents/AGENTS.md`) and skills (`~/.agents/skills`) that every agent reads through pointers: an import, hard links or junctions.
- One memory of the user's preferences (`~/.agents/memory`) that every agent reads by task, pushed to GitHub at each session start.
- One hub per workspace, a folder that holds several repositories, for rules, skills, plans, task records and reports.
- Two-way sync of the hubs with a private GitHub repository, and one-way mirroring of agent settings and scripts.
- Restore of every tracked file and pointer on a new machine with `sync.ps1 -Restore`.
- Hand-off of jobs between agents, and reading of each agent's past sessions, through the `delegate` skill.
- Several Claude Code logins that share one configuration.
- Backup of folders the repository does not mirror, as zip files on a GitHub release.

## At a glance

| | |
| :--- | :--- |
| Platform | Windows 11 |
| Stack | PowerShell 7, Git, GitHub CLI (`gh`) |
| Agents | Claude Code, Codex, Antigravity |
| Licence | MIT |
| Distribution | GitHub template repository |
| Source | [Project-Graphite/dotagents](https://github.com/Project-Graphite/dotagents) |

## Documentation

- [Installation](installation.md): requirements, setup from the template, verification and updates.
- [Configuration](configuration.md): `dotagents.config.psd1`, the files each agent reads, hook templates and what is never mirrored.
- [Architecture](architecture.md): hubs, pointers, components, data flow and storage.
- [Features](features/README.md): behaviour and limits of each capability.
  - [Sync](features/sync.md): the five modes of `sync.ps1` and its safety checks.
  - [Memory](features/memory.md): what the user liked, disliked and turned down.
  - [Rules and skills](features/rules-and-skills.md): adding rules, skills, workspaces, pointers and tracked paths.
  - [Delegation](features/delegate.md): headless jobs on another agent and session reading.
  - [Claude accounts](features/claude-accounts.md): several Claude Code logins on one configuration.
  - [Backup](features/backup.md): zip backups on a GitHub release.
- [Reference](reference/README.md): commands, parameters and tables.
  - [sync.ps1](reference/sync-script.md): parameters, pointers and tracked paths.
  - [Skill scripts](reference/skill-scripts.md): `Invoke-Agent.ps1`, `Get-AgentSession.ps1` and `Backup-Content.ps1`.
  - [Claude account commands](reference/claude-commands.md): `claude-as`, `cc-switch` and `Sync-ClaudeAccounts.ps1`.
  - [Bundled skills](reference/skills.md): the skills the template ships.
- [Development](development.md): repository layout and CI checks.
- [Troubleshooting](troubleshooting.md): symptoms, causes and resolutions.
