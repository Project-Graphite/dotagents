param([string]$Publish, [switch]$LinkOnly, [switch]$BackUpMemory, [switch]$Restore)

$ErrorActionPreference = 'Stop'

$config = Import-PowerShellDataFile (Join-Path $PSScriptRoot 'dotagents.config.psd1')
$agentsHome = Join-Path $HOME '.agents'
$claudeHome = Join-Path $HOME '.claude'
$codexHome = Join-Path $HOME '.codex'
$geminiHome = Join-Path $HOME '.gemini'

$sharedLinks = @(
    @{ AgentHome = $claudeHome; Link = "$claudeHome\skills";          Target = "$agentsHome\skills" }
    @{ AgentHome = $codexHome;  Link = "$codexHome\AGENTS.md";        Target = "$agentsHome\AGENTS.md" }
    @{ AgentHome = $geminiHome; Link = "$geminiHome\AGENTS.md";       Target = "$agentsHome\AGENTS.md" }
    @{ AgentHome = $geminiHome; Link = "$geminiHome\config\skills";   Target = "$agentsHome\skills" }
)

$trackedPaths = @(
    @{ Source = "$agentsHome\AGENTS.md"; Destination = 'agents\AGENTS.md' }
    @{ Source = "$agentsHome\skills";    Destination = 'agents\skills'; ExcludedDirectories = $config.InstalledSkills }
    @{ Source = "$agentsHome\memory";    Destination = 'agents\memory' }
)
if (Test-Path $claudeHome) {
    $trackedPaths += @(
        @{ Source = "$claudeHome\CLAUDE.md";                       Destination = 'claude\CLAUDE.md' }
        @{ Source = "$claudeHome\settings.json";                   Destination = 'claude\settings.json' }
        @{ Source = "$claudeHome\scripts";                         Destination = 'claude\scripts' }
        @{ Source = "$claudeHome\plugins\installed_plugins.json";  Destination = 'claude\plugins\installed_plugins.json' }
        @{ Source = "$claudeHome\plugins\known_marketplaces.json"; Destination = 'claude\plugins\known_marketplaces.json' }
        @{ Source = "$claudeHome\plugins\blocklist.json";          Destination = 'claude\plugins\blocklist.json' }
    )
}
if (Test-Path $codexHome) {
    $trackedPaths += @{ Source = "$codexHome\scripts"; Destination = 'codex\scripts' }
}
if (Test-Path $geminiHome) {
    $trackedPaths += @{ Source = "$geminiHome\config\hooks.json"; Destination = 'antigravity\hooks.json' }
}

foreach ($workspace in $config.Workspaces) {
    $root = $workspace.Root
    $mirror = "workspaces\$($workspace.Name)"
    $sharedLinks += @{ AgentHome = $root; Link = "$root\.claude\skills"; Target = "$root\.agents\skills" }
    $trackedPaths += @(
        @{ Source = "$root\AGENTS.md";                Destination = "$mirror\AGENTS.md" }
        @{ Source = "$root\CLAUDE.md";                Destination = "$mirror\CLAUDE.md" }
        @{ Source = "$root\.claude\settings.json";    Destination = "$mirror\.claude\settings.json" }
        @{ Source = "$root\.agents\skills";           Destination = "$mirror\.agents\skills" }
        @{ Source = "$root\.agents\.Plans";           Destination = "$mirror\.agents\.Plans" }
        @{ Source = "$root\.agents\.Tasks";           Destination = "$mirror\.agents\.Tasks" }
        @{ Source = "$root\.agents\.Reports";         Destination = "$mirror\.agents\.Reports"; ExcludedDirectories = @('raw', '__pycache__') }
        @{ Source = "$root\.agents\.R&D";             Destination = "$mirror\.agents\.R&D" }
        @{ Source = "$root\.Archive\.agents\.Plans";  Destination = "$mirror\.Archive\.agents\.Plans" }
        @{ Source = "$root\.Archive\.agents\.Tasks";  Destination = "$mirror\.Archive\.agents\.Tasks" }
        @{ Source = "$root\.Archive\.agents\.Reports"; Destination = "$mirror\.Archive\.agents\.Reports" }
    )
}

