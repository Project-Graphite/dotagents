# Memory

What the user liked, disliked and turned down. These are preferences, not rules. Find the task in
the table and open only the files that match it. The table is empty until the first entry is saved.

| File | Open it for |
| --- | --- |

## Saving an entry

One line per entry, newest first:

`- Likes | Dislikes | Rejected | Fact: what, and where it applies. "the user's words" (YYYY-MM-DD)`

- **Where:** `projects/<name>.md` for one project, `design/`, `writing/`, `code/` or `working/` for
  taste that crosses projects, `about.md` for lasting facts. Create the file when it is missing and
  add it to the table above.
- **Only what the user said.** Quote it. Add a reason only when the user gave one. Silence, "ok" or
  "go" is not a like.
- **Keep the scope.** A reaction to one thing stays about that thing. When the user says the same
  about something else, move it to the file that covers both.
- **Newest wins.** Replace an entry that the user has changed their mind about.
- **Name the maker.** When the reaction is about how well an AI did a kind of job, save it in
  `working/agents.md` with the agent and model.
- **Link it** when it can be opened again: a commit, a file or a screenshot path.
- **Suggest a rule** when the same preference comes up in three separate tasks. If the user agrees,
  it moves to `AGENTS.md` or a skill and leaves the memory.
- **Stay small.** At 40 entries, merge or split the file.
- **Never save** secrets, client data or remarks about other people.

Last sweep: never
