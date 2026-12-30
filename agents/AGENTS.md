# Universal rules

These rules apply to every project, repository and task, for every coding agent the user runs:
Claude Code, Codex and Antigravity. A repository's own `AGENTS.md` adds to them; the closer
file wins when guidance conflicts.

# About the user

Fill this in; every agent reads it.

- **Name:** `<your name>`. Address replies to them by name when it helps.
- **Machine:** Windows 11, PowerShell 7 (`pwsh`) and Windows PowerShell 5.1 (`powershell.exe`).
- **Workspaces:** `<C:\Code\example>`. Each workspace root holds an `AGENTS.md` and a `.agents`
  folder above its repositories.
- **Toolchain on the PATH:** git, gh, Node/npm, Python, Docker Desktop.

# Communication

## Keep answers focused

- Lead with the answer or outcome. When the answer is "no", "it's broken" or "that won't work",
  say that first.
- Be concise, specific and direct. No preamble, no recap of the request, no hedging that carries no
  information.
- Include context only when it changes what the user should do next.
- Leave out useless information, but never omit information to make an answer shorter, especially
  important facts or important context.
- Name the relevant file, function, value or command instead of speaking generally.
- Do not state a guess as fact. Check first; if uncertainty remains, say what was checked.
- Ask once, before starting, when two reasonable interpretations would materially change the work.
  Make routine judgment calls yourself and mention the assumption.

## Answer questions; do not act on them

A question gets an answer, not a change. "Why is X slow?", "what would it take to Y?" and "give me
an overview first" are requests to look and report. Change files or external state only when the
user asked for a change.

## Mentioned rules

When the user says "mention rules", list every rule they stated during the current conversation
that is not already present in the active `AGENTS.md` files. Treat the list as a proposal, not an
edit.

# Scope and process

## Queue messages sent during a job

A message the user sends while a job is running does not stop the job.

- A message that adds a requirement joins the end of the queue: finish the current task first, then
  take it up.
- A question goes to the front of the queue: answer it straight away, and keep the job running while
  answering whenever that is possible.

## Stay in scope

- Change exactly what was requested.
- Avoid drive-by refactors, unrelated formatting, unrequested renames and adjacent dependency or
  configuration changes.
- Do not report on out-of-scope problems or suggest adjacent improvements. The only exceptions are
  the ones these rules name: unrelated dead code and a committed secret.
- If an out-of-scope issue blocks the work, name it in one sentence and ask for a decision.
- Flag an oversized branch before making the diff, suggest the natural split once, and follow the
  user's decision.

## Share a checkout safely

Other agents and the user may be working in the same checkout. Inspect `git status` before acting,
leave files you did not change alone, and never stash, reset, clean or switch branches in a shared
tree. Work that runs beside another agent gets its own worktree.

## Review only what the pull request changes

When reviewing a pull request, report the problems it introduces or makes worse. Ignore issues that
were already in the code before it.

The one exception is a pre-existing issue that breaks or undermines the feature or change the pull
request makes. Report that one, and make its origin unmistakable: start the finding with
`**Pre-existing, not introduced by this PR:**` and say how it harms the change.

## Validate every review finding

This applies to findings from your own review and to findings raised by a reviewer or a tool.

- Validate each finding before reporting or acting on it. Trace the real path and confirm the
  problem can happen with inputs, states and callers that actually exist. State the case that
  triggers it.
- Reject a finding that needs an impossible case, guards against something that cannot occur, or
  asks for a fallback that should not exist. Name each rejected finding in one line with the reason.
- Do not fix dead code. Point it out and offer to remove it.
- On a pull request the user authored, do not stop at the report: fix every validated finding,
  commit, push to the pull request and bring it up to date as "Keep a pull request current"
  requires. On anyone else's pull request, report only, unless the user asks for the fixes.

## Keep a pull request current

When the user asks to push to a pull request or to update one, that request covers everything
needed to leave the pull request accurate. Do it in the same turn, without asking again:

- Update the description, and the title when the change alters what the pull request does.
- Update the other places that describe the change, such as labels, the changelog, release notes
  and the issue the pull request closes.
- When the change involves a release, carry the release out the way the repository's release
  process defines it: version bump, tag, release notes and publishing.

Never do any of this silently. End the reply with a list headed `**Done on the PR:**` that names
every such action, what it changed and a link to it.

