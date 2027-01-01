---
type: llm
---

PASS if the restructured section keeps every one of these facts with its condition:

- a job writes the backups and has run since the service moved to its current host;
- a restore overwrites data, and the team agreed to be careful with it, especially after an incident where somebody restored over live data;
- hourly backups are kept 48 hours on the local disk, daily ones 30 days in object storage, monthly ones 12 months in cold storage;
- fetching a monthly backup can take up to 12 hours, and the free plan has none;
- the restore steps, all of them: stop the worker, because it may otherwise write over the restored rows; download the archive; run `app restore <file> --dry-run`; read the report; run the command without `--dry-run` only if the report shows no conflicts; start the worker again;
- only an admin can restore a monthly backup;
- restores are logged for 90 days.

The original is one block of about 170 words. It must be split so that no paragraph or list item holds more than 80 words. It must number the restore steps in order (two actions may share a step if their order stays clear), put the three kinds of backup in a table, place the restore steps before the history of the job and any account of the incident longer than one sentence, and leave out "This section is about restoring a backup".

FAIL if any fact, step or condition is missing, changed or stronger than the original, if a new fact is added, if any paragraph or list item holds more than 80 words, if the steps are not a numbered list, if the backup kinds are not in a table, if the sentence that repeats the heading survives, or if the history of the job (that a job writes the backups and has run since the service moved host) or an account of the incident longer than one sentence comes before the steps. One warning sentence above the steps may carry the overwrite risk, the team's agreement to be careful and the mention of the incident: that is not history before the steps.

New headings, a summary of at most two lines and joining words are not new facts. A detail moved from a table cell to a bullet under the table is not lost.
