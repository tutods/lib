# Roster and severity

## Default sub-reviewers

The first three run on every diff and need no third-party plugin. `security` runs only when the diff reaches its triggers.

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
- a doc that lists what the diff added to (skills, routes, rule files, scripts) names the new member, unless the list states a narrower scope of its own;
- a claim the diff touches that a second doc also states reads the same in both;
- comments on or directly above changed lines still describe the code under them.

A doc finding cites the line that is wrong and quotes the repo fact that contradicts it. It is a `blocker` when the false line sits in a file agents act on (`AGENTS.md`, `CLAUDE.md`, a rule doc, a skill or an agent file), a `major` in any other doc and a `minor` for comment style.

### simplicity

Find what the diff could delete: code reimplementing the standard library, the platform or a helper already in the repo; a dependency a few lines replace; an abstraction with one implementation; configuration nobody sets; dead or speculative code. One finding per cut, naming the replacement. Never cut validation at a trust boundary, error handling that prevents data loss, security or accessibility.

### security

Runs when the diff touches an entry point, auth or access control, a public form, a server-side fetch of a supplied URL, response headers, a third-party script, a model call, secrets or environment handling, a new or bumped dependency (`package.json` or a lockfile), a CI or workflow file, a git hook or build script, a database migration or a raw query. Load the `core:web-security` and `core:security` skills and check the changed files against them. It repeats nothing `correctness` already checks: it applies the skills' rules, where `correctness` hunts bugs. A skill that is not installed is returned as `skipped`, never worked around.

## Diff scope

Every sub-reviewer reads the diff without lockfiles, generated or vendored code, build output and snapshots (`:(exclude)pnpm-lock.yaml`, `:(exclude)package-lock.json`, `:(exclude)yarn.lock`, `:(exclude)**/dist/**`, `:(exclude)**/generated/**`, `:(exclude)**/*.snap`), plus any path the repo's `AGENTS.md` calls generated. A lockfile change is read only to confirm it matches `package.json`. When the filtered diff passes about 1500 changed lines, split each sub-reviewer by top-level folder or package, one agent per slice, and merge the findings.

## Extra sub-reviewers

Each row whose paths the diff reaches is one more sub-reviewer, loading that row's skills over the files matched. The rows are the plugin defaults below plus the repo's `## Review` table.

A `Skills` cell can also hold the path of a file in the repo, such as `docs/review/security.md`. The sub-reviewer reads it as its checklist, next to any skill of the same row. That is where a repo keeps checks no plugin knows: its own access predicates, design tokens or copy rules.

### Plugin defaults

A default row exists only when its skill is in the list of skills you can load, so a repo that does not install the plugin never sees it. All are `Required: no`.

| Paths                                                                                                           | Skills                                                                            |
| --------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------- |
| `**`                                                                                                            | `ponytail:ponytail-review`                                                        |
| `**/*.tsx`, `**/*.jsx`                                                                                          | `react:react-components`, `react:react-ui-quality`, `react:react-data-and-errors` |
| `**/*.module.ts`, `**/*.controller.ts`, `**/*.service.ts`, `**/*.guard.ts`, `**/*.dto.ts`, `**/schema.prisma`   | `nestjs:nestjs-backend`                                                           |
| `**/payload.config.ts`, `**/collections/**`, `**/globals/**`, `**/blocks/**`, `**/migrations/**`, `**/hooks/**` | `payload:payload-conventions`                                                     |

The repo's table wins, skill by skill:

- A skill named in any row of the repo's table leaves the defaults: the repo's paths and `Required` are the only ones used for it.
- A repo row with `none` as its paths switches that row's skills off.
- `- Defaults: off` in the repo's `## Review` section drops every default row.

A repo's table then holds only what a plugin cannot know: its own skills, third-party ones, a `Required: yes`, and paths narrower than the defaults.

## Severity

- `blocker`: breaks the build, the gate, data or security.
- `major`: a bug, or a broken hard rule of the repo.
- `minor`: polish a repo rule backs.
- `nit`: the smallest finding, with no rule behind it. Fixed in this change, except a nit first raised from fix round 4 on, which goes to follow-up.

## Conflicting findings

When two findings ask for opposite changes, keep the one higher in this order and drop the other with the reason: repo rules, security, correctness, simplicity.
