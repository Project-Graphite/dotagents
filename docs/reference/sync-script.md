# sync.ps1

`sync.ps1` is the script in the repository root that repairs pointers, mirrors tracked paths, exchanges changes with GitHub and restores a machine.

## Parameters

| Parameter | Type | Description |
| :--- | :--- | :--- |
| `-Publish` | string | Commit message. After the sync, runs `git add -A`, `git commit -m <message>` and `git push`. |
| `-LinkOnly` | switch | Repairs the pointers and returns. |
| `-BackUpMemory` | switch | Repairs the pointers, commits and pushes `agents\memory`, and returns. |
| `-Restore` | switch | Writes tracked files from the repository to their real locations, connects the pointers and returns. |

With no parameters the script repairs the pointers, mirrors, receives remote changes and prints `Synced <n> tracked paths into <repository>` followed by `git status --short`. See [Sync](../features/sync.md).

## Output

| Line | Meaning |
| :--- | :--- |
| `Linked <path>` | A pointer was created. |
| `Received <path>` | A file changed on the remote was written to its real location. |
| `Synced <n> tracked paths into <path>` | The mirror step finished. |
| `Pushed the memory to GitHub` | `-BackUpMemory` pushed a change. It prints nothing when the memory has not changed. |

## Pointers

| Agent home | Link | Target | Kind |
| :--- | :--- | :--- | :--- |
| `~/.claude` | `~/.claude/skills` | `~/.agents/skills` | Junction |
| `~/.codex` | `~/.codex/AGENTS.md` | `~/.agents/AGENTS.md` | Hard link |
| `~/.gemini` | `~/.gemini/AGENTS.md` | `~/.agents/AGENTS.md` | Hard link |
| `~/.gemini` | `~/.gemini/config/skills` | `~/.agents/skills` | Junction |
| Workspace `Root` | `<Root>\.claude\skills` | `<Root>\.agents\skills` | Junction |

A pointer is skipped when its agent home or target does not exist.

## Tracked paths

Destinations are relative to the repository. Destinations under `agents\` and `workspaces\` sync both ways. The rest sync from the machine to the repository only.

| Source | Destination | Condition |
| :--- | :--- | :--- |
| `~/.agents/AGENTS.md` | `agents\AGENTS.md` | Always |
| `~/.agents/skills` | `agents\skills` | Always. `InstalledSkills` folders are excluded. |
| `~/.agents/memory` | `agents\memory` | Always |
| `~/.claude/CLAUDE.md` | `claude\CLAUDE.md` | `~/.claude` exists |
| `~/.claude/settings.json` | `claude\settings.json` | `~/.claude` exists |
| `~/.claude/scripts` | `claude\scripts` | `~/.claude` exists |
| `~/.claude/plugins/installed_plugins.json` | `claude\plugins\installed_plugins.json` | `~/.claude` exists |
| `~/.claude/plugins/known_marketplaces.json` | `claude\plugins\known_marketplaces.json` | `~/.claude` exists |
| `~/.claude/plugins/blocklist.json` | `claude\plugins\blocklist.json` | `~/.claude` exists |
| `~/.codex/scripts` | `codex\scripts` | `~/.codex` exists |
| `~/.gemini/config/hooks.json` | `antigravity\hooks.json` | `~/.gemini` exists |
| `<Root>\AGENTS.md` | `workspaces\<Name>\AGENTS.md` | Per workspace |
| `<Root>\CLAUDE.md` | `workspaces\<Name>\CLAUDE.md` | Per workspace |
| `<Root>\.claude\settings.json` | `workspaces\<Name>\.claude\settings.json` | Per workspace |
| `<Root>\.agents\skills` | `workspaces\<Name>\.agents\skills` | Per workspace |
| `<Root>\.agents\.Plans` | `workspaces\<Name>\.agents\.Plans` | Per workspace |
| `<Root>\.agents\.Tasks` | `workspaces\<Name>\.agents\.Tasks` | Per workspace |
| `<Root>\.agents\.Reports` | `workspaces\<Name>\.agents\.Reports` | Per workspace. `raw` and `__pycache__` are excluded. |
| `<Root>\.agents\.R&D` | `workspaces\<Name>\.agents\.R&D` | Per workspace |
| `<Root>\.Archive\.agents\.Plans` | `workspaces\<Name>\.Archive\.agents\.Plans` | Per workspace |
| `<Root>\.Archive\.agents\.Tasks` | `workspaces\<Name>\.Archive\.agents\.Tasks` | Per workspace |
| `<Root>\.Archive\.agents\.Reports` | `workspaces\<Name>\.Archive\.agents\.Reports` | Per workspace |

## Errors

| Message | Condition |
| :--- | :--- |
| `<link> is not a junction to <target>; move what it holds into <target>, remove it and sync again` | A folder pointer path holds a real folder or another junction. |
| `Source root <path> does not exist; syncing would delete its mirror` | `~/.agents` or a workspace `Root` is missing. |
| `Local and remote changes conflict in the repo; ...` | Stash pop failed after the fast-forward. |
| `The repo has commits that origin does not; nothing was written back` | The fast-forward merge failed. |
| `git commit failed; nothing was pushed` | `-Publish` and the commit exited non-zero. |
| `GitHub could not be reached; the memory was not pushed` | `-BackUpMemory` and `git fetch` failed. |
| `Origin has newer commits; run sync.ps1 to receive them. The memory was not pushed` | `-BackUpMemory` and the repository is behind origin. |
| `The repo has unpushed commits outside the memory; push them first. The memory was not pushed` | `-BackUpMemory` would have pushed other commits too. |
| `git commit failed; the memory was not pushed` | `-BackUpMemory` and the commit exited non-zero. |
| `git push failed; the next session start tries again` | `-BackUpMemory` committed the memory and the push exited non-zero. |
| `robocopy failed with status <n> for <path>` | `robocopy` returned 8 or higher. |
