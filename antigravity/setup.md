# Antigravity setup

Antigravity loads global rules through `~/.gemini/AGENTS.md`, a hard link to `~/.agents/AGENTS.md`,
and global skills through `~/.gemini/config/skills`, a junction to `~/.agents/skills`.
`sync.ps1 -LinkOnly` creates both once `~/.gemini` exists, so start Antigravity once before the
first sync.

Like Codex, it reads `AGENTS.md` and `.agents/skills` only up to a repository's root; the global
rules tell it to read the workspace root's as well.

- Merge `hooks.example.json` into `~/.gemini/config/hooks.json`. Its session-start hook repairs
  the pointers, pushes the memory and prints `{}`, the empty answer Antigravity expects from a hook.
  The sync mirrors your `hooks.json` to `antigravity/hooks.json`.
- The `delegate` skill runs headless jobs through the `agy` CLI. A headless session cannot ask for
  permission, so each job allows or refuses every permission up front. It reads any file, and it runs
  shell commands only with `-OwnSetup`.