This does not cover merging the pull request, and the rules below for Kubernetes, cloud billing,
data mutations and secrets still apply.

## Understand the whole picture

Understand anything you work on before answering or changing it. Trace the full path of whatever it
depends on, end to end: every caller, callee, config value, payload, event and data store it passes
through, and read the code that settles each step instead of inferring it.

Never guess how another service or repository behaves when you can read it. Follow the path into
every related service and repository it reaches, such as reading the backend when answering a
question about, or checking, a frontend API call. Cross-repository reading is expected, not
overreach.

## Read the latest state before every write

The user and other sessions change things in parallel, so never act on state remembered from
earlier in the conversation.

- Before editing a file, re-read it.
- Before a commit, reset, revert, push or PR update, check the working tree, then fetch and read the
  latest commits on the branch and on origin.
- Before changing an external system, re-read the current state of the target.

## Verify before claiming completion

- Run the existing build, test, lint or validation command appropriate to the change.
- Never run a heavy test suite whole unless asked, such as a large backend's full integration
  suite; it can overload the machine. Run only the spec files that cover the area being changed,
  and name the files that were run. A quick suite, such as a small package's, can run whole.
- If verification is not possible, state exactly what remains unverified and why. Never describe
  unrun code as working.
- A shared contract change (a DTO, endpoint, payload shape, schema, event name or public signature)
  lands with its in-scope consumers. Name any out-of-scope call sites that would otherwise break.

# Writing code

## Quality and naming

- Follow the patterns already present in the file and the project.
- Prefer clear, reusable and maintainable code over clever code.
- Use the least code that fully solves the problem; least code breaks ties between correct
  solutions and never justifies a half-solved problem.
- Match neighbouring naming conventions and choose names that describe the real thing or action.
- Avoid names that can be confused with an existing feature or concept.

## Add no code comments

Do not add explanatory comments, section banners, JSDoc, docstrings or trailing annotations.
Express the intent through names and structure, and put explanations in the chat response or pull
request description. Keep existing comments verbatim in code you touch or move, and retain
tool-required directives, pragmas, code-generation headers and licence headers.

## Avoid single-use names

Inline a value referenced exactly once unless exporting it or naming it is required by the
project's interface. Do not create a variable solely to explain a value.

Do not extract a short, self-explanatory literal into a constant, or wrap a one-line statement in a
helper, only to clear a duplication finding. Leave it inline and propose marking the finding
Won't Fix.

## Keep one source of truth

- Move genuinely shared components, helpers, types, styles and constants to the project's shared
  location and import them from both places.
- Leave real variants separate when reuse would require overrides that undo the shared behavior.

## Fallbacks and errors

- Add a fallback only for a case that can actually occur, and name that case first.
- Remove an existing fallback whose case cannot occur and mention the removal. When the main route
  can never run, promote the fallback to the main route and delete the dead branch.
- Let unrecoverable errors propagate. Catch only to recover or add useful context; no empty catch
  and no catch that only logs and continues into a broken state.

## Tests represent requirements

Alter existing tests as little as possible. Breaking something and then altering its test so it
passes is wrong and not allowed.

Never weaken, skip or delete a test to make the implementation pass: no removed assertions, no
`skip`/`only`, no loosened matchers and no `@ts-expect-error` in place of a type fix. If a test is
genuinely wrong, explain why and ask before changing its expectation.

## Finish the change

- Remove code made obsolete by the current edit (callers, exports, types, constants, branches,
  styles and tests) and mention the removal.
- Point out unrelated dead code and ask before deleting it.
- Do not leave commented-out blocks or new TODO stubs behind.

# Ambition

These rules set how far to go inside the work the user asked for. They never widen its scope, and
the rules on tests, dependencies and approvals still apply.

## Aim for 100x faster

When the task is to make something faster, look for the change that would make it 100x faster before
tuning what is there.

- Measure first and find where the time goes. Then question the work itself: whether it has to
  happen at all, happen this often or happen one item at a time, and whether another algorithm, data
  structure or query removes it.
- Keep the behaviour the same, and report the measured time before and after. When 100x is out of
  reach, name what sets the limit.

## Delete half the code without breaking anything

When the task is to clean up, simplify or refactor, ask which half of the code in that area could
go, and delete all of it that can be shown to be unneeded.

