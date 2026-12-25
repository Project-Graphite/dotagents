<p align="center"><img src=".images/banner.png" width="900" alt="dotagents: one set of rules and skills for every coding agent. A central ~/.agents hub joined to Claude Code, Codex and Antigravity."></p>

<h1 align="center">dotagents</h1>

<p align="center">Write a rule once, and Claude Code, Codex and Antigravity all follow it.<br>For Windows, backed up to a private GitHub repository of your own.</p>

Every new session started from zero, and everything I had taught the last one was gone. I kept typing the same
corrections, to more than one agent, and one reinstall would have wiped out weeks of them.

So I wrote it all down, once. Now every agent reads the same rules before my first message. They may look at production,
but they need my permission to change anything in it. Every reply has to start with my name, which looks odd until you
know why: when my name disappears, the conversation has grown so long that the agent is losing track of the rules.

This is a copy of that setup for you to start from. It has the same scripts, with starter rules where mine would be. How
I got here is in [Making my stuff mine](https://project-graphite.com/amr/blog/making-my-stuff-mine), and there's more on
[project-graphite.com/dotagents](https://project-graphite.com/dotagents).

## What it does

- Keeps **one hub** of rules (`AGENTS.md`) and skills (one folder each) that every agent reads
  through pointers: an import, hard links or junctions.
- Keeps a hub per **workspace**, a folder that holds several repositories, so plans and task records
  that span them have one home.
- Keeps a **memory** of what you liked, disliked and turned down, so the next agent does not offer you
  the thing you already rejected.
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

4. **Keep what you have.** The next step overwrites `~/.agents/AGENTS.md`, `~/.claude/CLAUDE.md`,
   skills of the same name and each workspace's `AGENTS.md`. Move your existing rules into
   `agents\AGENTS.md` and your skills into `agents\skills` in the repo first, then delete the old
   `~/.claude/skills` and `~/.gemini/config/skills` folders so they can become junctions.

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

Rules are for what must always hold. Taste is softer: you hated that sidebar, you liked that tone, you
said no to that library. The memory in `~/.agents/memory` keeps those, one line each, in your own words
and with the date.

Say what you think of a result and the agent saves it. Before the next design, text or plan it reads a
short index and opens only the files that match the task, so the memory can grow without filling the
conversation. Your current request and your rules always win over it.

Each session start pushes the memory to your repository and nothing else. Ask for a "memory sweep" and
the agent looks through your past sessions for reactions nobody saved, then shows you the list before
it keeps any. More in [Memory](docs/features/memory.md).

## Agents working with agents

<p align="center"><img src=".images/delegate.png" width="900" alt="Any agent session writes a prompt file and runs Invoke-Agent.ps1, which starts Codex, Antigravity or Claude Code headless, read-only unless -AllowEdits, and returns the answer with a session id. Get-AgentSession.ps1 lists and reads every agent's transcripts."></p>

The `delegate` skill lets any agent hand a job to another one as a headless session: a second
opinion from Codex, a design pass from Antigravity, or a long job on a second Claude account. Jobs
are read-only unless the user asks for edits, cannot delegate again, and come back with a session id
for follow-ups. The same skill reads every agent's transcripts, so "continue what Codex was doing"
works from any agent.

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
- **The memory pushes itself.** Every other change waits for `-Publish`, but the session-start hooks
  commit and push `agents/memory`. Keep the repository private.
- **Credentials stay on the machine.** Logins, `config.toml`, MCP tokens, transcripts, caches and
  `settings.local.json` are never mirrored. `~/.claude/settings.json` is, so keep keys out of its
  `env` block.
- **Backups go to a private repository only.** The `backup` script refuses a public one, whose
  release files anyone can download.
- **Transcript formats change.** `Get-AgentSession.ps1` reads each agent's own undocumented format
  and may need an update after an agent update. A headless Antigravity session cannot run shell
  commands or ask for permission.

## Licence

[MIT](LICENSE). Part of [Project Graphite](https://project-graphite.com).
