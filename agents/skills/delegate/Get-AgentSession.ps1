#requires -Version 7
param(
    [ValidateSet('claude', 'codex', 'antigravity')][string]$Agent,
    [string]$Id,
    [string]$Search,
    [int]$Limit = 15
)

$ErrorActionPreference = 'Stop'
$OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)

function Get-Excerpt {
    param([string]$Text, [int]$Length)

    $Text = $Text.Trim()
    if ($Text.Length -le $Length) { return $Text }
    "$($Text.Substring(0, $Length))... [$($Text.Length - $Length) more characters]"
}

function New-Turn {
    param([string]$Role, [string]$Text)

    if ($Role -eq 'user') {
        if ($Text -match '(?s)<USER_REQUEST>\s*(.*?)\s*(</USER_REQUEST>|$)') { $Text = $Matches[1] }
        $Text = $Text -replace "^(/\w+ )?This is a job delegated by another agent session on the user's machine\. Do not delegate it further\.( It is read-only: .*? Report findings only\.)?\s*", '[delegated] '
    }
    [pscustomobject]@{ Role = $Role; Text = $Text }
}

function Get-Session {
    if (-not $Agent -or $Agent -eq 'claude') {
        Get-ChildItem "$HOME\.claude\projects\*\*.jsonl" -ErrorAction Ignore | ForEach-Object {
            [pscustomobject]@{ Agent = 'claude'; Id = $_.BaseName; File = $_ }
        }
    }
    if (-not $Agent -or $Agent -eq 'codex') {
        Get-ChildItem "$HOME\.codex\sessions" -Recurse -Filter 'rollout-*.jsonl' -ErrorAction Ignore | ForEach-Object {
            [pscustomobject]@{ Agent = 'codex'; Id = $_.BaseName.Substring($_.BaseName.Length - 36); File = $_ }
        }
    }
    if (-not $Agent -or $Agent -eq 'antigravity') {
        foreach ($app in 'antigravity', 'antigravity-cli') {
            Get-ChildItem "$HOME\.gemini\$app\brain\*\.system_generated\logs\transcript.jsonl" -ErrorAction Ignore | ForEach-Object {
                [pscustomobject]@{ Agent = $app; Id = $_.Directory.Parent.Parent.Name; File = $_ }
            }
        }
    }
}

function Read-Session {
    param($Session)

    $cwdFound = $false
    switch ($Session.Agent) {
        'claude' {
            Get-Content -LiteralPath $Session.File.FullName | ForEach-Object {
                if ($_ -notmatch '"type":"(user|assistant)"') { return }
                $entry = ConvertFrom-Json $_
                if ($entry.type -notin 'user', 'assistant' -or $entry.isSidechain -or $entry.isMeta) { return }
                if (-not $cwdFound) {
                    $cwdFound = $true
                    New-Turn 'cwd' $entry.cwd
                }
                foreach ($block in @($entry.message.content)) {
                    if ($block -is [string]) { New-Turn 'user' $block }
                    elseif ($block.type -eq 'text') { New-Turn ($entry.type -eq 'user' ? 'user' : 'agent') $block.text }
                    elseif ($block.type -eq 'tool_use') { New-Turn 'tool' "$($block.name) $(ConvertTo-Json $block.input -Compress -Depth 4)" }
                }
            }
        }
        'codex' {
            Get-Content -LiteralPath $Session.File.FullName | ForEach-Object {
                if ($_ -notmatch '"type":"(session_meta|message|function_call|custom_tool_call)"') { return }
                $entry = ConvertFrom-Json $_
                $item = $entry.payload
                if ($entry.type -eq 'session_meta') { New-Turn 'cwd' $item.cwd }
                elseif ($entry.type -ne 'response_item') { return }
                elseif ($item.type -eq 'message' -and $item.role -in 'user', 'assistant') {
                    foreach ($content in $item.content) {
                        if ($content.text -notmatch '^\s*(<|# AGENTS\.md instructions)') {
                            New-Turn ($item.role -eq 'user' ? 'user' : 'agent') $content.text
                        }
                    }
                }
                elseif ($item.type -in 'function_call', 'custom_tool_call') { New-Turn 'tool' "$($item.name) $($item.arguments ?? $item.input)" }
            }
        }
        default {
            Get-Content -LiteralPath $Session.File.FullName | ForEach-Object {
                $entry = ConvertFrom-Json $_
                if ($entry.type -eq 'USER_INPUT') { New-Turn 'user' $entry.content }
                elseif ($entry.type -eq 'PLANNER_RESPONSE') {
                    if ($entry.content) { New-Turn 'agent' $entry.content }
                    foreach ($call in $entry.tool_calls) { New-Turn 'tool' "$($call.name) $(ConvertTo-Json $call.args -Compress -Depth 4)" }
                }
            }
        }
    }
}