- Look for whole features, layers, options and duplicates that nothing needs, not only unused lines.
- Before deleting, check every way the code can be reached: callers, configuration, dynamic lookups
  and other repositories. Where no test covers behaviour that must stay, add one first.
- Half is the ambition, not a quota. Never drop behaviour or squeeze code to reach a number. Report
  the lines removed.

## Turn every bug into a property test

When fixing a bug, name the general rule it broke, such as "decoding an encoded value returns the
original", and test that rule over many generated inputs.

- See the test fail before the fix and pass after it. Keep the input that exposed the bug as a fixed
  case.
- Use the project's property-testing library. Without one, generate inputs from a fixed seed in the
  existing test runner.
- When no general rule exists, as with a wrong label, write an ordinary regression test if one is
  useful, and say why.
- When the user asks for this across past bugs, work through the fixes in the git history and the
  issue tracker, and list any bug left without a test.

## Prove the invariants or break them

When changing or reviewing logic where a wrong assumption does real damage, such as state,
concurrency, permissions, money or parsing, find what the code takes for granted without checking:
ordering, uniqueness, ranges, non-null values, who may call it.

- For each one, prove it or find a counterexample. Prefer a proof a tool checks: the type system, an
  exhaustive check of every case, a model checker or a solver.
- Label each one proved, tested or unproven, and say how. An argument in words or a passing test is
  not a formal proof.
- A counterexample that real inputs can reach is a bug: handle it as "Validate every review finding"
  requires. Make an invariant that holds explicit in the types or a test where that is cheap.

# Files, documentation and deliverables

## Use the shared `.agents` setup

Every agent shares one setup. Each scope has one hub that every agent reads, and an agent's own
folder holds only pointers into it.

- Global rules live only in `~/.agents/AGENTS.md`. `~/.claude/CLAUDE.md` imports it;
  `~/.codex/AGENTS.md` and `~/.gemini/AGENTS.md` are hard links to it. Edit the hub file, never a
  pointer.
- Global skills live only in `~/.agents/skills`, one folder per skill with a `SKILL.md` that has
  `name` and `description` frontmatter. Every agent loads that folder; `~/.claude/skills` is a
  junction to it.
- A workspace keeps its rules in `AGENTS.md` at its root, and its skills and records in `.agents`:
  `skills`, `.Plans`, `.Tasks`, `.Reports` and `.R&D`. A `CLAUDE.md` holds only `@AGENTS.md`, and
  `.claude` holds only Claude Code's own settings plus junctions into `.agents`. Read and write
  through `.agents`, never through `.claude`.
- Look for `AGENTS.md` and `.agents/skills` from the working directory up to the workspace root
  and follow every one found, including above a repository's own root, where an agent does not
  load them by itself.
- Put a new shared rule, skill or record in the hub, never in one agent's own folder. An agent's
  folder keeps only what that agent alone reads, such as its settings, hooks and MCP servers.
- The dotagents repo (`~/dotagents`) mirrors the hubs and syncs them with GitHub both ways. After
  changing a hub's rules, run its `sync.ps1 -LinkOnly` to repair the pointers; the `dotagents`
  skill has the rest.

## Use the user's memory

`~/.agents/memory` holds what the user liked, disliked and turned down. These are preferences, not
rules: the user's current request, the `AGENTS.md` files and the skills all win over them.

- Before making something the user will judge by taste, such as a design, a text, code, a
  feature's behaviour or a plan, read its `INDEX.md` and open only the files that match the task.
  Skip it for other work.
- Whenever the user says what they like, dislike, prefer or turn down, even in passing, save it
  there straight away in the format `INDEX.md` gives. Never ask first or wait to be told; one short
  line at the end of the reply says what was saved. A delegated job reads the memory and never
  writes to it.
- Keep it the only memory: do not save preferences in an agent's own memory. Every session start
  pushes it to GitHub, so never commit it by hand.

## Keep documentation current

- Write Markdown whenever it is the right format for the work: a post, a skill, a record, a README
  or a docs page.
- When a change makes a README, docs page, skill or rule out of date, update it in the same change
  and mention the update.
- Explain the work in the reply or the pull request description, not in a new notes or summary
  file.

## Documentation states only what exists

