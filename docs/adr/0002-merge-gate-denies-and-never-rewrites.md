# 0002. The merge gate denies, it never rewrites the command

- **Decision**: `plugins/core/hooks/merge-gate.py` refuses a `gh pr merge` that lacks `--match-head-commit <sha>` and names the flag to add. It does not add the flag itself.
- **Why the pin**: the review loop's ready comment records a head commit. Without the pin, a commit pushed after the review is merged with it.
- **Why not rewrite**: a hook that changes a tool's input makes Claude Code's auto mode drop its own review of that call. A deny keeps both checks.
- **Cost**: one extra turn when the flag is missing.
- **Reopen when**: auto mode reviews a call after a hook has changed it.
