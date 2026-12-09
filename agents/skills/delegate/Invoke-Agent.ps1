#requires -Version 7
param(
    [Parameter(Mandatory)][ValidateSet('claude', 'codex', 'antigravity')][string]$Agent,
    [Parameter(Mandatory)][string]$PromptFile,
    [string]$WorkingDirectory = (Get-Location).Path,
    [string]$Account = 'main',
    [switch]$AllowEdits,
    [switch]$Show,
    [string]$Model,
    [string]$ResumeSessionId
)

$ErrorActionPreference = 'Stop'

if ($env:AGENT_DELEGATED_JOB) {
    throw 'This session is itself a delegated job, and a delegated job cannot delegate again'
}

$prompt = "This is a job delegated by another agent session on the user's machine. Do not delegate it further."
if (-not $AllowEdits) {
    $prompt += ' It is read-only: do not create, modify or delete files or any external state. Report findings only.'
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
            if (-not $AllowEdits) { $arguments += '--disallowedTools', 'Edit,Write,NotebookEdit' }
            if ($Model) { $arguments += '--model', $Model }
            if ($ResumeSessionId) { $arguments += '--resume', $ResumeSessionId }

            $response = Use-ClaudeAccount $Account {
                $prompt | claude @arguments | ForEach-Object {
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
            $failed = $response.is_error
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

            $lastMessage = New-TemporaryFile
            $arguments = @('exec')
            if ($ResumeSessionId) { $arguments += 'resume', $ResumeSessionId }
            $arguments += '--json', '--skip-git-repo-check', '-o', $lastMessage.FullName
            $arguments += '-c', "sandbox_mode=$($AllowEdits ? 'workspace-write' : 'read-only')"
            if ($Model) { $arguments += '-m', $Model }

            $prompt | & $codex @arguments - 2>$null | ForEach-Object {
                $entry = ConvertFrom-Json $_
                if ($entry.type -eq 'thread.started') {
                    $session = $entry.thread_id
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
            $result = Get-Content -LiteralPath $lastMessage.FullName -Raw
            Remove-Item -LiteralPath $lastMessage.FullName
        }
        'antigravity' {
            if ($prompt.Length -gt 30000) {
                throw 'Antigravity takes its prompt on the command line, which Windows caps near 32,000 characters; shorten the prompt and point to files for the rest'
            }

            $arguments = @("--print=$prompt", '--output-format', 'stream-json', '--mode', ($AllowEdits ? 'accept-edits' : 'plan'))
            if ($Model) { $arguments += '--model', $Model }
            if ($ResumeSessionId) { $arguments += '--conversation', $ResumeSessionId }

            $agy = (Get-Command agy -ErrorAction SilentlyContinue).Source ?? (Join-Path $HOME '.gemini\bin\agy.exe')
            & $agy @arguments 2>$null | ForEach-Object {
                $entry = ConvertFrom-Json $_
                $step = $entry.step_update
                if ($entry.event -eq 'result') {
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
            if ($response.denied_actions) {
                $result += "`n`nRefused because a headless Antigravity session cannot ask for permission: " +
                    (($response.denied_actions.action | Select-Object -Unique) -join ', ')
            }
            $session = $response.conversation_id
            $failed = $response.status -ne 'SUCCESS'
        }
    }
    Show-Progress "----------`n[agent=$Agent session=$session]"
}
finally {
    Pop-Location
    $env:AGENT_DELEGATED_JOB = $null
    $env:BEACON_UNATTENDED = $null
    Show-Progress $finished
}

$result
"`n[agent=$Agent session=$session]"
if ($failed) { exit 1 }
