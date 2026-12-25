---
name: memory-sweep
description: "Find likes, dislikes and rejected ideas that the user said in past Claude Code, Codex and Antigravity sessions but no agent saved, and add the approved ones to ~/.agents/memory. Use when the user asks for a memory sweep, asks what the memory missed, or asks to tidy the memory."
---

# memory-sweep

The memory is `~/.agents/memory`. Its `INDEX.md` lists the files and says how an entry is written.
Agents save a reaction when the user gives it; this sweep catches what they missed.

## Commands

Print every message the user wrote since a date that reads like a reaction, from all three agents,
with its date, agent, folder, session id and the words around it. Start from the `Last sweep` date
at the end of `INDEX.md`. The word list is English; add your own words to `$reaction` in the script:

```powershell
pwsh -NoProfile -File "$HOME\.agents\skills\memory-sweep\Get-Reactions.ps1" -Since <date>
```

Read the session behind a line when it does not say what the user was reacting to:

```powershell
pwsh -NoProfile -File "$HOME\.agents\skills\delegate\Get-AgentSession.ps1" -Id <id>
```

Commit and push only the memory. Every session start runs it, so it is needed only to push at once:

```powershell
& "$HOME\dotagents\sync.ps1" -BackUpMemory
```

## Steps

1. Run the first command. Drop false matches, such as a question or a bug report, and anything the
   memory, the `AGENTS.md` files or a skill already says.
2. Write each remaining line as an entry in the `INDEX.md` format, grouped by file.
3. Show the user the list and save only what they approve.
4. Set `Last sweep` to today, and check that every file is in the `INDEX.md` table and has at most
   40 entries.
