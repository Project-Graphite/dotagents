# Workspace rules

These rules add to `~/.agents/AGENTS.md` for every repository in this workspace. Keep only what is
true for this workspace and not already in the global rules.

## Change shared contracts with their consumers

The repositories here call each other. When you change a shared contract (a DTO, endpoint, payload
shape, event name or schema), update every consumer in this workspace in the same change, and name
the call sites in repositories outside it that would break.

## Repositories

| Repository | What it is | Build and test |
| --- | --- | --- |
| `<repo>` | `<one line>` | see the `example-project` skill |
