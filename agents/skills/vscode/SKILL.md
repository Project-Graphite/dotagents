---
name: vscode
description: "Saved VS Code CLI commands - process tree with CPU and memory, list and uninstall extensions, find when an extension activated. Use when diagnosing VS Code or its extensions."
---

# VS Code

`code --status` — process tree of the running VS Code with CPU % and memory per process (extension host, language servers, Claude Code sessions and their MCP children).

`code --list-extensions --show-versions` — list installed extensions.

`code --uninstall-extension <publisher.id>` — uninstall an extension; disabling has no persistent CLI (`--disable-extension` lasts one launch only), so disable from the Extensions view.

`Get-ChildItem "$env:APPDATA\Code\logs" -Recurse -Filter 'exthost*.log' | Select-String '_doActivateExtension <publisher.id>'` — when and by which activation event an extension started (logs keep only the last few days).
