# Antigravity setup

Start Antigravity once to create `~/.gemini`. Run `sync.ps1 -LinkOnly` to create both links.

- `~/.gemini/AGENTS.md` is a hard link to `~/.agents/AGENTS.md`.
- `~/.gemini/config/skills` is a junction to `~/.agents/skills`.

Like Codex, it reads `AGENTS.md` and `.agents/skills` only up to a repository's root; the global
rules tell it to read the workspace root's as well.

- Merge `hooks.example.json` into `~/.gemini/config/hooks.json`. Its session-start hook repairs
  the pointers, pushes the memory and prints `{}`, the empty answer Antigravity expects from a hook.
  The sync mirrors your `hooks.json` to `antigravity/hooks.json`.
- The `delegate` skill runs headless jobs through the `agy` CLI. A headless session cannot ask for
  permission, so each job allows or refuses every permission up front. It reads any file, and it runs
  shell commands only with `-OwnSetup`.
