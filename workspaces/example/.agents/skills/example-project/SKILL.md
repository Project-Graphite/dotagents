---
name: example-project
description: "Saved commands for <project> - start it locally, run one spec file, check the database schema. Use when building, running or testing <project>."
---

# example-project

A saved-commands skill: one topic, each command with one line saying what it does. Agents add to it
when a command proves worth repeating, so the next session does not rediscover it.

`npm run dev` — start the app and the API on http://localhost:3000.

`npx vitest run <path to spec file>` — run one spec file; never the whole suite.

`npx prisma migrate status` — show whether the local database matches the schema. Read-only.