function Connect-SharedLink {
    param($AgentHome, $Link, $Target)

    if (-not (Test-Path $AgentHome) -or -not (Test-Path $Target)) {
        return
    }

    $linkItem = Get-Item -LiteralPath $Link -Force -ErrorAction SilentlyContinue
    if (Test-Path $Target -PathType Container) {
        if (-not $linkItem) {
            New-Item -ItemType Directory -Force (Split-Path $Link -Parent) | Out-Null
            New-Item -ItemType Junction -Path $Link -Target $Target | Out-Null
            Write-Output "Linked $Link"
        }
        elseif ($linkItem.LinkType -ne 'Junction' -or $linkItem.Target -notcontains $Target) {
            throw "$Link is not a junction to $Target; move what it holds into $Target, remove it and sync again"
        }
        return
    }

    if ($linkItem) {
        if ((fsutil file queryFileID $Link) -eq (fsutil file queryFileID $Target)) {
            return
        }
        if ($linkItem.LastWriteTimeUtc -gt (Get-Item -LiteralPath $Target).LastWriteTimeUtc) {
            [IO.File]::WriteAllBytes($Target, [IO.File]::ReadAllBytes($Link))
        }
        Remove-Item -LiteralPath $Link -Force
    }
    New-Item -ItemType HardLink -Path $Link -Target $Target | Out-Null
    Write-Output "Linked $Link"
}

function Copy-TrackedDirectory {
    param($Source, $Destination, $ExcludedDirectories, $Mode = '/MIR')

    $excludedDirectoryArguments = if ($ExcludedDirectories) { @('/XD') + $ExcludedDirectories } else { @() }
    robocopy $Source $Destination $Mode /NFL /NDL /NJH /NJS /NP /XF 'settings.local.json' @excludedDirectoryArguments | Out-Null
    $robocopyStatus = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    if ($robocopyStatus -ge 8) {
        throw "robocopy failed with status $robocopyStatus for $Source"
    }
}

function Copy-TrackedFile {
    param($Source, $Destination)

    $parent = Split-Path $Destination -Parent
    if (-not (Test-Path $parent)) {
        New-Item -ItemType Directory -Force $parent | Out-Null
    }
    Copy-Item $Source $Destination -Force
}

