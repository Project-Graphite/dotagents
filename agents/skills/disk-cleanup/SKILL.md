---
name: disk-cleanup
description: "Saved Windows disk-space commands - size folder trees fast with robocopy, check free space, and reclaim Docker images, containers, volumes and build cache. Use when the disk is full or a folder needs sizing."
---

# Disk cleanup

## Measuring

`robocopy <dir> C:\__void__ /L /S /XJ /BYTES /NJH /NFL /NDL /NC /R:0 /W:0`
Size a folder tree fast — listing mode only, nothing is copied. Read the `Bytes :` total.

`Get-PSDrive C | Select-Object Used,Free`
Used and free bytes on C:.

`Get-ChildItem C:\ -Force -File | Sort-Object Length -Descending | Select-Object -First 8 Name,Length`
Largest files at a drive root — catches pagefile.sys and hiberfil.sys.

Avoid `du` from Git Bash on NTFS — it is an order of magnitude slower than robocopy.

## Docker

`docker system df`
Show image, container, volume and build-cache usage with reclaimable amounts.

`docker rm -f $(docker ps -aq)`
Remove every container, running or stopped.

`docker rmi -f $(docker images -aq)`
Remove every image.

`docker builder prune -af`
Drop the whole build cache.

`docker volume prune -af`
Delete all unused volumes — destructive, this is real data.

`wsl --shutdown`
Stop all WSL distros; required before the VHDX can be compacted.

```
diskpart
  select vdisk file="%LOCALAPPDATA%\Docker\wsl\disk\docker_data.vhdx"
  attach vdisk readonly
  compact vdisk
  detach vdisk
```
Shrink the Docker data disk so freed space returns to Windows. Needs elevation. diskpart does not
expand variables: replace `%LOCALAPPDATA%` with the value of `$env:LOCALAPPDATA`. Pruning Docker
alone never shrinks this file.

## Caches safe to clear

`npm cache clean --force`
Empty the npm cache.

`Remove-Item "$env:LOCALAPPDATA\NVIDIA\DXCache\*" -Recurse -Force`
Clear the NVIDIA DirectX shader cache; it rebuilds itself.

`Remove-Item "$env:USERPROFILE\.ollama\models\blobs","$env:USERPROFILE\.ollama\models\manifests" -Recurse -Force`
Delete all local Ollama models. Stop the `ollama` and `ollama app` processes first or the files stay locked.
