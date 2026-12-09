# Rules and skills

## A new rule

Add it to `~/.agents/AGENTS.md` for every project, or to a workspace's `AGENTS.md` when it only holds there. Then run `& "$HOME\dotagents\sync.ps1" -LinkOnly` so every pointer is current.

## A new skill

A skill is a folder with a `SKILL.md` that has `name` and `description` frontmatter. Put it in `~/.agents/skills` for every project, or `<workspace>\.agents\skills` for one workspace. Both sync without further setup.

## A third-party skill

Add the installed skill's folder name to `InstalledSkills` in `dotagents.config.psd1`, so the repo does not carry it.

## A new workspace

Add a `Name` and `Root` entry to `Workspaces` in `dotagents.config.psd1`. Give the workspace an `AGENTS.md`, a `CLAUDE.md` holding `@AGENTS.md` and a `.agents` folder, then sync. The `.claude\skills` junction is created for it. `workspaces/example/` shows the shape.

## Pointing another agent at a hub

Add an `AgentHome`, `Link` and `Target` entry to `$sharedLinks` in `sync.ps1`. A folder target makes a junction and a file target a hard link.

## Tracking another path

Add a `Source` and `Destination` pair to `$trackedPaths`, with `ExcludedDirectories` to skip subfolders. A destination under `agents\` or `workspaces\` syncs both ways.

## Agents working with agents

The `delegate` skill hands a job to Codex, Antigravity or another Claude account as a headless session, read-only unless edits are requested, and returns the answer with a session id. `Get-AgentSession.ps1` reads each agent's transcripts. Their formats are undocumented and may need an update after an agent update.
