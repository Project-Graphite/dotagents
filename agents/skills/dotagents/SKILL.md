---
name: dotagents
description: "How the shared agent setup works and how to sync it - the .agents hubs and memory that Claude Code, Codex and Antigravity all read, the pointers into them, and the dotagents repo that mirrors them to GitHub. Use when the user says dotagents, asks to sync or publish agent config, or when adding or moving a shared rule, skill, workspace or agent pointer."
---

# dotagents

## The idea

Each scope has one hub. Every agent reads the hub, an agent's own folder holds only pointers into
it, and the dotagents repo mirrors the hubs to GitHub. A rule or skill is written once and every
agent has it at once; nothing is copied between agents.

| Scope | Rules | Skills and records |
| --- | --- | --- |
| Global | `~/.agents/AGENTS.md` | `~/.agents/skills` |
| Each workspace | `<workspace>\AGENTS.md` | `<workspace>\.agents` |

The user's memory, `~/.agents/memory`, sits in the global hub. Agents reach it by path through the
"Use the user's memory" rule, so it needs no pointer. Its `INDEX.md` lists the files and the entry
format; the `memory-sweep` skill finds reactions that were never saved.

How each agent reaches a hub:

| Agent | Global rules | Global skills | Workspace rules | Workspace skills |
| --- | --- | --- | --- | --- |
| Claude Code | `~/.claude/CLAUDE.md` holds `@~/.agents/AGENTS.md` | `~/.claude/skills` is a junction | `CLAUDE.md` holds `@AGENTS.md` | `.claude/skills` is a junction |
| Codex | `~/.codex/AGENTS.md` is a hard link | reads `~/.agents/skills` | reads `AGENTS.md` from the repo root down | reads `.agents/skills` up to the repo root |
| Antigravity | `~/.gemini/AGENTS.md` is a hard link | `~/.gemini/config/skills` is a junction | reads `AGENTS.md` up to the repo root | reads `.agents/skills` up to the repo root |

Codex and Antigravity stop at a repository's root, so they do not load a workspace's `AGENTS.md` or
`.agents/skills` from inside one of its repositories. The global rules tell every agent to read
them up to the workspace root.

A hard link breaks when a tool replaces the file instead of writing into it, which Claude Code's
edit tools do. `sync.ps1 -LinkOnly` repairs every pointer: the newest copy is written into the hub
and the pointer is linked again. Each agent runs `sync.ps1 -BackUpMemory` at session start through a
hook, which does the same repair and then pushes the memory.

## The repo

`~/dotagents`, a private GitHub repo, one folder per source:

- `agents/`: `~/.agents`, that is `AGENTS.md`, `memory` and the skills written here. Installed third-party skills
  are named in `InstalledSkills` in `dotagents.config.psd1` and stay out of the repo.
- `workspaces/<name>/`: one per entry in `Workspaces` in `dotagents.config.psd1`: the workspace's
  `AGENTS.md`, `CLAUDE.md`, `.claude/settings.json`, the `.agents` skills, plans, tasks, reports and
  research (`.R&D`), and the archived plans, tasks and reports under `.Archive\.agents`.
- `claude/`, `codex/`, `antigravity/`: only what that one agent reads: settings, scripts, hooks and
  setup notes.

`agents/` and `workspaces/` sync both ways with GitHub. The agent folders go one way, from this
machine to the repo.

## Commands

When the user runs this skill with no other request, update the repo: run the sync, read the status
it prints, scan the changed files for secrets, then run the sync again with `-Publish`. Running the
skill is the instruction to push.

`& "$HOME\dotagents\sync.ps1"`: repair the pointers, refresh every repo folder from its real
location, then pull new commits from origin and write the files they add, change or delete under
`agents/` and `workspaces/` back to their real locations (printed as `Received <path>`), and print
what changed. It stops before copying anything when a source root is missing, because a missing
source deletes its mirror, and stops without writing back when local and remote changes conflict in
the repo or the repo has unpushed commits.

`& "$HOME\dotagents\sync.ps1" -Publish "message"`: the same, then commit everything with that
message and push.

`& "$HOME\dotagents\sync.ps1" -LinkOnly`: only repair the pointers; no copying and no network. Run
it after editing `~/.agents/AGENTS.md`.

`& "$HOME\dotagents\sync.ps1" -BackUpMemory`: repair the pointers, then commit and push
`agents/memory` alone. It leaves every other change in the repo uncommitted, stays off the network
when the memory has not changed, and stops without committing when GitHub cannot be reached, origin
has newer commits, or the repo has unpushed commits outside the memory.

`git -C "$HOME\dotagents" status --short`: see what changed since the last sync.

`& "$HOME\dotagents\sync.ps1" -Restore`: for a new machine only, write every tracked file from the
repo to its real location, overwriting what is there, then create the pointers.

## Changing the setup

- A new preference goes in the memory, in the format its `INDEX.md` gives. The next session start
  pushes it.
- A new shared rule goes in the hub's `AGENTS.md`; a new shared skill is a new folder in the hub's
  `skills`. Both sync without further setup.
- After installing a third-party skill, add its folder name to `InstalledSkills` so it stays out of
  the repo.
- A new workspace is a `Name` / `Root` entry in `Workspaces`. Give it an `AGENTS.md`, a `CLAUDE.md`
  holding `@AGENTS.md` and a `.agents` folder, then sync; the `.claude\skills` junction is created
  for it.
- To point an agent at a hub, add an `AgentHome` / `Link` / `Target` entry to `$sharedLinks` in
  `sync.ps1`: a folder target makes a junction, a file target a hard link. A pointer whose agent
  home does not exist is skipped.
- To track another path, add a `Source` / `Destination` pair to `$trackedPaths`; add
  `ExcludedDirectories` to skip subfolders. A destination under `agents\` or `workspaces\` syncs
  both ways.
- Moving a tracked folder needs its new path in `$trackedPaths` in the same change, or the next sync
  deletes its mirror.
- Credentials, `config.toml`, MCP tokens, transcripts, caches and `settings.local.json` stay
  untracked.