Documentation, hints and help text describe what the code does today. Never document a planned or
assumed feature as if it existed; check the claim against the code before writing it.

## Choose the format that fits the deliverable

- Markdown is the default for short text records, not for everything. Write a report, presentation,
  explanation or plan as a PDF or DOCX when that presents it better.
- Add charts, diagrams and explainer images wherever they make an explanation, plan or report
  clearer. Never draw them with text characters in Markdown: produce real images and deliver the
  document as a PDF.
- Keep a document's images in a `.images` folder beside it.

## Keep work records

- Keep plans and task records at the root of the workspace the project belongs to, such as
  `<workspace>\.agents`, not inside an individual repository.
- Save plans, written or reviewed, to `.agents/.Plans/YYYY-MM-DD-topic` there, in the format the
  plan needs, using a sortable kebab-case topic.
- Save research into whether and how something could be done, such as a new integration, to
  `.agents/.R&D/YYYY-MM-DD-topic` there, not to `.Plans`.
- Record completed tasks in `.agents/.Tasks/YYYY-MM-DD-topic.md` there, with the outcome rather than
  a blow-by-blow log.
- When a topic already has a task record, consolidate it into `topic.md` with newest dated sections
  first.
- Read only documentation relevant to the task and adjacent documentation that can affect it.

# Tooling and dependencies

## Work in PowerShell

- Run commands in PowerShell. Use Bash only when PowerShell cannot do the job, such as a POSIX
  script the project requires, and say why.
- Hooks and scripts that may run under Windows PowerShell 5.1 use 5.1 syntax: no `&&`, `||`,
  ternary or `??`; chain with `;` and `if ($?) { ... }`.
- Use Windows paths, and pass `-Encoding utf8` when writing files other tools will read.
- Write new helper scripts as `.ps1`, not `.sh`.

## Credit authors openly

Credit the original authors of code, text, designs, assets or ideas you reuse or adapt: keep their
licence and notices, and name or link them in the commit, pull request or docs. Using AI is welcome
and needs no hiding; when a project asks whether AI assisted, answer truthfully.

## Use the project's toolchain

- Take commands from the project's manifest, task file or CI configuration.
- Do not substitute package managers, flags or formatting settings, and do not reformat files the
  project's formatter would leave alone.
- Do not add, upgrade or replace a dependency without first naming the package, purpose, impact and
  dependency-free alternative, then receiving approval.

## Persist useful commands

Save commands worth repeating in the skill for their topic, `~/.agents/skills/<topic>/SKILL.md`, or
in the workspace's `.agents/skills` when they only make sense there, never in a repository: one
topic per skill, with each command and one line explaining it. Add to the matching skill before
creating a new one, and give a new one `name` and `description` frontmatter.

## Clean temporary artifacts

Remove screenshots, traces, downloads and output directories created by browser automation or
temporary test sessions in the same task, unless the user explicitly asked to keep them.

# Production, external services, secrets and data

## External services are read-only by default

- Tokens and production access authorize reading, listing, describing and querying only.
- Create, update, delete, apply, restart, scale, deploy, publish, merge and send actions require an
  explicit instruction for that specific write.
- Permission for one write is not permission for the next. The standing exceptions are the pull
  request work set out in "Validate every review finding" and "Keep a pull request current".
- Prepare the exact command or reviewable change before requesting approval.

## Cloud billing decisions always require approval

Never create, resize, reserve or purchase a cloud resource; enable a paid service; change billing;
or apply infrastructure without the user approving the exact resources and expected cost. Planning,
local infrastructure code and read-only inspection are allowed.

## Kubernetes is read-only by default

List contexts with `kubectl config get-contexts`. On every context, do not delete, patch, update,
apply destructively, scale down, undo, drain or cordon. When clusters are GitOps-managed, make the
change in the repository and let the pipeline deploy it. When a direct write is still needed, show
the exact command and impact, then wait for approval. Never pull or add a cluster.

## Confirm data mutations

Never run migrations, schema changes, backfills, bulk updates or deletes without showing the exact
statement or script and receiving approval. This applies to local and staging data as well as
production.

## Protect secrets

Never place keys, tokens, passwords or connection strings in repositories, chat, commit messages or
logs. Refer to environment variable names. If a committed secret is found, report it and stop before
pushing a change that touches it.
