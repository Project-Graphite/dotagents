---
name: typescript
description: "Saved tsc command for a one-off dead-code sweep that reports unused locals, imports and parameters. Use when hunting unused TypeScript code."
---

# typescript

`npx tsc --noEmit -p tsconfig.json --noUnusedLocals --noUnusedParameters` — one-off dead-code sweep for projects
whose tsconfig leaves those checks off; reports unused locals, imports and parameters without changing config.
