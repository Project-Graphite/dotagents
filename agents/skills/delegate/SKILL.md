---
name: delegate
description: "Work across the agents on this machine (Claude Code, Codex and Antigravity). Hand a job to another agent as a headless session and bring its answer back: a blind second opinion, a back and forth, a review of a plan or a diff, a build you check before it lands, or the full plan, review, build and cold-check loop. Handing work to another model (Codex, Antigravity) or to Claude on the user's main account is recommended on your own judgment; another Claude account is used only when the user explicitly asks for it. Also find, read and continue any agent's past or running session: use it whenever the user refers to work done in another session or agent ('continue what Codex was doing', 'pick up the Antigravity session about X', 'what did Claude do on Y'), says delegate, hand off, offload, second opinion, 'go back and forth with', 'have Codex review this', 'have Gemini build this' or 'council this', or names a target ('ask Codex', 'hand this to Antigravity', 'use my second account for this')."
---

# Work across agents

Every agent on this machine has this skill, so any of them can hand a job to any other and read any
other's sessions. A model from another family was trained differently and misses different things,
which is what makes its answer worth having.

## When to delegate

- **Another model (Codex, Antigravity) or Claude on the `main` account:** recommended, on your own
  judgment, whenever a second opinion, a review not anchored on yours, or an independent piece of
  work that can run in parallel would help. Say in your reply what you handed off and to whom.
- **Claude on any other account:** only when the user explicitly asks for that account. Another
  account may belong to someone else or carry its own limits; never use it on your own initiative.
- **Not for something you can check yourself in a minute.**

## Pick the target

| The user says | `-Agent` | Runs on |
| --- | --- | --- |
| "ask Codex", "hand this to Codex" | `codex` | Codex's usage |
| "ask Antigravity", "ask Gemini" | `antigravity` | Antigravity's usage |
| "ask Claude" | `claude` | Claude Code, `main` account (`~/.claude`) |
| "use <account> for this" | `claude -Account <Name>` | that Claude Code account's usage |

- The agent the user names always wins. If another would suit the job better, say so and still
  call the one named.
- When the user asks to hand off without naming an agent or account, pick Codex, Antigravity or
  Claude on the `main` account yourself; use another account only when the user names it.
- Do not pick yourself: a job for your own agent and account is just work to do here. When the
  user names your own agent, run it and say that a fresh session of the same model shares your
  blind spots: it is a second look, not an outside view.
- One target per job. Call a second only when the user asks ("ask both"); each answers you, never
  the other, and neither is shown the other's answer in the first round.
- A Claude account other than `main` is a folder under `~/.claude-profiles` (see the
  `claude-accounts` skill). The script stops with a clear message when the account is not logged
  in. Report that message; do not fall back to another target.

## Run a job

`Invoke-Agent.ps1`, in this skill's folder, runs one job as a headless session of the target agent
and prints its answer. The target loads the same shared rules and skills, but sees none of this
conversation.

1. Write the brief to a file in your scratch or temp folder, as "Write the brief" below describes.
2. Run it with PowerShell 7, from any shell:

   ```powershell
   pwsh -NoProfile -File "$HOME\.agents\skills\delegate\Invoke-Agent.ps1" -Agent codex -PromptFile "<prompt file>" -WorkingDirectory "<project directory>"
   ```

   What the target may do is set by two switches and held by its own tool, not by the prompt:

   | Switches | The target can | Use it when |
   | --- | --- | --- |
   | none | Read files and the web. It cannot write, and it has no MCP servers or connectors | Opinions, reviews and investigations of code |
   | `-AllowEdits` | Also create and edit files inside the working directory | The user asked the other agent to change or build something |
   | `-OwnSetup` | Work as it does in its own window: shell, MCP servers, connectors, plugins and hooks. It is told to report only, and its file-editing tools stay off | The job cannot be done without a command or a connector: tests, `git`, `gh`, an issue tracker |
   | both | Its own setup, with edits | The user asked for a change that needs commands, such as build and test |

   Limits below says how hard each boundary is for each agent. Pick the switches the job really
   needs before you start, because a target that lacks one comes back with refusals instead of
   work. Say in your reply which you used. An Antigravity job that makes images or has to run
   anything needs `-AllowEdits -OwnSetup`.

   - Add `-Show` when the user wants to watch the job. It opens a terminal window that prints the
     prompt, each tool call and each reply as they happen, and stays open until Enter is pressed.
     The answer still comes back to you as usual.
   - Add `-Model <name>` only when the user asked for a specific model. `agy models` lists
     Antigravity's.
   - Run it in the background when the job will take more than a couple of minutes.
3. The output ends with `[agent=<name> session=<id> model=<model>]`. Claude Code and Antigravity
   report the model that ran; Codex does not, so its line has no model and it ran the one in
   `~/.codex/config.toml` unless you passed `-Model`. To continue the same job, write the follow-up
   to a prompt file and run again with `-ResumeSessionId <id>`, the same target and the same
   switches.
4. A non-zero exit code is a failed job, and the script counts an empty answer as one. It prints
   the target's own error; report that. When the error names a permission the switches did not
   give, run the job again with the switch it needs, if the user's request covers it. Otherwise do not
   retry blindly, switch to another target or split the job to work around it.

## Write the brief

The target knows nothing about this conversation, so the brief is everything it gets:

- what is being asked, close to the user's own words, and what it is for, in two or three lines;
- absolute paths: the folder and the files to start from;
- what is already known, ruled out or settled, so it does not relitigate it;
- the exact scope, and the shape of the answer wanted.

**Keep it blind.** Leave your own answer and your leaning out of a first brief. A model shown a
conclusion tends to agree with it, and then the second opinion is worth little. The exception is a
review of your answer or your plan; say plainly that it is one.