function Receive-RemoteChanges {
    git -C $PSScriptRoot fetch --quiet
    if ((git -C $PSScriptRoot rev-list --count 'HEAD..@{u}') -eq '0') {
        return
    }

    $previousHead = git -C $PSScriptRoot rev-parse HEAD
    $hasLocalChanges = [bool](git -C $PSScriptRoot status --porcelain)
    if ($hasLocalChanges) {
        git -C $PSScriptRoot -c core.safecrlf=false stash push --include-untracked --quiet
    }
    git -C $PSScriptRoot -c core.autocrlf=input merge --ff-only --quiet '@{u}'
    $mergeStatus = $LASTEXITCODE
    if ($hasLocalChanges) {
        git -C $PSScriptRoot -c core.safecrlf=false stash pop --quiet
        if ($LASTEXITCODE -ne 0) {
            throw 'Local and remote changes conflict in the repo. Resolve them there, then run sync.ps1 -Restore to apply the merged files'
        }
    }
    if ($mergeStatus -ne 0) {
        throw 'The repo has commits that origin does not; nothing was written back'
    }

    $twoWayPaths = $trackedPaths | Where-Object { $_.Destination -match '^(agents|workspaces)\\' }
    git -C $PSScriptRoot -c core.quotePath=false diff --name-status --no-renames $previousHead HEAD -- agents workspaces | ForEach-Object {
        $status, $repoPath = $_ -split "`t", 2
        $repoPath = $repoPath -replace '/', '\'
        $tracked = $twoWayPaths | Where-Object { $repoPath -eq $_.Destination -or $repoPath.StartsWith("$($_.Destination)\") } | Select-Object -First 1
        if (-not $tracked) {
            return
        }

        $localPath = $tracked.Source + $repoPath.Substring($tracked.Destination.Length)
        if ($status -ne 'D') {
            Copy-TrackedFile -Source (Join-Path $PSScriptRoot $repoPath) -Destination $localPath
        }
        elseif (Test-Path $localPath) {
            Remove-Item $localPath -Force
        }
        Write-Output "Received $repoPath"
    }
}

function Publish-Memory {
    if (-not (Test-Path "$agentsHome\memory")) {
        return
    }

    Copy-TrackedDirectory -Source "$agentsHome\memory" -Destination (Join-Path $PSScriptRoot 'agents\memory')
    git -C $PSScriptRoot -c core.safecrlf=false add -- agents/memory
    $changed = git -C $PSScriptRoot diff --cached --name-only -- agents/memory
    if (-not $changed -and (git -C $PSScriptRoot rev-list --count '@{u}..HEAD') -eq '0') {
        return
    }

    git -C $PSScriptRoot fetch --quiet
    if ($LASTEXITCODE -ne 0) {
        throw 'GitHub could not be reached; the memory was not pushed'
    }
    if ((git -C $PSScriptRoot rev-list --count 'HEAD..@{u}') -ne '0') {
        throw 'Origin has newer commits; run sync.ps1 to receive them. The memory was not pushed'
    }
    if ((git -C $PSScriptRoot rev-list --count '@{u}..HEAD' -- . ':(exclude)agents/memory') -ne '0') {
        throw 'The repo has unpushed commits outside the memory; push them first. The memory was not pushed'
    }

    if ($changed) {
        git -C $PSScriptRoot -c core.safecrlf=false commit --quiet -m 'Update memory' -- agents/memory
        if ($LASTEXITCODE -ne 0) {
            throw 'git commit failed; the memory was not pushed'
        }
    }
    git -C $PSScriptRoot push --quiet
    if ($LASTEXITCODE -ne 0) {
        throw 'git push failed. The next session will retry automatically'
    }
    Write-Output 'Pushed the memory to GitHub'
}

if ($Restore) {
    foreach ($tracked in $trackedPaths) {
        $mirror = Join-Path $PSScriptRoot $tracked.Destination
        if (Test-Path $mirror -PathType Container) {
            Copy-TrackedDirectory -Source $mirror -Destination $tracked.Source -Mode '/E'
        }
        elseif (Test-Path $mirror) {
            Copy-TrackedFile -Source $mirror -Destination $tracked.Source
        }
    }
    foreach ($sharedLink in $sharedLinks) {
        if ((Test-Path $sharedLink.Target -PathType Leaf) -and (Test-Path $sharedLink.Link -PathType Leaf)) {
            Remove-Item -LiteralPath $sharedLink.Link -Force
        }
    }
}

foreach ($sharedLink in $sharedLinks) {
    Connect-SharedLink -AgentHome $sharedLink.AgentHome -Link $sharedLink.Link -Target $sharedLink.Target
}
if ($LinkOnly -or $Restore) {
    return
}
if ($BackUpMemory) {
    Publish-Memory
    return
}

foreach ($sourceRoot in @($agentsHome) + @($config.Workspaces | ForEach-Object { $_.Root })) {
    if (-not (Test-Path $sourceRoot)) {
        throw "Source root $sourceRoot does not exist; syncing would delete its mirror"
    }
}

foreach ($tracked in $trackedPaths) {
    $destination = Join-Path $PSScriptRoot $tracked.Destination

    if (-not (Test-Path $tracked.Source)) {
        if (Test-Path $destination) {
            Remove-Item $destination -Recurse -Force
        }
        continue
    }

    if (Test-Path $tracked.Source -PathType Container) {
        Copy-TrackedDirectory -Source $tracked.Source -Destination $destination -ExcludedDirectories $tracked.ExcludedDirectories
    }
    else {
        Copy-TrackedFile -Source $tracked.Source -Destination $destination
    }
}

Receive-RemoteChanges

Write-Output "Synced $($trackedPaths.Count) tracked paths into $PSScriptRoot"
git -C $PSScriptRoot status --short

if ($Publish) {
    git -C $PSScriptRoot add -A
    git -C $PSScriptRoot commit -m $Publish
    if ($LASTEXITCODE -ne 0) {
        throw 'git commit failed; nothing was pushed'
    }
    git -C $PSScriptRoot push
}
