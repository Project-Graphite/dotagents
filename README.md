<p align="center"><img src=".images/banner.png" width="900" alt="dotagents: one set of rules and skills for every coding agent. A central ~/.agents hub joined to Claude Code, Codex, Antigravity and Zed."></p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-MIT-blue" alt="MIT licence"></a>
  <img src="https://img.shields.io/badge/Windows-11-0078D4" alt="Windows 11">
  <img src="https://img.shields.io/badge/PowerShell-5.1%20%7C%207-5391FE" alt="PowerShell 5.1 and 7">
</p>

Every coding agent wants its own rules file and its own skills folder: `CLAUDE.md` and
`~/.claude/skills`, `~/.codex/AGENTS.md`, `~/.gemini/AGENTS.md`, Zed's `AGENTS.md`. Copies drift,
one agent quietly runs with no rules at all, and a new machine means rebuilding all of it by hand.

dotagents keeps **one hub** of rules and skills that every agent reads through pointers, and a
PowerShell script that mirrors the hub to a private GitHub repo, pulls changes from other machines
and rebuilds everything on a fresh install. It also gives agents a way to hand work to each other.

## How it works

<p align="center"><img src=".images/architecture.png" width="900" alt="Claude Code, Codex, Antigravity and Zed each point into ~/.agents through an import, hard links or junctions. sync.ps1 mirrors ~/.agents to ~/dotagents, a private GitHub repo. Each workspace has its own hub: AGENTS.md and a .agents folder above its repositories."></p>

Each scope has one hub. A rule or skill is written once and every agent has it at once; nothing is
copied between agents.

| Scope | Rules | Skills and records |
| --- | --- | --- |
| Global | `~/.agents/AGENTS.md` | `~/.agents/skills` |
| Each workspace | `<workspace>\AGENTS.md` | `<workspace>\.agents` |

| Agent | Global rules | Global skills | Workspace skills |
| --- | --- | --- | --- |
| Claude Code | `~/.claude/CLAUDE.md` holds `@~/.agents/AGENTS.md` | `~/.claude/skills` is a junction | `.claude/skills` is a junction to `.agents/skills` |
| Codex | `~/.codex/AGENTS.md` is a hard link | reads `~/.agents/skills` | reads `.agents/skills` |
| Antigravity | `~/.gemini/AGENTS.md` is a hard link | `~/.gemini/config/skills` is a junction | reads `.agents/skills` |
| Zed | `%APPDATA%\Zed\AGENTS.md` is a hard link | reads `~/.agents/skills` | |

A workspace is a folder that holds several repositories, such as everything for one employer or one
organisation. Its `AGENTS.md` and `.agents` sit above the repositories, so plans and task records
that span several repositories have one home and never get committed into one of them by accident.

## What is in the repo

| Path | What it is |
| --- | --- |
| [`sync.ps1`](sync.ps1) | The whole mechanism: pointers, mirror, two-way sync, restore |
| [`dotagents.config.psd1`](dotagents.config.psd1) | Your workspaces and the third-party skills to keep out of the repo |
| [`agents/AGENTS.md`](agents/AGENTS.md) | Global rules for every agent: scope, review, verification, safety with production, secrets and data |
| [`agents/skills/`](agents/skills) | Global skills, listed below |
| [`workspaces/example/`](workspaces/example) | A workspace hub: rules, a saved-commands skill, a plan and a task record |
| [`claude/`](claude) | `CLAUDE.md`, the session-start hook and the scripts for several Claude Code accounts |
| [`codex/`](codex), [`antigravity/`](antigravity) | Config and hook templates, and setup notes |

| Skill | What it does |
| --- | --- |
| [`dotagents`](agents/skills/dotagents/SKILL.md) | Teaches every agent how this setup works and how to sync and publish it |
| [`delegate`](agents/skills/delegate/SKILL.md) | Hands a job to Codex, Antigravity or another Claude account, and reads any agent's past sessions |
| [`backup`](agents/skills/backup/SKILL.md) | Zips a folder the repo does not mirror onto the repo's private GitHub releases, and restores it |
| [`claude-accounts`](agents/skills/claude-accounts/SKILL.md) | Runs Claude Code under several logins that share one configuration |
| [`presentations`](agents/skills/presentations/SKILL.md) | Builds, renders, diffs and checks a python-pptx deck without overwriting the user's PowerPoint edits |
| [`documents`](agents/skills/documents/SKILL.md) | HTML to PDF, SVG to PNG and HTML to DOCX |
| [`git`](agents/skills/git/SKILL.md), [`kubectl`](agents/skills/kubectl/SKILL.md), [`typescript`](agents/skills/typescript/SKILL.md), [`vscode`](agents/skills/vscode/SKILL.md), [`disk-cleanup`](agents/skills/disk-cleanup/SKILL.md), [`windows-power`](agents/skills/windows-power/SKILL.md) | Saved commands: one topic each, one line per command. Agents add to them when a command proves worth repeating |

## Set it up

Needs Windows 11, Git, the GitHub CLI (`gh`), PowerShell 7 and at least one of the agents.