function Get-ResumeCommand {
    param($Session)

    switch ($Session.Agent) {
        'claude' { "claude --resume $($Session.Id)" }
        'codex' { "codex resume $($Session.Id)" }
        'antigravity-cli' { "agy --conversation $($Session.Id)" }
        default { 'open it from the Antigravity app' }
    }
}

if ($Id) {
    $matched = @(Get-Session | Where-Object Id -like "$Id*")
    if ($matched.Count -eq 0) { throw "No session ID starts with $Id. Check the ID and try again" }
    if ($matched.Count -gt 1) { throw "Several sessions start with ${Id}: $($matched.Id -join ', ')" }
    $session = $matched[0]
    $turns = @(Read-Session $session)

    "# $($session.Agent) session $($session.Id)"
    "Transcript: $($session.File.FullName)"
    "Last active: $($session.File.LastWriteTime.ToString('yyyy-MM-dd HH:mm'))"
    "Working directory: $(($turns | Where-Object Role -eq 'cwd' | Select-Object -First 1).Text ?? 'not recorded')"
    "Resume natively: $(Get-ResumeCommand $session)"
    switch ($turns) {
        { $_.Role -eq 'user' } { "`n## User`n$(Get-Excerpt $_.Text 4000)" }
        { $_.Role -eq 'agent' } { "`n## $($session.Agent)`n$(Get-Excerpt $_.Text 3000)" }
        { $_.Role -eq 'tool' } { "- $(Get-Excerpt ($_.Text -replace '\s+', ' ') 200)" }
    }
    return
}

$codexTitles = @{}
if (Test-Path "$HOME\.codex\session_index.jsonl") {
    Get-Content "$HOME\.codex\session_index.jsonl" | ForEach-Object {
        $entry = ConvertFrom-Json $_
        $codexTitles[$entry.id] = $entry.thread_name
    }
}

Get-Session | Sort-Object { $_.File.LastWriteTime } -Descending | ForEach-Object {
    $session = $_
    $head = @(Read-Session $session | Where-Object Role -in 'cwd', 'user' | Select-Object -First 2)
    $request = ($head | Where-Object Role -eq 'user' | Select-Object -First 1).Text
    if (-not $request) { return }
    $title = switch ($session.Agent) {
        'claude' {
            $line = Select-String -LiteralPath $session.File.FullName -Pattern '"type":"ai-title"' -SimpleMatch | Select-Object -Last 1
            if ($line) { (ConvertFrom-Json $line.Line).aiTitle }
        }
        'codex' { $codexTitles[$session.Id] }
    }
    $cwd = ($head | Where-Object Role -eq 'cwd').Text
    if ($Search -and "$title $request $cwd" -notlike "*$Search*") { return }

    "$($session.File.LastWriteTime.ToString('yyyy-MM-dd HH:mm'))  $($session.Agent)  $($session.Id)  $($cwd ?? 'working directory not recorded')"
    "    $(Get-Excerpt (($title ?? $request) -replace '\s+', ' ') 120)"
} | Select-Object -First ($Limit * 2)
