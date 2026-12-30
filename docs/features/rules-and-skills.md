# Rules and skills

The hub stores rules in `AGENTS.md` and reusable commands and procedures in skill folders.

## Rules

| Scope | File | Applies to |
| :--- | :--- | :--- |
| Global | `~/.agents/AGENTS.md` | Every project and every agent. |
| Workspace | `<workspace>\AGENTS.md` | Every repository in the workspace. |

A repository's own `AGENTS.md` adds to both. The closer file wins when guidance conflicts.

After editing `~/.agents/AGENTS.md`, run `& "$HOME\dotagents\sync.ps1" -LinkOnly` so every pointer is current. The template's `agents/AGENTS.md` opens with an "About the user" section to fill in.

Preferences that are not rules belong in the [memory](memory.md).

## Skills

A skill is a folder with a `SKILL.md` file whose frontmatter has `name` and `description`. The `name` equals the folder name. The CI check rejects a skill without both fields (see [Development](../development.md)).

| Scope | Location |
| :--- | :--- |
| Global | `~/.agents/skills/<name>` |
| Workspace | `<workspace>\.agents\skills\<name>` |

Both locations sync without further setup.

## Third-party skills

Add the installed skill's folder name to `InstalledSkills` in `dotagents.config.psd1` so the repository does not carry it.

## Workspaces

1. Add a `Name` and `Root` entry to `Workspaces` in `dotagents.config.psd1`.
2. Give the workspace an `AGENTS.md`, a `CLAUDE.md` that contains `@AGENTS.md`, and a `.agents` folder.
3. Run `sync.ps1`. The `.claude\skills` junction is created.

`workspaces/example/` shows the shape: rules, a saved-commands skill, a plan and a task record.

| Path under `.agents` | Purpose |
| :--- | :--- |
| `skills` | Saved commands for the workspace's projects. |
| `.Plans` | Plans, named `YYYY-MM-DD-topic`. |
| `.Tasks` | Task records, named `YYYY-MM-DD-topic.md`. |
| `.Reports` | Reports. Folders named `raw` and `__pycache__` are not mirrored. |
| `.R&D` | Research into whether and how something could be done, named `YYYY-MM-DD-topic`. |

The `.Archive\.agents` folders for plans, tasks and reports are mirrored as well.

## Pointing another agent at a hub

Add an `AgentHome`, `Link` and `Target` entry to `$sharedLinks` in `sync.ps1`. A folder target makes a junction and a file target makes a hard link.

## Tracking another path

Add a `Source` and `Destination` pair to `$trackedPaths` in `sync.ps1`, with `ExcludedDirectories` to skip subfolders. A destination under `agents\` or `workspaces\` syncs both ways. Any other destination syncs one way.
