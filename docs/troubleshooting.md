# Troubleshooting

This page lists the failures that dotagents scripts report, with the cause and the resolution of each.

## Sync

| Symptom | Cause | Resolution |
| :--- | :--- | :--- |
| `<link> is not a junction to <target>; move what it holds into <target>, remove it and sync again` | `~/.claude/skills`, `~/.gemini/config/skills` or `<Root>\.claude\skills` exists as a real folder or points elsewhere. | Move the contents into the target, remove the folder, and run `sync.ps1 -LinkOnly`. |
| `Source root <path> does not exist; syncing would delete its mirror` | `~/.agents` or a workspace `Root` in `dotagents.config.psd1` does not exist. | Correct the `Root`, or restore the folder with `sync.ps1 -Restore`. |
| `Local and remote changes conflict in the repo` | The stash of local changes did not apply over the received commits. | Resolve the conflicts in `~/dotagents`, then run `sync.ps1 -Restore` to write the result to the real locations. |
| `The repo has commits that origin does not; nothing was written back` | The repository has commits that are not on origin, so the fast-forward merge failed. | Push or reconcile the commits with Git, then sync again. |
| `git commit failed; nothing was pushed` | `-Publish` found nothing to commit, or the commit was rejected. | Check `git -C "$HOME\dotagents" status --short` and the hooks. |
| `... The memory was not pushed` at session start | GitHub could not be reached, origin has newer commits, or other commits wait to be pushed. | Run `sync.ps1` to receive newer commits, or push the waiting ones. The next session start pushes the memory. |
| Codex cannot save to the memory | Its sandbox blocks writes outside the working directory. | Merge `sandbox_workspace_write.writable_roots` from `codex/config.example.toml` into `~/.codex/config.toml`. |
| `robocopy failed with status <n> for <path>` | `robocopy` returned 8 or higher. | Check the path for a lock, permissions and free space. |
| An agent runs with no rules after editing `AGENTS.md` | The tool replaced the hard link instead of writing into it. | Run `sync.ps1 -LinkOnly`. The session-start hooks run it automatically. |
| No `Linked` line for an agent | The agent home (`~/.claude`, `~/.codex`, `~/.gemini`) does not exist. | Start the agent once, then sync again. |

## Delegation

| Symptom | Cause | Resolution |
| :--- | :--- | :--- |
| `This session is itself a delegated job, and a delegated job cannot delegate again` | `AGENT_DELEGATED_JOB` is set. | Do the work in the delegated session. |
| `The <Account> account is not logged in. Run 'claude-as <Account>' and /login once.` | The profile has no `.credentials.json`. | Run the command and log in. |
| `No Claude account profile at <path>` | No folder with that name under `~/.claude-profiles`. | Create the folder and run `Sync-ClaudeAccounts.ps1`. |
| `The Codex CLI is neither on the PATH nor in the VS Code extension folder` | `codex` is not found. | Install Codex, or put it on the `PATH`. |
| Antigravity ends without an answer, or its answer lists refused actions | A call needed a permission the switches do not give, and a headless session cannot ask for it. | Run the job again with `-AllowEdits` or `-OwnSetup`, or do that step in the calling session. |

## Claude accounts

| Symptom | Cause | Resolution |
| :--- | :--- | :--- |
| `claudeCode.environmentVariables is missing from <path>` | `cc-switch` found no such key in VS Code's user `settings.json`. | Add `"claudeCode.environmentVariables": []`. |
| An account fails at startup | The shared `"model"` in `~/.claude\settings.json` is not available to that account. | Set a model that every account may use. |
| `still separate (in use, retried next session)` | A profile folder could not be renamed because it is in use. | Close the sessions that use it. The next session retries. |
| An account has old settings | A tool replaced a hard-linked file. | Run `Sync-ClaudeAccounts.ps1`. |

## Backup

| Symptom | Cause | Resolution |
| :--- | :--- | :--- |
| `<repo> is public; release files on it can be downloaded by anyone, so back up only to a private repo` | The `origin` of `~/dotagents` is not private. | Use a private repository. |
| `gh could not read the origin of <path>` | `gh` is not signed in or cannot see the repository. | Run `gh auth status`. |
| `The name <name> already holds a backup of <path>` | Two folders share a derived name. | Pass `-Name`. |
| `<name> is 2 GB or more zipped` | The zip exceeds GitHub's limit for a release file. | Back up subfolders separately. |
