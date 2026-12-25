# Past one question

Read [SKILL.md](SKILL.md) first; its rules apply at every level. Rounds with a target in the same
role continue its session with `-ResumeSessionId`, so nothing is briefed twice. A new role, such as
a builder or an inspector, starts a new session, and an inspection always does.

| Level | Cap | The user is asked |
| --- | --- | --- |
| Back and forth | 3 rounds | Only when the disagreement is about taste or scope |
| Review | 5 rounds | When the cap is hit without an approval |
| Hand-off | 2 fix rounds | Before the other agent's work goes into the project |
| Loop | The caps above | Four times: assumptions, questions, the reviewed plan, the final result |

The user can set another cap ("three rounds at most"). Every level ends at its cap. When it is hit
without agreement, list each open point with both positions. Never report agreement that did not
happen.

## Back and forth

For working something out together: "go back and forth with Gemini on this", "push back on that".

The other agent remembers the session, so the next prompt file holds only the new message:

- what you accepted and changed, a line each;
- for each point you reject, the reason and the evidence: the file and line, the test output;
- the one or two questions that would change your mind.

Do not resend material it already has, and do not soften a rejection to keep the peace. Tell the user
one line per round: what came back and what you are pushing on next.

It ends in one of three ways:

- **You agree.** Report what changed along the way and the result.
- **The cap is hit.** List each open point with both positions.
- **It is about taste or scope.** Stop at once and bring it to the user. More rounds between two models
  do not settle a preference.

## Review

For attacking something before it is built on: "have Codex tear this apart", "review this plan".

First brief:

> You are reviewing `<what>` before `<what happens next>`. Be skeptical and specific: your job is
> to find what breaks, not to agree. Read `<path>` and whatever else you need under `<folder>`. For
> each flaw say where it is, what is wrong, how sure you are and a one-line fix. Change no files.
> End with exactly one line: `VERDICT: APPROVED` if it is sound enough to go ahead, or
> `VERDICT: REVISE` if material problems remain.

Each round:

1. A failed job is not a verdict either way: report it and stop. An answer with no clear verdict
   line counts as `REVISE`.
2. `APPROVED` ends the review. On `REVISE` you decide what holds: the reviewer advises. Make the
   changes, and note what you changed, what you rejected and why. Taking every finding defeats the
   check as surely as ignoring them all.
3. Next brief: "I revised it. Read it again at `<path>`. Check whether your earlier findings are
   answered and flag anything new. Same last line."

An approval covers the text that was reviewed. When the plan or the diff changes afterwards, it
needs another round.

At the end, tell the user what the review improved and how many rounds it took. When the cap is hit
without an approval, list each point the reviewer still holds with your answer to it; the user breaks
the tie. For a stuck **technical** point you may offer one tie-break by a model that has not taken
part: send the two positions as "A" and "B", with no model names and no hint of which is yours,
plus the evidence for each. It informs the user's decision and does not make it. Never use it for taste
or scope.

When the user asks for two reviewers, both get the same first brief at the same time, blind to each
other. Later briefs include the other reviewer's open objections. The cap covers the whole review.

## Hand-off

The other agent makes something and you check it: a build from a plan, its own version of what you
are making, or one part of a split. It needs `-AllowEdits`, so only when the user asked for it.

**Where it writes.** When the user asked for the change in place, run it in the project and review the
diff afterwards. When the result should be checked before it lands, as with a build or a version to
compare, give it a folder of its own as `-WorkingDirectory`: a git worktree, or a staging folder
holding the files it builds on. That keeps its work apart from the user's tree. It is a boundary only
without `-OwnSetup`, and only when the folder is outside the temp folder, where Codex and
Antigravity can write anyway.

**Which agent.** Codex builds and tests inside its sandbox, so it is the one for a build that has
to compile or run tests. Claude Code and Antigravity write files only: run the build and the tests
yourself and send the output back in the next round.

Before it starts:

1. Record the starting commit and `git status`. Never stash, discard or overwrite the user's
   uncommitted work to get a clean tree.
2. Make sure its folder holds what it builds on. A fresh worktree has the last commit and none of
   the uncommitted changes.
3. For a split, write down in the brief which paths are its own; everything else is yours. Do not
   let two writers touch the same file.
4. The brief needs the goal and the plan's path, the paths and patterns to follow, what is out of
   scope, what to deliver and where, the exact command that proves it, "do not commit, push or
   install global software", and "finish with what you made, what you did not finish and what you
   were unsure about".

When it comes back:

1. A failed job is a failed build. It may have left half-written files: look before reusing the
   folder.
2. Read everything it made: the full diff against the starting state, and the untracked files
   `git status` lists. Its own summary is a claim, not a result.
3. Run the check yourself.
4. Send fixes to the same session. After two fix rounds, finish the rest yourself and say so.
5. Putting its work into the project is yours to do, after the user's yes, unless they already said to
   merge it. Copy only the files you reviewed, by name.

**Whoever built it does not grade it alone.** When the other agent built it, you check it. When you
built something that matters, a fresh read-only job to another model checks it, given the plan, the
base commit and the diff, and asked for findings with file and line. Fix each finding or reject it
with a reason, re-check once, then stop.

**Own versions, side by side.** Finish yours before you open the other. Show both in the same
form, labelled by who made each, say what each does differently and where each is weaker, yours
included, and give your pick. The choice is the user's; do not blend the two unless they ask.

Report exactly one of these, then the details: **done and checked**, **done with gaps**,
**needs a new plan**, or **failed**.

## Loop

For work that is expensive to get wrong: auth, data models, concurrency, migrations, payments, a
new system. It is too heavy for anything small; say so and offer an Ask or a Review instead.

You plan and coordinate. Another model reviews the plan. You build unless the user names a builder. A
model that did not build inspects the result in a fresh session; with all three agents, pick the
one that neither planned nor reviewed, so the last check is a cold read. State the line-up in one
line before the review starts, such as "Gemini reviews the plan, I build, Codex inspects". Asking
for the Loop authorizes these jobs.

1. **Recon, alone.** Read the code and the docs, or research a new project. Present one list of
   assumptions with their sources, once, as a batch.
2. **Requirements.** Ask only the decisions that change the outcome, each with your recommendation
   and the cost of guessing wrong. Write the plan to `.agents/.Plans/YYYY-MM-DD-topic`: the goal,
   observable acceptance criteria, the approach with its contestable choices named, the non-goals
   and the exact proof commands.
3. **Plan review.** Run the Review level on the plan file and keep the findings and what you did
   with each beside the plan. The user signs off the reviewed plan. A request to plan is not a request
   to build.
4. **Build and inspect.** Build it, or hand it off as above. Run the proof commands yourself. The
   inspector gets the plan, the base commit and the diff in a fresh read-only job. Fix each finding
   or reject it with a reason, and inspect once more in another fresh session. If you take over a
   build the other agent started, you became a builder and your changes need their own inspection.

Present the final diff, the proof results, what the inspection covered and what is still open. The
existing rules on commits and pushes still apply.
