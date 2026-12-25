#requires -Version 7
param(
    [Parameter(Mandatory)][datetime]$Since,
    [int]$Context = 120
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)

$reaction = [regex]::new("\b(i (really |also |actually |just |absolutely )*(like|love|hate|prefer)d?|(don'?t|didn'?t|do not) (like|want)|hate[ds]?|ugly|horrible|terrible|awful|stupid|dumb|useless|boring|annoying|cringe|clutter\w*|bloat\w*|slop|perfect|beautiful|amazing|awesome|favou?rite|too (long|much|many|big|small|bright|dark|busy|wordy)|looks? (good|bad|great|off|weird|cheap|really)|not what i|why did you|stop (doing|adding|using|making)|no need)\b", 'IgnoreCase')

$sources = @(
    @{ Agent = 'claude'; Path = "$HOME\.claude\projects\*\*.jsonl"; Marker = '"type":"user"' }
    @{ Agent = 'codex'; Path = "$HOME\.codex\sessions\*\*\*\rollout-*.jsonl"; Marker = '"role":"user"' }
    @{ Agent = 'antigravity'; Path = "$HOME\.gemini\antigravity*\brain\*\.system_generated\logs\transcript.jsonl"; Marker = 'USER_INPUT' }
)

$seen = [Collections.Generic.HashSet[string]]::new()
foreach ($source in $sources) {
    foreach ($file in Get-ChildItem $source.Path -ErrorAction Ignore | Where-Object LastWriteTime -ge $Since) {
        foreach ($line in [IO.File]::ReadLines($file.FullName)) {
            if (-not $line.Contains($source.Marker) -or $line.Contains('"tool_result"')) { continue }
            $entry = ConvertFrom-Json $line
            if ($entry.isMeta -or $entry.isSidechain) { continue }
            $said = ([datetime]($entry.timestamp ?? $entry.created_at ?? $file.LastWriteTime)).ToLocalTime()
            if ($said -lt $Since) { continue }

            $texts = switch ($source.Agent) {
                'claude' { $entry.message.content | ForEach-Object { $_ -is [string] ? $_ : ($_.type -eq 'text' ? $_.text : $null) } }
                'codex' { $entry.payload.content.text }
                'antigravity' { $entry.content }
            }
            foreach ($text in $texts) {
                if ($text -match '(?s)<USER_REQUEST>\s*(.*?)\s*(</USER_REQUEST>|$)') { $text = $Matches[1] }
                $text = ($text -replace '(?s)<(ide_\w+|system-reminder)>.*?</\1>' -replace '\s+', ' ').Trim()
                if (-not $text -or $text.Length -gt 6000 -or $text -match '^(<|# AGENTS|Caveat|This session is being continued)|job delegated by another agent') { continue }
                $match = $reaction.Match($text)
                if (-not $match.Success -or -not $seen.Add($text)) { continue }

                $start = [Math]::Max(0, $match.Index - $Context)
                $folder = $source.Agent -eq 'claude' ? $file.Directory.Name : $source.Agent
                "$($said.ToString('yyyy-MM-dd'))  $($source.Agent)  $folder  $($file.BaseName)"
                "    $($text.Substring($start, [Math]::Min($text.Length - $start, 3 * $Context)))"
            }
        }
    }
}
