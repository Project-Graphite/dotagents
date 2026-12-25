# Codex setup

Codex loads global rules through `~/.codex/AGENTS.md`, a hard link to `~/.agents/AGENTS.md`, and
discovers global skills directly in `~/.agents/skills`. `sync.ps1 -LinkOnly` creates the link.

Within a Git repository, Codex discovers project guidance and skills only up to the Git root. The
global rules and `developer_instructions` in the config template direct it to also read the
workspace root's `AGENTS.md` and look in the workspace root's `.agents/skills`.

- Merge `config.example.toml` into your local `~/.codex/config.toml`, replacing `<you>` with your
  Windows user folder name. Keep `config.toml` itself out of the repo: it holds MCP credentials.
  `project_doc_fallback_filenames` lets Codex read a repository's `CLAUDE.md` when it has no
  `AGENTS.md`.
- `[sandbox_workspace_write]` lets Codex write to `~/.agents/memory`, which its sandbox blocks
  otherwise. Nothing else in the hub becomes writable.
- Merge `hooks.example.json` into your local `~/.codex/hooks.json`. Its session-start hook repairs
  the pointers and pushes the memory. Review and trust the hook in Codex (`/hooks`) so it can run;
  Codex asks again whenever the hook changes.
- Put Codex-only helper scripts in `~/.codex/scripts`; the sync mirrors that folder to `codex/scripts`.
- If a synced skill shares a name with another installed skill, disable the duplicate by its
  absolute `SKILL.md` path in the local `[[skills.config]]` settings.
