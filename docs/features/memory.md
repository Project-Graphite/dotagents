# Memory

All agents share short notes about your preferences and rejected ideas. Session-start hooks automatically back up these notes to your private repository.

## Preferences, not rules

| | Rules | Memory |
| :--- | :--- | :--- |
| Location | `AGENTS.md` | `~/.agents/memory` |
| Read | Every session | Only when a task matches |
| Strength | Must be followed | Loses to the user's request, the rules and the skills |

The "Use the user's memory" rule in `~/.agents/AGENTS.md` tells an agent when to read the memory and when to save to it. `claude/settings.example.json` turns Claude Code's own memory off, so preferences stay in one place.

## Layout

| Path under `~/.agents/memory` | Holds |
| :--- | :--- |
| `INDEX.md` | One line per file, the entry format and the date of the last sweep. |
| `design/`, `writing/`, `code/`, `working/` | Taste that crosses projects. |
| `projects/<name>.md` | Taste that belongs to one project. |
| `about.md` | Lasting facts about the user. |

The template ships `INDEX.md` only. An agent creates the other files when the first entry needs them.

## Entries

An entry is one line with a verdict, its scope, the user's words and the date:

```markdown
- Dislikes: pop-ups that cover the page, in the web app. "stop putting things in my face" (2026-01-05)
```

The verdict is `Likes`, `Dislikes`, `Rejected` or `Fact`. `INDEX.md` holds the full rules for writing one. A file is merged or split at 40 entries.

## Behaviour

| Step | Detail |
| :--- | :--- |
| Read | Before work the user will judge by taste, the agent reads `INDEX.md` and opens the files that match. |
| Save | When the user says what they like, dislike or turn down, the agent saves the entry without asking and says so in one line. |
| Back up | Each session-start hook runs `sync.ps1 -BackUpMemory`, which commits and pushes `agents/memory` alone. See [Sync](sync.md). |
| Sweep | The `memory-sweep` skill lists past messages that read like a reaction. The agent drops false matches, saves the rest and lists what it added. |

## Notes

- Use a memory sweep to review feedback an agent missed.
- The word list in `Get-Reactions.ps1` is English.
- Codex writes to the memory only with the `writable_roots` entry from `codex/config.example.toml`. See [Configuration](../configuration.md).
- Session-start hooks push saved entries at the start of the next session.

Parameters are in [Skill scripts](../reference/skill-scripts.md).
