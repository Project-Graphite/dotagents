#requires -Version 7
$ErrorActionPreference = 'Stop'

$hub = Join-Path $HOME '.claude'
$hubJsonPath = Join-Path $HOME '.claude.json'
$profilesRoot = Join-Path $HOME '.claude-profiles'
$perAccountDirectories = @('backups')
$sharedFiles = @('CLAUDE.md', 'settings.json', 'history.jsonl', 'keybindings.json')
$changes = [System.Collections.Generic.List[string]]::new()

function Merge-IntoHub {
    param([string]$Source, [string]$HubPath)

    robocopy $Source $HubPath /E /XO /XJ /R:1 /W:1 /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "robocopy failed ($LASTEXITCODE) merging $Source into $HubPath" }
    Remove-Item -LiteralPath $Source -Recurse -Force
}

function Sync-Directory {
    param([string]$ProfileDirectory, [string]$Name)

    $hubPath = Join-Path $hub $Name
    $path = Join-Path $ProfileDirectory $Name
    $merging = "$path.merging"
    New-Item -ItemType Directory -Path $hubPath -Force | Out-Null
    if (Test-Path -LiteralPath $merging) { Merge-IntoHub $merging $hubPath }

    $item = Get-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue
    if ($item -and $item.LinkType -eq 'Junction') {
        if (@($item.Target)[0] -eq $hubPath) { return }
        [System.IO.Directory]::Delete($path, $false)
    }
    elseif ($item) {
        try { Rename-Item -LiteralPath $path -NewName (Split-Path $merging -Leaf) }
        catch {
            $changes.Add("still separate (in use, retried next session): $path")
            return
        }
    }

    New-Item -ItemType Junction -Path $path -Target $hubPath | Out-Null
    if (Test-Path -LiteralPath $merging) { Merge-IntoHub $merging $hubPath }
    $changes.Add("linked $path")
}

function Sync-File {
    param([string]$ProfileDirectory, [string]$Name)

    $hubPath = Join-Path $hub $Name
    $path = Join-Path $ProfileDirectory $Name
    $hubExists = Test-Path -LiteralPath $hubPath
    $exists = Test-Path -LiteralPath $path
    if (-not $hubExists -and -not $exists) { return }

    if (-not $hubExists) { Move-Item -LiteralPath $path -Destination $hubPath }
    elseif ($exists) {
        if ((fsutil file queryFileID $hubPath) -eq (fsutil file queryFileID $path)) { return }
        if ((Get-Item -LiteralPath $path).LastWriteTimeUtc -gt (Get-Item -LiteralPath $hubPath).LastWriteTimeUtc) {
            [System.IO.File]::WriteAllBytes($hubPath, [System.IO.File]::ReadAllBytes($path))
        }
        Remove-Item -LiteralPath $path -Force
    }

    New-Item -ItemType HardLink -Path $path -Target $hubPath | Out-Null
    $changes.Add("linked $path")
}

function Sync-McpServers {
    param([string]$ProfileDirectory, [string]$HubServersJson)

    $path = Join-Path $ProfileDirectory '.claude.json'
    if (-not (Test-Path -LiteralPath $path)) { return }

    $node = [System.Text.Json.Nodes.JsonNode]::Parse((Get-Content -LiteralPath $path -Raw))
    $servers = $node['mcpServers']
    if ("$(if ($null -ne $servers) { $servers.ToJsonString() })" -eq $HubServersJson) { return }

    if ($HubServersJson) { $node['mcpServers'] = [System.Text.Json.Nodes.JsonNode]::Parse($HubServersJson) }
    else { $node.AsObject().Remove('mcpServers') | Out-Null }
    $options = [System.Text.Json.JsonSerializerOptions]::new()
    $options.WriteIndented = $true
    $options.Encoder = [System.Text.Encodings.Web.JavaScriptEncoder]::UnsafeRelaxedJsonEscaping
    $temporary = "$path.sync"
    [System.IO.File]::WriteAllText($temporary, $node.ToJsonString($options))
    Move-Item -LiteralPath $temporary -Destination $path -Force
    $changes.Add("mirrored MCP servers into $path")
}

$hubServers = [System.Text.Json.Nodes.JsonNode]::Parse((Get-Content -LiteralPath $hubJsonPath -Raw))['mcpServers']
$hubServersJson = "$(if ($null -ne $hubServers) { $hubServers.ToJsonString() })"

foreach ($profileDirectory in Get-ChildItem -LiteralPath $profilesRoot -Directory -ErrorAction Ignore) {
    $names = @(Get-ChildItem -LiteralPath $hub, $profileDirectory.FullName -Directory -Force).Name |
        Where-Object { $_ -notin $perAccountDirectories -and $_ -notlike '*.merging' -and $_ -notlike '*.lock' } |
        Sort-Object -Unique
    foreach ($name in $names) { Sync-Directory $profileDirectory.FullName $name }
    foreach ($name in $sharedFiles) { Sync-File $profileDirectory.FullName $name }
    Sync-McpServers $profileDirectory.FullName $hubServersJson
}

foreach ($name in 'installed_plugins.json', 'known_marketplaces.json') {
    $path = Join-Path $hub "plugins\$name"
    if (-not (Test-Path -LiteralPath $path)) { continue }
    $text = Get-Content -LiteralPath $path -Raw
    $hubText = $text -replace '\.claude-profiles\\\\[^\\]+\\\\plugins\\\\', '.claude\\plugins\\'
    if ($hubText -ne $text) {
        [System.IO.File]::WriteAllText($path, $hubText)
        $changes.Add("pointed plugin paths in $name at $hub")
    }
}

if ($changes.Count) { "Claude account sync:`n" + ($changes -join "`n") }

& (Join-Path $HOME 'dotagents\sync.ps1') -BackUpMemory
