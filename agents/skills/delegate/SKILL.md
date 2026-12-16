---
name: delegate
description: "Work across the agents on this machine (Claude Code, Codex and Antigravity). Hand a job to another agent as a headless session and bring its answer back. Handing work to another model (Codex, Antigravity) or to Claude on the user's main account is recommended on your own judgment; another Claude account is used only when the user explicitly asks for it. Also find, read and continue any agent's past or running session: use it whenever the user refers to work done in another session or agent ('continue what Codex was doing', 'pick up the Antigravity session about X', 'what did Claude do on Y'), says delegate, hand off or offload, or names a target ('ask Codex', 'hand this to Antigravity', 'use my second account for this')."
---

# Work across agents

Every agent on this machine has this skill, so any of them can hand a job to any other and read any
other's sessions.

## When to delegate

- **Another model (Codex, Antigravity) or Claude on the `main` account:** recommended, on your own
  judgment, whenever a second opinion, a review not anchored on yours, or an independent piece of
  work that can run in parallel would help. Say in your reply what you handed off and to whom.
- **Claude on any other account:** only when the user explicitly asks for that account. Another
  account may belong to someone else or carry its own limits; never use it on your own initiative.

## Pick the target

| The user says | `-Agent` | Runs on |
| --- | --- | --- |
| "ask Codex", "hand this to Codex" | `codex` | Codex's usage |
| "ask Antigravity", "ask Gemini" | `antigravity` | Antigravity's usage |
| "ask Claude" | `claude` | Claude Code, `main` account (`~/.claude`) |
| "use <account> for this" | `claude -Account <Name>` | that Claude Code account's usage |

- When the user asks to hand off without naming an agent or account, pick Codex, Antigravity or
  Claude on the `main` account yourself; use another account only when the user names it.
- Do not pick yourself: a job for your own agent and account is just work to do here.
- A Claude account other than `main` is a folder under `~/.claude-profiles` (see the
  `claude-accounts` skill). The script stops with a clear message when the account is not logged
  in. Report that message; do not fall back to another target.

## Run a job

`Invoke-Agent.ps1`, in this skill's folder, runs one job as a headless session of the target agent
and prints its answer. The target loads the same shared rules and skills, but sees none of this
conversation.

1. Write a self-contained prompt to a file in your scratch or temp folder. Include the goal,
   absolute paths, what is already known or ruled out, the exact scope and the shape of the answer
   wanted.
2. Run it with PowerShell 7, from any shell:

   ```powershell
   pwsh -NoProfile -File "$HOME\.agents\skills\delegate\Invoke-Agent.ps1" -Agent codex -PromptFile "<prompt file>" -WorkingDirectory "<project directory>"
   ```

   - Read-only is the default: the target is told to report only, and its writing is limited as
     Limits below describes for each agent. Add `-AllowEdits` only when the user asked the other
     agent to change files.
   - Add `-Show` when the user wants to watch the job. It opens a terminal window that prints the
     prompt, each tool call and each reply as they happen, and stays open until Enter is pressed.
     The answer still comes back to you as usual.
   - Add `-Model <name>` only when the user asked for a specific model. `agy models` lists
     Antigravity's.
   - Run it in the background when the job will take more than a couple of minutes.
3. The output ends with `[agent=<name> session=<id>]`. To continue the same job, write the
   follow-up to a prompt file and run again with `-ResumeSessionId <id>` and the same target.
4. Relay the result under `### Response from <target>`. Treat it as a report to verify, not as
   established fact: check any claim you will act on. Delete the prompt file when the job is done.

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

- A delegated job cannot delegate again; the script refuses, so jobs cannot loop between agents.
- **Claude Code:** read-only disables its file-editing tools; it can still run shell commands, so
  the report-only instruction is what keeps it from writing.
- **Codex:** read-only runs in its read-only sandbox; `-AllowEdits` lets it write inside the
  working directory only.
- **Antigravity:** a headless session cannot ask for permission, so it refuses shell commands. It
  can read and search files inside its working directory, and edit them with `-AllowEdits`. The
  answer names anything it refused. Its prompt is limited to 30,000 characters, so point to files
  for long material. Its transcripts do not record a working directory, and only CLI sessions
  resume with `-ResumeSessionId`; app sessions are reopened from the Antigravity app.
- Transcript formats are each agent's own and undocumented; when an agent update changes one,
  `Get-AgentSession.ps1` needs the matching change.
- Every job spends the target's usage. Do not split a job into several hand-offs to work around
  one that failed; report the failure.
