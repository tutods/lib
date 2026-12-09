# Roster and severity

## Default sub-reviewers

All three run on every diff and need no third-party plugin.

### correctness

Read each changed function with its callers and hunt bugs the diff adds: wrong conditions, missed cases, broken callers, races, swallowed errors, data loss.

Where the diff touches an entry point, auth, access control, secrets, environment variables, redirects, file uploads or queries built from input, also check:

- every new entry point authenticates and authorises by itself;
- input is validated where it crosses a trust boundary;
- no secret is printed, logged, committed or sent to a client, and a missing secret fails closed.

### standards

Read the repo's `AGENTS.md`, `CLAUDE.md`, the nested ones above each changed file and the rule docs they link. Load the `core:code-style` skill; the repo's own rules win over it. Cite the rule a finding breaks, after reading it.

Then check the docs against the diff:

- every claim the diff adds or changes is true today: paths exist, scripts and commands are real, links resolve;
- for each thing renamed, moved, deleted or changed (file, export, script, env var, port, route), search the docs and flag each line now false;
- comments on or directly above changed lines still describe the code under them.

### simplicity

Find what the diff could delete: code reimplementing the standard library, the platform or a helper already in the repo; a dependency a few lines replace; an abstraction with one implementation; configuration nobody sets; dead or speculative code. One finding per cut, naming the replacement. Never cut validation at a trust boundary, error handling that prevents data loss, security or accessibility.

## Extra sub-reviewers

Each row of the repo's `## Review` table whose paths the diff reaches is one more sub-reviewer, loading that row's skills over the files matched.

## Severity

- `blocker`: breaks the build, the gate, data or security.
- `major`: a bug, or a broken hard rule of the repo.
- `minor`: polish a repo rule backs.
- `nit`: the smallest finding, with no rule behind it. Still fixed in this change.

## Conflicting findings

When two findings ask for opposite changes, keep the one higher in this order and drop the other with the reason: repo rules, security, correctness, simplicity.
