#requires -Version 7
param(
    [Parameter(Mandatory)][ValidateSet('claude', 'codex', 'antigravity')][string]$Agent,
    [Parameter(Mandatory)][string]$PromptFile,
    [string]$WorkingDirectory = (Get-Location).Path,
    [string]$Account = 'main',
    [switch]$AllowEdits,
    [switch]$OwnSetup,
    [switch]$Show,
    [string]$Model,
    [string]$ResumeSessionId
)

$ErrorActionPreference = 'Stop'

if ($env:AGENT_DELEGATED_JOB) {
    throw 'This session is itself a delegated job, and a delegated job cannot delegate again'
}

$folder = (Resolve-Path -LiteralPath $WorkingDirectory).Path -replace '\\', '/'

$prompt = "This is a job delegated by another agent session on the user's machine. Do not delegate it further."
if (-not $AllowEdits) {
    $prompt += ' It is read-only: do not create, modify or delete files or any external state. Report findings only.'
}
$prompt += ' Mark what you verified against what you are assuming, and name anything you were refused or could not do.'
if ($Agent -eq 'antigravity') {
    $prompt += ' A tool call that needs a permission this job does not give ends the job with no answer, so do not attempt one; say what you could not do instead. This job gives you: reading any file, web search and page reads'
    if ($AllowEdits) { $prompt += $OwnSetup ? ', creating and editing files, generating images' : ", creating and editing files inside $folder only, generating images" }
    if ($OwnSetup) { $prompt += ', shell commands, MCP tools' }
    $prompt += '.'
}
$prompt += "`n`n" + (Get-Content -LiteralPath $PromptFile -Raw -Encoding UTF8)

$finished = "delegated-job-finished-$PID"
if ($Show) {
    $progressLog = (New-TemporaryFile).FullName
    $viewer = @"
`$Host.UI.RawUI.WindowTitle = 'Delegated job: $Agent'
:tail do { Get-Content -LiteralPath '$progressLog' -Wait -Encoding utf8 | ForEach-Object { if (`$_ -eq '$finished') { break tail }; `$_ } } while (`$false)
Remove-Item -LiteralPath '$progressLog'
Read-Host 'Finished. Press Enter to close'
"@
    Start-Process pwsh -ArgumentList '-NoProfile', '-EncodedCommand', ([Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($viewer)))
}

function Show-Progress {
    param([string]$Text)

    if ($Show -and $Text) {
        Add-Content -LiteralPath $progressLog -Value $Text -Encoding utf8
    }
}

function Show-ToolCall {
    param($Name, $Parameters)

    $detail = ConvertTo-Json $Parameters -Compress -Depth 4
    Show-Progress "> $Name $($detail.Substring(0, [Math]::Min(200, $detail.Length)))"
}

Show-Progress "Delegated to $Agent in $WorkingDirectory`n`n$prompt`n`n----------"

$OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$env:AGENT_DELEGATED_JOB = '1'
$env:BEACON_UNATTENDED = '1'
$jobFolder = (New-Item -ItemType Directory -Force -Path (Join-Path ([IO.Path]::GetTempPath()) "delegated-job-$PID")).FullName
$errorLog = Join-Path $jobFolder 'stderr.log'
Push-Location -LiteralPath $WorkingDirectory
try {
    switch ($Agent) {
        'claude' {
            . (Join-Path $HOME '.claude\scripts\claude-accounts.ps1')
            $configDirectory = Resolve-ClaudeAccountDirectory $Account
            if ($configDirectory -and -not (Test-Path -LiteralPath (Join-Path $configDirectory '.credentials.json'))) {
                throw "The $Account account is not logged in. Run 'claude-as $Account' and /login once."
            }

            $arguments = @('-p', '--output-format', 'stream-json', '--verbose')
            if ($OwnSetup) {
                if (-not $AllowEdits) { $arguments += '--disallowedTools', 'Edit,Write,NotebookEdit' }
            }
            else {
                $tools = @('Read', 'Glob', 'Grep', 'WebSearch', 'WebFetch')
                $arguments += '--strict-mcp-config', '--permission-mode', 'dontAsk', '--allowedTools'
                $arguments += $tools
                if ($AllowEdits) {
                    $tools += 'Edit', 'Write'
                    $editable = ($folder -replace '^(\w):', { "//$($_.Groups[1].Value.ToLower())" }) + '/**'
                    $arguments += "Edit($editable)", "Write($editable)"
                }
                $arguments += '--tools', ($tools -join ',')
            }
            if ($Model) { $arguments += '--model', $Model }
            if ($ResumeSessionId) { $arguments += '--resume', $ResumeSessionId }

            $response = Use-ClaudeAccount $Account {
                $prompt | claude @arguments 2>$errorLog | ForEach-Object {
                    $entry = ConvertFrom-Json $_
                    if ($entry.type -eq 'result') {
                        $entry
                    }
                    elseif ($entry.type -eq 'assistant') {
                        foreach ($block in $entry.message.content) {
                            if ($block.type -eq 'text') { Show-Progress $block.text }
                            elseif ($block.type -eq 'tool_use') { Show-ToolCall $block.name $block.input }
                        }
                    }
                }
            }
            $result = $response.result
            $session = "$($response.session_id) account=$Account"
            $ranModel = $response.modelUsage.PSObject.Properties.Name -join ','
            $failed = -not $response -or $response.is_error
        }
        'codex' {
            $codex = (Get-Command codex -ErrorAction SilentlyContinue).Source
            if (-not $codex) {
                $codex = Get-ChildItem "$HOME\.vscode\extensions\openai.chatgpt-*\bin\windows-x86_64\codex.exe" |
                    Sort-Object LastWriteTime | Select-Object -Last 1 -ExpandProperty FullName
            }
            if (-not $codex) {
                throw 'The Codex CLI is neither on the PATH nor in the VS Code extension folder'
            }

            $lastMessage = (New-Item -Path (Join-Path $jobFolder 'answer.md')).FullName
            $arguments = @('exec')
            if ($ResumeSessionId) { $arguments += 'resume', $ResumeSessionId }
            $arguments += '--json', '--skip-git-repo-check', '-o', $lastMessage
            $arguments += '-c', "sandbox_mode=$($AllowEdits ? 'workspace-write' : 'read-only')"
            if (-not $OwnSetup) {
                $servers = & $codex mcp list --json | ConvertFrom-Json
                if ($LASTEXITCODE -ne 0) {
                    throw 'Codex could not list its MCP servers, so they cannot be switched off for this job'
                }
                $arguments += '--ignore-rules'
                foreach ($feature in 'apps', 'plugins', 'hooks', 'multi_agent', 'computer_use', 'browser_use') {
                    $arguments += '--disable', $feature
                }
                foreach ($server in $servers | Where-Object enabled) {
                    $arguments += '-c', "mcp_servers.$($server.name).enabled=false"
                }
            }
            if ($Model) { $arguments += '-m', $Model }

            $prompt | & $codex @arguments - 2>$errorLog | ForEach-Object {
                $entry = ConvertFrom-Json $_
                if ($entry.type -eq 'thread.started') {
                    $session = $entry.thread_id
                }
                elseif ($entry.type -eq 'turn.failed') {
                    $turnError = $entry.error.message
                }
                elseif ($entry.type -eq 'item.completed') {
                    switch ($entry.item.type) {
                        'agent_message' { Show-Progress $entry.item.text }
                        'reasoning' { Show-Progress "(thinking) $($entry.item.text)" }
                        'command_execution' { Show-Progress "> $($entry.item.command)" }
                        default { Show-Progress "> $($entry.item.type)" }
                    }
                }
            }
            $failed = $LASTEXITCODE -ne 0
            $result = (Get-Content -LiteralPath $lastMessage -Raw) + $turnError
        }
        'antigravity' {
            $allow = @('read_file(*)', 'read_url(*)', 'invoke_subagent')
            $deny = @()
            if ($AllowEdits) { $allow += ($OwnSetup ? 'write_file(*)' : "write_file($folder)"), 'generate_image' }
            else { $deny += 'write_file(*)', 'generate_image' }
            $gated = 'command(*)', 'mcp(*)', 'execute_url(*)', 'download_url(*)'
            if ($OwnSetup) { $allow += $gated } else { $deny += $gated }
            $settings = Join-Path $jobFolder 'settings.json'
            ConvertTo-Json @{ permissions = @{ allow = $allow; deny = $deny } } | Set-Content -LiteralPath $settings -Encoding utf8

            $task = $prompt
            if ($task.Length -gt 30000) {
                $brief = Join-Path $jobFolder 'brief.md'
                Set-Content -LiteralPath $brief -Value $prompt -Encoding utf8
                $task = "The brief for this job is too long for the command line. Read all of it at $($brief -replace '\\', '/') and follow it. It begins:`n`n" + $prompt.Substring(0, 4000)
            }
            $arguments = @("--print=$task", '--output-format', 'stream-json', '--mode', 'accept-edits', '--settings', $settings)
            if ($Model) { $arguments += '--model', $Model }
            if ($ResumeSessionId) { $arguments += '--conversation', $ResumeSessionId }

            $agy = (Get-Command agy -ErrorAction SilentlyContinue).Source ?? (Join-Path $HOME '.gemini\bin\agy.exe')
            & $agy @arguments 2>$errorLog | ForEach-Object {
                $entry = ConvertFrom-Json $_
                $step = $entry.step_update
                if ($entry.event -eq 'init') {
                    $ranModel = $entry.init.model
                }
                elseif ($entry.event -eq 'result') {
                    $response = $entry.result
                }
                elseif ($step.step_type -eq 'tool' -and $step.state -eq 'ACTIVE') {
                    Show-ToolCall $step.tool_name $step.tool_info.parameters
                }
                elseif ($step.step_type -eq 'agent_response') {
                    $spoken += $step.text_delta
                    if ($step.state -eq 'DONE') {
                        Show-Progress $spoken
                        $spoken = ''
                    }
                }
            }
            $result = $response.response
            $failed = $response.status -ne 'SUCCESS'
            $refused = ($response.denied_actions.action | Select-Object -Unique) -join ', '
            if ($refused -and "$result".Trim()) {
                $result += "`n`nRefused because this job's switches do not give that permission: $refused"
            }
            elseif ($refused) {
                $result = "Antigravity ended the job without an answer, because a call needed a permission this job's switches do not give: $refused. Add -AllowEdits or -OwnSetup if the job needs it."
                $failed = $true
            }
            $session = $response.conversation_id
        }
    }
    if (-not "$result".Trim()) {
        $result = "The $Agent job returned no answer."
        $failed = $true
    }
    if ($failed -and (Test-Path -LiteralPath $errorLog)) {
        $result += "`n`n" + (Get-Content -LiteralPath $errorLog -Tail 15 | Out-String)
    }
    $trailer = "[agent=$Agent session=$session$($ranModel ? " model=$ranModel" : '')]"
    Show-Progress "----------`n$trailer"
}
finally {
    Pop-Location
    Remove-Item -LiteralPath $jobFolder -Recurse -Force
    $env:AGENT_DELEGATED_JOB = $null
    $env:BEACON_UNATTENDED = $null
    Show-Progress $finished
}

$result
"`n$trailer"
if ($failed) { exit 1 }