What each target needs from the brief in a default, read-only job:

- **Codex** explores by itself. Its shell can read, so "look at the diff against main" is enough.
- **Claude Code** can search and read files but has no shell. Paste in the diff, the git history
  and any command output it needs.
- **Antigravity** can open any file by path but cannot list or search folders. Give the full path
  of every file to read, and paste in anything a command would produce: the diff, a folder
  listing, test output.

## Check and report

1. Do your own take while the job runs, and finish it before you read the answer, so yours is not
   shaped by theirs. Do not edit files a reviewer is reading.
2. The answer is a report to verify, not established fact. Check every claim that can be checked,
   such as a named bug, a file and line, a flag or a number, against the real files or by running
   it. Models state guesses in the same confident voice as findings.
3. Relay it under `### Response from <target>`:
   - one line: who was asked, the model from the output's last line, and the switches used;
   - where you agree, and where you differ with each position in a sentence;
   - what you checked: for each claim, whether it held, was wrong or could not be checked;
   - what you recommend.
4. Facts are settled against the files, never by counting votes. Taste and scope go to the user.
5. Delete the prompt file when the job is done.

## Past one question

[levels.md](levels.md), in this skill's folder, covers everything beyond a single job. Read it
before going past one. Start at the lowest level that does the job.

| Level | The user says | What happens |
| --- | --- | --- |
| Ask | "ask Codex", "get a second opinion" | One blind job, compared with your own take. This file covers it |
| Back and forth | "push back on that", "go back and forth until you agree" | More rounds in the same session, to a cap |
| Review | "have Codex tear this apart", "review this before we build" | Rounds that end in a verdict line, to a cap |
| Hand-off | "have Codex build this", "have Gemini do one too" | The other agent builds in a folder of its own and you check it before it lands |
| Loop | "council this", "plan, review and build this with Codex" | Plan, review by another model, build, and a cold check by a model that did not build |

## Continue another session

`Get-AgentSession.ps1`, in this skill's folder, reads the transcripts every agent saves: Claude
Code on all accounts, Codex, the Antigravity app and the Antigravity CLI. Use it whenever the user
refers to work from another session; this needs no explicit request.

1. Find the session. It lists sessions newest first, each with time, agent, id, working directory
   and title:

   ```powershell
   pwsh -NoProfile -File "$HOME\.agents\skills\delegate\Get-AgentSession.ps1" -Search "<words from the title, first request or path>"
   ```

   Add `-Agent claude|codex|antigravity` to narrow it and `-Limit <n>` to show more than 15.
2. Read it with `-Id <id or the start of one>`. It prints the user's requests, the agent's replies
   and one line per tool call, with the transcript path, the working directory and the command that
   resumes it in its own agent. Long messages are cut; read the transcript file when you need the
   full text of one.
3. Carry on the work in your own session. The transcript is a snapshot and the session may still be
   running, so re-read the files and state it touched before acting on what it says.

To continue a session inside its own agent instead, run a job with `-ResumeSessionId <id>` for that
agent, setting `-WorkingDirectory` to the session's working directory, or give the user the printed
resume command.

## Limits

Checked with real jobs on Windows on 2026-12-21: Claude Code 2.1.346, Codex 0.179.0 and Antigravity
1.6.1. Check them again after an agent update before relying on a boundary.

| | Default | `-AllowEdits` | `-OwnSetup` |
| --- | --- | --- | --- |
| **Claude Code** | Only Read, Glob, Grep, WebSearch and WebFetch exist. No shell and no MCP tools. It reads any file | Edit and Write are added and allowed only inside the working directory. No shell, so it cannot build or test | Shell and every MCP tool. Its shell can write, so read-only then rests on the instruction, and with `-AllowEdits` the working directory is where it works, not a wall |
| **Codex** | Read-only sandbox: its shell can read any file (`git log`, searches) and cannot write. Apps, plugins, hooks, saved command rules and every MCP server are off | Its shell and file tools write only in the working directory and the temp folder, so it can build and test there | The user's Codex config: MCP servers, plugins and hooks on. The sandbox still holds its shell; a connector acts wherever it acts |
| **Antigravity** | Opens any file by path and searches the web. Writes, commands, image generation and MCP tool calls are refused, so it cannot list or search folders | Its file tools write inside the working directory, and it was also let into the temp folder. It can generate images, but they land in its own folder under `~/.gemini` and it has no command to move them; the answer gives the path | Shell and MCP tools allowed, and with `-AllowEdits` its file tools write anywhere. Its shell can write, so read-only then rests on the instruction |

- A delegated job cannot delegate again; the script refuses, so jobs cannot loop between agents.
- The user's own Claude Code hooks still run in every Claude job. They are the user's scripts, not
  something the target controls.
- An Antigravity job ends with no answer when a call needs a permission nobody can grant. The
  script therefore gives or refuses each permission outright, tells the target what it has, and
  reports such an ending as a failed job that names the permission.
- No job commits, pushes, posts, sends or deletes unless the user asked for exactly that. Those
  stay with you and with what the user authorized.
- Codex is the target for a build that has to compile or run tests inside a boundary. Claude Code
  and Antigravity write files only unless `-OwnSetup` is added.
- Antigravity's answer names anything it was refused. Its transcripts do not record a working
  directory, and only CLI sessions resume with `-ResumeSessionId`; app sessions are reopened from
  the Antigravity app.
- Transcript formats are each agent's own and undocumented; when an agent update changes one,
  `Get-AgentSession.ps1` needs the matching change.
- Every job spends the target's usage.

## Credit

The tool-enforced limits, the levels and the review discipline are adapted from
[Council](https://github.com/chaseai-yt/council) by Chase AI (MIT licence).
