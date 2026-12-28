# Backup

Use the `backup` skill for folders outside the sync list. It saves each folder as a zip file in the `backups` release of the GitHub repository linked to `~/dotagents`.

## Behaviour

| Aspect | Detail |
| :--- | :--- |
| Scope | Only a folder the user names. A sync or publish never triggers a backup. |
| Format | One zip per folder, created with `tar`. |
| Storage | An asset of the `backups` release. The script creates the release when it is missing. Nothing is committed. |
| Label | Each asset is labelled with the full path of the folder it came from. A restore extracts into that location. |
| Name | The folder name in lower case, with runs of other characters replaced by `-`, or the value of `-Name`. |
| Replacement | A new backup under the same name replaces the previous one. A name that already holds a backup of another folder is rejected. |
| Size | A zip of 2 GB or more is rejected. Subfolders are backed up separately. |
| Visibility | The script stops when the repository is not private, because anyone can download the files of a public release. |

The skill's instructions tell the agent to look through the folder for secrets before saving, and never to back up an agent's login or token files.

## Restore

`Restore` extracts each zip into the labelled folder's parent. It overwrites files with matching names and leaves other files untouched.

Omitting `-Name` restores every backup. After a reinstall, run this step after `sync.ps1 -Restore` finishes.

Parameters are in [Skill scripts](../reference/skill-scripts.md).
