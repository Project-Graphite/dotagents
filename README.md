<p align="center"><img src=".images/banner.png" width="900" alt="dotagents: one set of rules and skills for every coding agent. A central ~/.agents hub joined to Claude Code, Codex and Antigravity."></p>

<h1 align="center">dotagents</h1>

<p align="center">Write a rule once, and Claude Code, Codex and Antigravity all follow it.<br>For Windows, backed up to a private GitHub repository of your own.</p>

I kept repeating the same instructions across coding agents. Now they all read one set of rules before my first message. For example, they can inspect production but need my permission to change it.

This is a copy of that setup for you to start from. It has the same scripts, with starter rules where mine would be. How
I got here is in [Making my stuff mine](https://project-graphite.com/amr/blog/making-my-stuff-mine), and there's more on
[project-graphite.com/dotagents](https://project-graphite.com/dotagents).

## What it does

- Keeps **one hub** of rules (`AGENTS.md`) and skills (one folder each) that every agent reads
  through pointers: an import, hard links or junctions.
- Keeps a hub per **workspace**, a folder that holds several repositories, so plans and task records
  that span them have one home.
- Shares a **memory** of your preferences and rejected ideas across agents.
- Mirrors the hubs to a private GitHub repository, pulls changes from your other machines and
  rebuilds everything after a reinstall.
- Lets agents hand work to each other and read each other's past sessions.
- Ships starter rules, saved-command skills and an example workspace.

## How it works

<p align="center"><img src=".images/architecture.png" width="900" alt="Claude Code, Codex and Antigravity each point into ~/.agents through an import, hard links or junctions. sync.ps1 mirrors ~/.agents to ~/dotagents, a private GitHub repo. Each workspace has its own hub: AGENTS.md and a .agents folder above its repositories."></p>

| Agent | Global rules | Global skills |
| --- | --- | --- |
| Claude Code | `~/.claude/CLAUDE.md` holds `@~/.agents/AGENTS.md` | `~/.claude/skills` is a junction |
| Codex | `~/.codex/AGENTS.md` is a hard link | reads `~/.agents/skills` |
| Antigravity | `~/.gemini/AGENTS.md` is a hard link | `~/.gemini/config/skills` is a junction |

Codex and Antigravity search upwards only as far as a repository's root, so the global rules also
tell them to read the workspace's `AGENTS.md` and `.agents/skills` above it.

## Set it up

Needs Windows 11, Git, the GitHub CLI (`gh`), PowerShell 7 and at least one of the agents.

1. **Make your own private copy.** Select **Use this template** on GitHub and create a **private**
   repository, since it will hold your rules, plans and task records. Clone it to `~/dotagents`;
   the hooks expect it there.

   ```powershell
   git clone https://github.com/<you>/dotagents "$HOME\dotagents"
   ```

   Delete the `.github` folder from your copy; it belongs to this repository. Run every command
   below in PowerShell 7 (`pwsh`).

2. **Start each agent once, then close it.** This creates `~/.claude`, `~/.codex` and `~/.gemini`.
   An agent that is not installed is skipped.

3. **List your workspaces** in `dotagents.config.psd1`, and rename `workspaces\example` to match
   the first one. A workspace that does not exist yet is created from that folder in the next step.

   ```powershell
   Workspaces = @(
       @{ Name = 'work'; Root = 'C:\Code\work' }
   )
   ```

4. **Protect your existing files.** The next step overwrites `~/.agents/AGENTS.md`, `~/.claude/CLAUDE.md`, skills with matching names and each workspace's `AGENTS.md`.
   - First, move your rules into `agents\AGENTS.md` and your skills into `agents\skills` in the repository.
   - Then delete the old `~/.claude/skills` and `~/.gemini/config/skills` folders so the script can replace them with junctions.

5. **Restore and link.** This writes every file from the repo to its real location and prints a
   `Linked` line per pointer.

   ```powershell
   & "$HOME\dotagents\sync.ps1" -Restore
   ```

6. **Add the session-start hooks** that repair the pointers and push the memory to your repository:
   merge
   [`claude/settings.example.json`](claude/settings.example.json),
   [`codex/hooks.example.json`](codex/hooks.example.json) and
   [`antigravity/hooks.example.json`](antigravity/hooks.example.json) into each agent's own file.
   [`claude/README.md`](claude/README.md), [`codex/setup.md`](codex/setup.md) and
   [`antigravity/setup.md`](antigravity/setup.md) have the details.

7. **Fill in "About the user"** at the top of `~/.agents/AGENTS.md`, then sync and publish:

   ```powershell
   & "$HOME\dotagents\sync.ps1" -Publish "Set up dotagents"
   ```

On a second machine, or after a reinstall, run steps 1, 2, 5 and 6 only.

## Day to day

<p align="center"><img src=".images/sync.png" width="900" alt="One run of sync.ps1: repair the pointers, mirror each real path into the repo, receive changes from GitHub and write them back, then with -Publish commit and push. -LinkOnly repairs pointers only; -BackUpMemory pushes only the memory; -Restore rebuilds a new machine."></p>

| To do this | Run |
| --- | --- |
| Sync with GitHub both ways and see what changed | `& "$HOME\dotagents\sync.ps1"` |
| The same, then commit and push | `& "$HOME\dotagents\sync.ps1" -Publish "message"` |
| Repair the pointers after editing the rules | `& "$HOME\dotagents\sync.ps1" -LinkOnly` |
| Push only the memory, without waiting for a session to start | `& "$HOME\dotagents\sync.ps1" -BackUpMemory` |

You can also ask any agent to "sync dotagents": the `dotagents` skill runs the sync, reads the
status, scans the changes for secrets and publishes.

- **A new rule** goes in `~/.agents/AGENTS.md`, or in a workspace's `AGENTS.md` when it only holds
  there.
- **A new skill** is a folder with a `SKILL.md` in `~/.agents/skills` or `<workspace>\.agents\skills`.
- **A third-party skill** you install goes in `InstalledSkills`, so the repo does not carry it.
- **A new workspace** is one more entry in `Workspaces`.

## It remembers what you liked

Rules set requirements. Memory records preferences, such as a design you liked or a library you rejected. Each entry in `~/.agents/memory` uses your own words and includes the date.

When you give feedback, the agent saves it. Before starting a design, text or plan, it checks the index and reads only relevant notes. Your current request and rules take priority.

Session-start hooks automatically push only your memory to the repository. Ask for a "memory sweep" to review feedback from past sessions before saving any missed preferences. See [Memory](docs/features/memory.md).

## Agents working with agents

<p align="center"><img src=".images/delegate.png" width="900" alt="Any agent session writes a prompt file and runs Invoke-Agent.ps1, which starts Codex, Antigravity or Claude Code headless, read-only unless -AllowEdits, and returns the answer with a session id. Get-AgentSession.ps1 lists and reads every agent's transcripts."></p>

Use `delegate` to ask another agent for a second opinion, a design review or a longer task. Jobs run without a window, default to read-only access and cannot delegate again.

Use the returned session id for follow-ups. The skill can also read transcripts so another agent can continue the work.

## What is in the repo

| Path | What it is |
| --- | --- |
| [`sync.ps1`](sync.ps1) | The whole mechanism: pointers, mirror, two-way sync, restore |
| [`dotagents.config.psd1`](dotagents.config.psd1) | Your workspaces and the third-party skills to keep out of the repo |
| [`agents/`](agents) | Starter rules (`AGENTS.md`), an empty memory and [twelve skills](docs/reference/skills.md), from handing off jobs to building a slide deck |
| [`workspaces/example/`](workspaces/example) | A workspace hub: rules, a saved-commands skill, a plan and a task record |
| [`claude/`](claude) | `CLAUDE.md`, the session-start hook and the scripts for several Claude Code accounts |
| [`codex/`](codex), [`antigravity/`](antigravity) | Config and hook templates, and setup notes |
| [`docs/`](docs/README.md) | Everything in detail, also on [project-graphite.com](https://project-graphite.com/projects/dotagents/docs) |

## Good to know

- **Windows only.** Junctions, hard links, `robocopy` and `fsutil` do the work. Hard links are used
  because symbolic links need administrator rights.
- **Hard links can break.** Some tools save a file by replacing it. `-LinkOnly` writes the newest
  copy into the hub and links again, and each agent does the same from a session-start hook.
- **Nothing is deleted by mistake.** The sync refuses to run when a source folder is missing,
  because the mirror of a missing folder would be deleted and pushed.
- **Memory backs up automatically.** Every other change waits for `-Publish`, while the session-start
  hooks commit and push `agents/memory` automatically. Keep the repository private.
- **Credentials stay on the machine.** Logins, `config.toml`, MCP tokens, transcripts, caches and
  `settings.local.json` are never mirrored. `~/.claude/settings.json` is, so keep keys out of its
  `env` block.
- **Backups go to a private repository only.** The `backup` script refuses a public one, whose
  release files anyone can download.
- **Transcript formats change.** `Get-AgentSession.ps1` reads each agent's own undocumented format
  and may need an update after an agent update. A headless Antigravity session cannot prompt for
  permission and only runs shell commands with `-OwnSetup`.

## Licence

[MIT](LICENSE). Part of [Project Graphite](https://project-graphite.com).
