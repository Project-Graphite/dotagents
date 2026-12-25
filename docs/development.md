# Development

This page describes the layout of the dotagents repository and the checks that run on a pull request.

## Repository layout

| Path | Purpose |
| :--- | :--- |
| `sync.ps1` | Pointers, mirror, two-way sync and restore. |
| `dotagents.config.psd1` | `Workspaces` and `InstalledSkills`. |
| `agents/AGENTS.md` | Global rules template. |
| `agents/memory/` | `INDEX.md` of an empty memory. |
| `agents/skills/` | Bundled skills. Each folder holds a `SKILL.md` and its scripts. |
| `workspaces/example/` | Example workspace hub: `AGENTS.md`, `CLAUDE.md`, a skill, a plan and a task record. |
| `claude/` | `CLAUDE.md`, `settings.example.json`, `README.md` and the scripts for several accounts. |
| `codex/` | `config.example.toml`, `hooks.example.json` and `setup.md`. |
| `antigravity/` | `hooks.example.json` and `setup.md`. |
| `docs/` | This documentation. |
| `.images/` | Images used by the root `README.md`. |
| `.github/` | CI workflow and `CODEOWNERS`. |

## Commands

| Command | Description |
| :--- | :--- |
| `& "$HOME\dotagents\sync.ps1"` | Sync with the real locations and GitHub. |
| `& "$HOME\dotagents\sync.ps1" -Publish "<message>"` | Sync, commit and push. |
| `& "$HOME\dotagents\sync.ps1" -LinkOnly` | Repair the pointers. |
| `& "$HOME\dotagents\sync.ps1" -BackUpMemory` | Repair the pointers, then commit and push the memory. |
| `& "$HOME\dotagents\sync.ps1" -Restore` | Write the repository to the real locations. |
| `git -C "$HOME\dotagents" status --short` | Show what changed since the last sync. |

## Checks

The `Quality` workflow runs on pull requests and on pushes to `main`, on `windows-2025`.

| Job | Check |
| :--- | :--- |
| `quality` | Parses every `*.ps1` with the PowerShell parser and fails on a syntax error. Imports `dotagents.config.psd1`. |
| `quality` | For each folder in `agents/skills` and `workspaces/*/.agents/skills`, requires a `SKILL.md` with frontmatter whose `name` equals the folder name and whose `description` is not empty. |
| `secrets` | Runs the reusable Gitleaks workflow of the organisation. |

The repository has no test suite. `.gitattributes` sets `text=auto eol=lf` and marks `*.png`, `*.jpg` and `*.ico` as binary. `.github/` is owned by `@project-graphite/maintainers`.
