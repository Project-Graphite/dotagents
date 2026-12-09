# Delegation

The `delegate` skill lets any agent run a job on another agent as a headless session, and read the saved sessions of every agent.

## Targets

| `-Agent` | Runs on |
| :--- | :--- |
| `codex` | Codex |
| `antigravity` | Antigravity, through the `agy` CLI |
| `claude` | Claude Code on the `main` account, or on the account given with `-Account` |

An agent does not delegate to itself. A Claude account other than `main` is used only when the user asks for it.

## Jobs

`Invoke-Agent.ps1` sends a prompt file to the target and prints the answer, ending with `[agent=<name> session=<id>]`.

| Behaviour | Detail |
| :--- | :--- |
| Read-only by default | The prompt tells the target to report only, and writing is blocked. `-AllowEdits` permits edits. |
| Context | The target loads the same shared rules and skills and sees none of the calling conversation. The prompt file carries all context. |
| No nesting | A job sets `AGENT_DELEGATED_JOB`. A script that finds it set stops with an error. |
| Follow-up | `-ResumeSessionId <id>` with the same target continues a session. |
| Progress window | `-Show` opens a terminal that prints the prompt, tool calls and replies, and stays open until Enter is pressed. |
| Exit code | 1 when the job failed. |

How read-only is enforced for each target:

| Target | Read-only | With `-AllowEdits` |
| :--- | :--- | :--- |
| Claude Code | `Edit`, `Write` and `NotebookEdit` are disallowed. | Tools are not restricted. |
| Codex | `sandbox_mode=read-only`. | `sandbox_mode=workspace-write`, which writes inside the working directory only. |
| Antigravity | `--mode plan`. | `--mode accept-edits`. |

### Limits

- A headless Antigravity session cannot ask for permission, so it refuses shell commands. It reads and searches files inside its working directory. The answer names every refused action.
- The Antigravity prompt is limited to 30,000 characters because it is passed on the command line. Longer material goes in files that the prompt names.
- Only Antigravity CLI sessions resume with `-ResumeSessionId`. Antigravity app sessions are reopened in the app. Its transcripts do not record a working directory.
- A job spends the target's usage.
- A Claude account that is not logged in stops the job with a message that names `claude-as <Name>` and `/login`.

## Reading sessions

`Get-AgentSession.ps1` reads the transcripts that Claude Code (all accounts), Codex, the Antigravity app and the Antigravity CLI save.

| Use | Output |
| :--- | :--- |
| List or search | Sessions newest first, with time, agent, id, working directory and title. `-Limit` defaults to 15. |
| `-Id` | The user's requests, the agent's replies and one line per tool call, with the transcript path, the working directory and the command that resumes the session in its own agent. Long messages are cut. |

Transcript formats are each agent's own and undocumented. An agent update can require a matching change to `Get-AgentSession.ps1`.

![Any agent session writes a prompt file and runs Invoke-Agent.ps1, which starts Codex, Antigravity or Claude Code headless, read-only unless -AllowEdits, and returns the answer with a session id. Get-AgentSession.ps1 lists and reads every agent's transcripts.](../images/delegate.png)

Parameters are in [Skill scripts](../reference/skill-scripts.md).
