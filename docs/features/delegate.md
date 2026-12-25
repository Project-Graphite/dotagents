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

`Invoke-Agent.ps1` sends a prompt file to the target and prints the answer, ending with `[agent=<name> session=<id> model=<model>]`. Codex reports no model, so its line has none.

| Behaviour | Detail |
| :--- | :--- |
| Read-only by default | The prompt tells the target to report only, and its file-editing tools cannot write. `-AllowEdits` permits edits. |
| Own setup | `-OwnSetup` gives the target its shell, MCP servers, connectors, plugins and hooks. |
| Context | The target loads the same shared rules and skills and sees none of the calling conversation. The prompt file carries all context. |
| No nesting | A job sets `AGENT_DELEGATED_JOB`. A script that finds it set stops with an error. |
| Follow-up | `-ResumeSessionId <id>` with the same target continues a session. |
| Progress window | `-Show` opens a terminal that prints the prompt, tool calls and replies, and stays open until Enter is pressed. |
| Exit code | 1 when the job failed. An empty answer counts as a failure, and the target's own error is printed. |

What each target can do, by switch:

| | Default | `-AllowEdits` | `-OwnSetup` |
| --- | --- | --- | --- |
| **Claude Code** | Only Read, Glob, Grep, WebSearch and WebFetch exist. No shell and no MCP tools. It reads any file | Edit and Write are added and allowed only inside the working directory. No shell, so it cannot build or test | Shell and every MCP tool. Its shell can write, so read-only then rests on the instruction, and with `-AllowEdits` the working directory is where it works, not a wall |
| **Codex** | Read-only sandbox: its shell can read any file (`git log`, searches) and cannot write. Apps, plugins, hooks, saved command rules and every MCP server are off | Its shell and file tools write only in the working directory and the temp folder, so it can build and test there | The user's Codex config: MCP servers, plugins and hooks on. The sandbox still holds its shell; a connector acts wherever it acts |
| **Antigravity** | Opens any file by path and searches the web. Writes, commands, image generation and MCP tool calls are refused, so it cannot list or search folders | Its file tools can write in the working directory and the temp folder. It can generate images, which land in its own folder under `~/.gemini`. No commands | Shell and MCP tools allowed, and with `-AllowEdits` its file tools write anywhere. Its shell can write, so read-only then rests on the instruction |

### Limits

- A headless Antigravity session cannot ask for permission, so it refuses what the switches do not allow. The answer names every refused action. A refusal can also end the job without an answer, which the script reports as a failed job that names the permission.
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
