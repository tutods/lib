---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

Load the core:repo-hygiene skill with the Skill tool. Restructure this section of a docs page. Reply with the restructured Markdown only.

## Restoring a backup

This section is about restoring a backup. Backups are written by a job that has run since the service moved to its current host, and because a restore overwrites data the team agreed to be careful with it, especially after an incident where somebody restored over live data. There are three kinds of backup: hourly ones are kept for 48 hours on the local disk, daily ones are kept for 30 days in object storage, and monthly ones are kept for 12 months in cold storage, where fetching one can take up to 12 hours, but the free plan has no monthly backups. To restore you first have to stop the worker, otherwise it may write over the restored rows, then you download the archive, then you run `app restore <file> --dry-run` and read the report, and only if the report shows no conflicts do you run the same command without `--dry-run`, after which you start the worker again. Only an admin can restore a monthly backup. Restores are logged for 90 days.
