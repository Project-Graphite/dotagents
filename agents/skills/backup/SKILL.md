---
name: backup
description: "Only for content the user names, never on your own initiative: back up a folder the dotagents repo does not mirror (benchmark data, presentations, renders, raw report data) as a zip on the dotagents repo's GitHub releases, and list or restore those backups. The user asks to back up, save, list or restore a folder, usually before or after a reinstall."
---

# backup

The dotagents repo mirrors the setup: rules, skills, plans, tasks and reports. It does not hold
bulky working content, and losing that in a reinstall is accepted unless the user backs it up. This
skill is how they back it up.

A backup is one zip of a folder, attached to the `backups` release of the repo that `~/dotagents`
pushes to. It is not committed, so it adds nothing to the repo's history and is not limited by
GitHub's 100 MB file limit. Each zip is labelled with the folder it came from, which is where a
restore puts it back. The script refuses to run when that repo is not private, because anyone can
download a public release's files.

## When to back up

Back up only what the user names. Do not back up anything on your own initiative, and do not treat
a sync or a publish as a reason to.

The usual candidates are folders the repo does not mirror: large working folders under a
workspace's `.agents`, such as presentations and renders, and the `raw` folders inside `.Reports`.

## Before saving

- Look through the folder for secrets: `.env` files, keys, tokens, `settings.local.json`,
  `config.toml`, credentials. If any are there, name them to the user and wait for their decision.
  Never back up an agent's login or token files.
- A zip must stay under 2 GB. For a larger folder, back up its subfolders separately.
- A new backup of the same folder replaces the previous one. Only the latest is kept.

## Commands

`& "$HOME\.agents\skills\backup\Backup-Content.ps1" -Action Save -Path "<folder>"` — zip the folder
and upload it. The backup is named after the folder; pass `-Name` to choose another name, which is
required when two folders share a name.

`& "$HOME\.agents\skills\backup\Backup-Content.ps1" -Action List` — show every backup: its name,
the folder it came from, its size and when it was saved.

`& "$HOME\.agents\skills\backup\Backup-Content.ps1" -Action Restore -Name <name>` — download one
backup and extract it to the folder it came from. Files already there with the same name are
overwritten; other files are left alone.

`& "$HOME\.agents\skills\backup\Backup-Content.ps1" -Action Restore` — restore every backup. This
is the one to run after a reinstall, once `sync.ps1 -Restore` has finished.

`gh release delete-asset backups <name>.zip -R <owner>/<repo>` — delete a backup. Ask the user
before running it.

## After saving

Tell the user the name and size that the script printed. Nothing needs committing: the backup lives
on the release.
