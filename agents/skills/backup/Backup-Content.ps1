param(
    [Parameter(Mandatory)][ValidateSet('Save', 'List', 'Restore')][string]$Action,
    [string]$Path,
    [string]$Name
)

$ErrorActionPreference = 'Stop'

$dotagents = Join-Path $HOME 'dotagents'
$origin = git -C $dotagents remote get-url origin
if (-not $origin) {
    throw "Set an origin remote for $dotagents before backing up"
}
$repositoryInfo = gh repo view $origin --json nameWithOwner,visibility | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) {
    throw "gh could not read the origin of $dotagents"
}
if ($repositoryInfo.visibility -ne 'PRIVATE') {
    throw "$($repositoryInfo.nameWithOwner) is $($repositoryInfo.visibility.ToLower()). Anyone could download the release files. Use a private repository for backups"
}
$repository = $repositoryInfo.nameWithOwner
$release = 'backups'

function Test-BackupRelease {
    (gh release list -R $repository --json tagName | ConvertFrom-Json).tagName -contains $release
}

function Get-Backups {
    if (-not (Test-BackupRelease)) {
        return @()
    }
    (gh release view $release -R $repository --json assets | ConvertFrom-Json).assets
}

if ($Action -eq 'Save') {
    $source = Get-Item -LiteralPath $Path -Force
    if (-not $Name) {
        $Name = ($source.Name -replace '[^A-Za-z0-9]+', '-').Trim('-').ToLower()
    }
    $existing = Get-Backups | Where-Object { $_.name -eq "$Name.zip" }
    if ($existing -and $existing.label -ne $source.FullName) {
        throw "$Name already contains a backup of $($existing.label). Choose a different -Name"
    }
    $archive = Join-Path $env:TEMP "$Name.zip"

    tar -a -c -f $archive -C (Split-Path $source.FullName -Parent) $source.Name
    if ($LASTEXITCODE -ne 0) {
        throw "tar could not archive $($source.FullName)"
    }
    if ((Get-Item $archive).Length -ge 2GB) {
        Remove-Item $archive
        throw "The zip file for $Name is 2 GB or larger. GitHub requires a smaller release file. Back up subfolders separately"
    }

    if (-not (Test-BackupRelease)) {
        gh release create $release -R $repository --title 'Backups' --notes 'Content backups made by the backup skill. Each file is labelled with the folder it came from.' --latest=false | Out-Null
    }
    gh release upload $release "$archive#$($source.FullName)" -R $repository --clobber
    if ($LASTEXITCODE -ne 0) {
        throw "Upload failed. Your archive is still at $archive"
    }
    Write-Output ("Backed up {0} as {1} ({2:N1} MB)" -f $source.FullName, $Name, ((Get-Item $archive).Length / 1MB))
    Remove-Item $archive
}

if ($Action -eq 'List') {
    Get-Backups | ForEach-Object {
        [pscustomobject]@{
            Name   = $_.name -replace '\.zip$'
            Source = $_.label
            MB     = [math]::Round($_.size / 1MB, 1)
            Saved  = ([datetime]$_.updatedAt).ToLocalTime()
        }
    }
}

if ($Action -eq 'Restore') {
    $backups = @(Get-Backups | Where-Object { -not $Name -or $_.name -eq "$Name.zip" })
    if (-not $backups) {
        throw "No backup found$(if ($Name) { " named $Name" })"
    }
    foreach ($backup in $backups) {
        $archive = Join-Path $env:TEMP $backup.name
        gh release download $release -R $repository --pattern $backup.name --dir $env:TEMP --clobber
        if ($LASTEXITCODE -ne 0) {
            throw "Download of $($backup.name) failed"
        }
        $parent = Split-Path $backup.label -Parent
        New-Item -ItemType Directory -Force $parent | Out-Null
        tar -x -f $archive -C $parent
        if ($LASTEXITCODE -ne 0) {
            throw "tar could not extract $archive into $parent"
        }
        Remove-Item $archive
        Write-Output "Restored $($backup.label)"
    }
}
