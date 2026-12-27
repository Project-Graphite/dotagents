function Resolve-ClaudeAccountDirectory {
    param([Parameter(Mandatory = $true)][string]$Account)

    if ($Account -eq 'main') { return $null }
    $directory = Join-Path $HOME ".claude-profiles\$Account"
    if (-not (Test-Path -LiteralPath $directory)) { throw "No Claude account profile at $directory" }
    $directory
}

function Use-ClaudeAccount {
    param(
        [Parameter(Mandatory = $true)][string]$Account,
        [Parameter(Mandatory = $true)][scriptblock]$Action
    )

    $directory = Resolve-ClaudeAccountDirectory $Account
    pwsh -NoProfile -File (Join-Path $HOME '.claude\scripts\Sync-ClaudeAccounts.ps1') | Out-Host
    $previous = $env:CLAUDE_CONFIG_DIR
    $env:CLAUDE_CONFIG_DIR = $directory
    try { & $Action } finally { $env:CLAUDE_CONFIG_DIR = $previous }
}

function claude-as {
    param([string]$Account)

    $claudeArguments = $args
    Use-ClaudeAccount $Account { claude @claudeArguments }
}

Get-ChildItem (Join-Path $HOME '.claude-profiles') -Directory -ErrorAction Ignore | ForEach-Object {
    Set-Item "function:global:claude-$($_.Name.ToLower())" ([scriptblock]::Create("claude-as '$($_.Name.Replace("'", "''"))' @args"))
}

function cc-switch {
    param([Parameter(Mandatory = $true)][string]$Account)

    $directory = Resolve-ClaudeAccountDirectory $Account
    $settingsPath = "$env:APPDATA\Code\User\settings.json"
    $text = Get-Content -LiteralPath $settingsPath -Raw
    $match = [regex]::Match($text, '(?s)(?<="claudeCode\.environmentVariables"\s*:\s*)\[.*?\]')
    if (-not $match.Success) { throw "claudeCode.environmentVariables is missing from $settingsPath" }
    $variables = @((ConvertFrom-Json $match.Value) | Where-Object { $_.name -ne 'CLAUDE_CONFIG_DIR' })
    if ($directory) { $variables += [pscustomobject]@{ name = 'CLAUDE_CONFIG_DIR'; value = $directory } }
    [System.IO.File]::WriteAllText($settingsPath, $text.Remove($match.Index, $match.Length).Insert($match.Index, (ConvertTo-Json -InputObject $variables -Compress)))
    Write-Host "Claude Code in VS Code now uses the $Account account." -ForegroundColor Green
    Write-Host 'Reload VS Code (Ctrl+Shift+P -> Developer: Reload Window) to apply.' -ForegroundColor Yellow
}
