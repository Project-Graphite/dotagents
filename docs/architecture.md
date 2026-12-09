# Architecture

Each scope has one hub. Every agent reads the hub, an agent's own folder holds only pointers into it, and the repository mirrors the hubs to GitHub.

| Scope | Rules | Skills and records |
| --- | --- | --- |
| Global | `~/.agents/AGENTS.md` | `~/.agents/skills` |
| Each workspace | `<workspace>\AGENTS.md` | `<workspace>\.agents` |

## Pointers

| Agent | Global rules | Global skills |
| --- | --- | --- |
| Claude Code | `~/.claude/CLAUDE.md` holds `@~/.agents/AGENTS.md` | `~/.claude/skills` is a junction |
| Codex | `~/.codex/AGENTS.md` is a hard link | reads `~/.agents/skills` |
| Antigravity | `~/.gemini/AGENTS.md` is a hard link | `~/.gemini/config/skills` is a junction |

For each workspace, `<root>\.claude\skills` is a junction to `<root>\.agents\skills`, and its `CLAUDE.md` holds `@AGENTS.md`. Codex and Antigravity stop looking at a repository's root, so the global rules tell them to read the workspace's `AGENTS.md` and `.agents/skills` above it.

Hard links are used because symbolic links need administrator rights. A hard link breaks when a tool replaces a file instead of writing into it; [Sync](sync.md) explains the repair.

## The repository

| Path | What it is |
| --- | --- |
| `sync.ps1` | The whole mechanism: pointers, mirror, two-way sync, restore |
| `dotagents.config.psd1` | Your workspaces (`Workspaces`) and third-party skills to keep out of the repo (`InstalledSkills`) |
| `agents/` | Global rules (`AGENTS.md`) and skills |
| `workspaces/example/` | A workspace hub: rules, a saved-commands skill, a plan and a task record |
| `claude/` | `CLAUDE.md`, the session-start hook and the scripts for several Claude Code accounts |
| `codex/`, `antigravity/` | Config and hook templates, and setup notes |

`agents/` and `workspaces/` sync both ways with GitHub. The agent folders go one way, from the machine to the repo.

## What is never mirrored

Logins, `config.toml`, MCP tokens, transcripts, caches and `settings.local.json`. `~/.claude/settings.json` is mirrored, so keep keys out of its `env` block.