1. **Make your own private copy.** Select **Use this template** on GitHub and create a **private**
   repository. It will hold your rules, plans and task records, so do not make it public. Clone it
   to your home folder; the hooks expect it at `~/dotagents`.

   ```powershell
   git clone https://github.com/<you>/dotagents "$HOME\dotagents"
   ```

   Delete `.github` and `.graphite.yml` from your copy; they belong to this repository's
   organisation. Run every command below in PowerShell 7 (`pwsh`), whose default execution policy
   runs these scripts.

2. **Start each agent once, then close it.** This creates `~/.claude`, `~/.codex`, `~/.gemini` and
   `%APPDATA%\Zed`. An agent that is not installed is skipped.

3. **List your workspaces** in `dotagents.config.psd1`, and rename `workspaces\example` to match
   the first one. A workspace that does not exist yet is created from that folder in the next step.

   ```powershell
   Workspaces = @(
       @{ Name = 'work'; Root = 'C:\Code\work' }
   )
   ```

4. **Keep what you have.** The next step overwrites `~/.agents/AGENTS.md`, `~/.claude/CLAUDE.md`,
   the skills of the same name and each workspace's `AGENTS.md`. Move existing rules into
   `agents\AGENTS.md` and existing skills into `agents\skills` in the repo first, then delete the
   old `~/.claude/skills` and `~/.gemini/config/skills` folders so they can become junctions.

5. **Restore and link.**

   ```powershell
   & "$HOME\dotagents\sync.ps1" -Restore
   ```

   It writes every file from the repo to its real location and prints one `Linked` line per
   pointer.

6. **Add the session-start hooks** that repair the pointers: merge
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

<p align="center"><img src=".images/sync.png" width="900" alt="One run of sync.ps1: repair the pointers, mirror each real path into the repo, receive changes from GitHub and write them back, then with -Publish commit and push. -LinkOnly repairs pointers only; -Restore rebuilds a new machine."></p>

| To do this | Run |
| --- | --- |
| Sync with GitHub both ways and see what changed | `& "$HOME\dotagents\sync.ps1"` |
| The same, then commit and push | `& "$HOME\dotagents\sync.ps1" -Publish "message"` |
| Repair the pointers after editing the rules | `& "$HOME\dotagents\sync.ps1" -LinkOnly` |

Or ask any agent to "sync dotagents": the `dotagents` skill runs the sync, reads the status, scans
the changes for secrets and publishes.

- **A new rule** goes in `~/.agents/AGENTS.md`, or in a workspace's `AGENTS.md` when it only holds
  there.
- **A new skill** is a folder with a `SKILL.md` in `~/.agents/skills` or `<workspace>\.agents\skills`.
- **A third-party skill** you install goes in `InstalledSkills`, so the repo does not carry it.
- **A new workspace** is one more entry in `Workspaces`.

## Agents working with agents

<p align="center"><img src=".images/delegate.png" width="900" alt="Any agent session writes a prompt file and runs Invoke-Agent.ps1, which starts Codex, Antigravity or Claude Code headless, read-only unless -AllowEdits, and returns the answer with a session id. Get-AgentSession.ps1 lists and reads every agent's transcripts."></p>

The `delegate` skill lets any agent hand a job to another one as a headless session: a second
opinion from Codex, a design pass from Antigravity, or a long job on a second Claude account's
usage. Jobs are read-only unless the user asks for edits, cannot delegate again, and come back with
a session id for follow-ups. The same skill reads every agent's transcripts, so "continue what
Codex was doing" works from any agent.

## Why it is built this way

- **Hard links and junctions, not symbolic links.** Windows needs administrator rights for
  symbolic links. Folders become junctions, single files hard links.
- **Every session repairs the pointers.** Some tools save a file by replacing it, which breaks a
  hard link. `-LinkOnly` writes the newest copy into the hub and links again, and each agent runs
  it from a session-start hook.
- **Rules tell agents to read up to the workspace root.** Codex and Antigravity stop looking at a
  repository's root, so on their own they never see the workspace's `AGENTS.md` and skills.
- **The sync refuses to run when a source folder is missing.** A mirror of a missing folder would
  be deleted and pushed.
- **Backups go to releases of a private repo only.** Large folders stay out of git history, and
  the script refuses a public repo, whose release files anyone can download.
- **Delegated jobs are read-only and cannot delegate.** A hand-off cannot change files by surprise
  or loop between agents.
- **Credentials stay on the machine.** Logins, `config.toml`, MCP tokens, transcripts, caches and
  `settings.local.json` are never mirrored. `~/.claude/settings.json` is, so keep keys out of its
  `env` block and put them in `settings.local.json` or environment variables. The `dotagents` skill
  scans every change for secrets before it publishes.

## Limits

- Windows only: junctions, hard links, `robocopy` and `fsutil` do the work.
- `Get-AgentSession.ps1` reads each agent's own transcript format, which is undocumented and changes
  with agent updates.
- A headless Antigravity session cannot run shell commands or ask for permission.

## Licence

[MIT](LICENSE)
