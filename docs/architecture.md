# Architecture

This page describes the components of dotagents, how an agent reaches a hub, how data moves between the machine and GitHub, and where each piece is stored.

## Components

| Component | Technology | Responsibility |
| :--- | :--- | :--- |
| Global hub | `~/.agents`: `AGENTS.md`, `skills/` and `memory/` | Holds the rules, skills and user preferences shared by every project. |
| Workspace hub | `<workspace>\AGENTS.md` and `<workspace>\.agents` | Holds the rules, skills, plans, task records and reports for one folder of repositories. |
| Pointers | Import, hard links, junctions | Let each agent read a hub without copying it. |
| `sync.ps1` | PowerShell, `robocopy`, `fsutil`, Git | Repairs pointers, mirrors paths into the repository, receives remote changes, publishes, restores. |
| Repository | Private GitHub repository cloned to `~/dotagents` | Stores the mirror and its history. |
| Session-start hooks | Agent hook files | Repair the pointers and push the memory at the start of each agent session. |
| Skill scripts | PowerShell 7 | Delegation, session reading, memory sweep and backup. |
| Claude account scripts | PowerShell 7 | Share one Claude Code configuration across logins. |

![Claude Code, Codex and Antigravity each point into ~/.agents through an import, hard links or junctions. sync.ps1 mirrors ~/.agents to ~/dotagents, a private GitHub repository. Each workspace has its own hub: AGENTS.md and a .agents folder above its repositories.](images/architecture.png)

## Hubs

Each scope has one hub. Every agent reads the hub, an agent's own folder holds only pointers into it, and the repository mirrors the hubs to GitHub.

| Scope | Rules | Skills and records |
| :--- | :--- | :--- |
| Global | `~/.agents/AGENTS.md` | `~/.agents/skills` |
| Each workspace | `<workspace>\AGENTS.md` | `<workspace>\.agents` |

The global hub also holds the user's memory, `~/.agents/memory`. The global rules give agents its path, so it needs no pointer.

A workspace's `.agents` folder holds `skills`, `.Plans`, `.Tasks` and `.Reports`. Its `CLAUDE.md` holds `@AGENTS.md`, and `.claude\skills` is a junction to `.agents\skills`.

## Pointers

| Agent | Global rules | Global skills | Workspace rules and skills |
| :--- | :--- | :--- | :--- |
| Claude Code | `~/.claude/CLAUDE.md` holds `@~/.agents/AGENTS.md` | `~/.claude/skills` is a junction | `CLAUDE.md` holds `@AGENTS.md`; `.claude/skills` is a junction |
| Codex | `~/.codex/AGENTS.md` is a hard link | Reads `~/.agents/skills` | Reads up to the repository root; the global rules direct it to the workspace root |
| Antigravity | `~/.gemini/AGENTS.md` is a hard link | `~/.gemini/config/skills` is a junction | Reads up to the repository root; the global rules direct it to the workspace root |

A hard link breaks when a tool replaces a file instead of writing into it, as Claude Code's edit tools do. `sync.ps1 -LinkOnly` repairs it: the newer copy is written into the hub and the link is made again.

## Data flow

![One run of sync.ps1: repair the pointers, mirror each real path into the repository, receive changes from GitHub and write them back, then with -Publish commit and push. -LinkOnly repairs pointers only; -BackUpMemory pushes only the memory; -Restore rebuilds a new machine.](images/sync.png)

| Direction | Paths | Mechanism |
| :--- | :--- | :--- |
| Machine to repository | Every tracked path | `robocopy /MIR` for folders, `Copy-Item` for files. |
| Repository to machine, on a normal run | Files under `agents\` and `workspaces\` that new remote commits add, change or delete | `git fetch`, `git merge --ff-only`, then a copy back to the real location. |
| Repository to machine, on restore | Every tracked path | `robocopy /E` for folders, `Copy-Item` for files. |
| Repository to GitHub | The whole repository | `git add -A`, `git commit`, `git push` with `-Publish`. |
| Repository to GitHub, at session start | `agents\memory` | `git commit` of that folder and `git push`, with `-BackUpMemory`. |

`agents\` and `workspaces\` sync both ways. The agent folders (`claude\`, `codex\`, `antigravity\`) go one way, from the machine to the repository.

## Storage

| Data | Location |
| :--- | :--- |
| Hubs | `~/.agents` and each workspace root |
| Mirror and history | `~/dotagents` and its private GitHub repository |
| Claude Code accounts | `~/.claude` (main) and `~/.claude-profiles\<Name>` |
| Backups | Assets of the `backups` release of the same GitHub repository |
| Configuration | `~/dotagents/dotagents.config.psd1` |
