---
name: git
description: "Saved Git and GitHub CLI commands - read the stored token without the PowerShell BOM pitfall, pull every repo in a folder in parallel. Use for Git or GitHub tasks beyond the basics."
---

# Git & GitHub

Read the GitHub token Git has stored, from PowerShell 5.1. Piping a PowerShell string into `git` adds a UTF-8 BOM on code page 65001 and breaks it.

```powershell
cmd /d /c 'echo url=https://github.com| git credential fill'
```

Pull every repo under a folder in parallel: finds each subfolder containing a `.git`, prints output
grouped per repo, and marks failures in red.

```powershell
$root = '<folder>'; $t = "$env:TEMP\pullall"; New-Item -ItemType Directory -Force $t | Out-Null
$repos = Get-ChildItem $root -Directory | Where-Object { Test-Path "$($_.FullName)\.git" }
$procs = $repos | ForEach-Object { Start-Process git -ArgumentList "-C","$($_.FullName)","pull" -NoNewWindow -PassThru -RedirectStandardOutput "$t\$($_.Name).out" -RedirectStandardError "$t\$($_.Name).err" }
$procs | Wait-Process
for ($i = 0; $i -lt $repos.Count; $i++) {
  $c = if ($procs[$i].ExitCode -eq 0) { "Cyan" } else { "Red" }
  Write-Host "== $($repos[$i].Name)" -ForegroundColor $c
  Get-Content "$t\$($repos[$i].Name).out", "$t\$($repos[$i].Name).err"
}
```
