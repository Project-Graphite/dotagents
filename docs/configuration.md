# Configuration

This page lists every setting and file that controls dotagents: the configuration file read by `sync.ps1`, the files each agent reads, and the hook templates.

## dotagents.config.psd1

`dotagents.config.psd1` is a PowerShell data file in the repository root. `sync.ps1` reads it with `Import-PowerShellDataFile`.

| Key | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Workspaces` | array of hashtables | One entry, `Name = 'example'`, `Root = 'C:\Code\example'` | The workspaces to link and mirror. |
| `Workspaces[].Name` | string | none | Folder name of the mirror under `workspaces\` in the repository. |
| `Workspaces[].Root` | string | none | Absolute path of the workspace folder on the machine. |
| `InstalledSkills` | array of strings | `@('.trash')` | Folder names under `~/.agents/skills` that are excluded from the mirror, for skills installed from elsewhere. |

```powershell
@{
    Workspaces = @(
        @{ Name = 'example'; Root = 'C:\Code\example' }
    )

    InstalledSkills = @('.trash')
}
```

Each workspace expects an `AGENTS.md`, a `CLAUDE.md` that contains `@AGENTS.md`, and a `.agents` folder at its root. `workspaces/example/` shows the shape.

## Parameters of sync.ps1

`sync.ps1` takes parameters instead of environment variables. See [sync.ps1](reference/sync-script.md).

## Files each agent reads

| Agent | File or folder | Kind | Points to |
| :--- | :--- | :--- | :--- |
| Claude Code | `~/.claude/CLAUDE.md` | File with `@~/.agents/AGENTS.md` | `~/.agents/AGENTS.md` |
| Claude Code | `~/.claude/skills` | Junction | `~/.agents/skills` |
| Codex | `~/.codex/AGENTS.md` | Hard link | `~/.agents/AGENTS.md` |
| Codex | `~/.agents/skills` | Read directly | none |
| Antigravity | `~/.gemini/AGENTS.md` | Hard link | `~/.agents/AGENTS.md` |
| Antigravity | `~/.gemini/config/skills` | Junction | `~/.agents/skills` |
| Workspace | `<root>\.claude\skills` | Junction | `<root>\.agents\skills` |

## Agent settings in the repository

| Template | Real location | Purpose |
| :--- | :--- | :--- |
| `claude/settings.example.json` | `~/.claude/settings.json` | Adds a `SessionStart` hook that runs `Sync-ClaudeAccounts.ps1`, sets `attribution.commit` and `attribution.pr` to empty strings, `attribution.sessionUrl` to `false` and `autoMemoryEnabled` to `false`. Replace `<you>` with the Windows user folder name. |
| `codex/hooks.example.json` | `~/.codex/hooks.json` | Adds a `SessionStart` hook for the matcher `^(startup\|resume\|clear\|fork)$` that runs `sync.ps1 -BackUpMemory` with a 30 second timeout. Review and trust the hook in Codex with `/hooks`. |
| `codex/config.example.toml` | `~/.codex/config.toml` | Sets `project_doc_fallback_filenames` to `["CLAUDE.md"]`, adds `developer_instructions` that point Codex at the workspace `AGENTS.md` and `.agents/skills`, adds `~/.agents/memory` to `sandbox_workspace_write.writable_roots` so Codex can save to the memory, and declares a `playwright` MCP server. Replace `<you>` with the Windows user folder name. |
| `antigravity/hooks.example.json` | `~/.gemini/config/hooks.json` | Adds a `SessionStart` hook under `dotagents-link-sync` that runs `sync.ps1 -BackUpMemory` and prints `{}`, the empty answer Antigravity expects. |

Codex and Antigravity read `AGENTS.md` and `.agents/skills` only up to a repository's root. The global rules and the Codex `developer_instructions` direct them to also read the workspace root.

If a synced skill shares a name with another installed Codex skill, disable the duplicate by its absolute `SKILL.md` path in a local `[[skills.config]]` entry.

## What is never mirrored

| Item | Reason |
| :--- | :--- |
| Logins and credentials | Per account, kept on the machine. |
| `~/.codex/config.toml` | Holds MCP credentials. |
| MCP tokens | Credentials. |
| Transcripts and caches | Large and machine specific. |
| `settings.local.json` | Excluded from every directory copy by `robocopy /XF`. |

`~/.claude/settings.json` is mirrored. Keep keys out of its `env` block.

## Environment variables

| Name | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `CLAUDE_CONFIG_DIR` | path | unset | Set by `claude-as` for the duration of one command so Claude Code uses a profile under `~/.claude-profiles`. |
| `AGENT_DELEGATED_JOB` | string | unset | Set to `1` by `Invoke-Agent.ps1` while a delegated job runs. A job that finds it set refuses to delegate again. |
