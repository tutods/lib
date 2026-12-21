# Roster and severity

## Default sub-reviewers

`correctness` and `standards` run on every diff and need no third-party plugin. `simplicity` is the fallback for a checkout without `ponytail:ponytail-review`. `security` runs only when the diff reaches its triggers.

### Later rounds

Round 1 and the first round after a base merge run every sub-reviewer that matches. Any other round runs only:

- `correctness` and `standards`;
- each sub-reviewer that found something in the round before;
- each one whose trigger or table row only the last fix reached, such as `security` when the fix adds an entry point.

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

Runs only when `ponytail:ponytail-review` is not among the installed skills: its row in the table below does this job, and one diff never gets both.

Find what the diff could delete: code reimplementing the standard library, the platform or a helper already in the repo; a dependency a few lines replace; an abstraction with one implementation; configuration nobody sets; dead or speculative code. One finding per cut, naming the replacement. Never cut validation at a trust boundary, error handling that prevents data loss, security or accessibility.

### unused code

Not a sub-reviewer: the reviewer runs it beside the gate. When the root `package.json` has a `knip` script, run it. Each unused file, export or dependency the diff added is a `minor` finding in area `Cleanup`, and one that was there before the diff is a `follow-up`. No `knip` script: list `skipped: knip: no script`.

### security

Runs when the diff touches an entry point, auth or access control, a public form, a server-side fetch of a supplied URL, response headers, a third-party script, a model call, secrets or environment handling, a new or bumped dependency (`package.json` or a lockfile), a CI or workflow file, a git hook or build script, a database migration or a raw query. Load the `core:web-security` and `core:security` skills and check the changed files against them. It repeats nothing `correctness` already checks: it applies the skills' rules, where `correctness` hunts bugs. A skill that is not installed is returned as `skipped`, never worked around.

## Diff scope

Every sub-reviewer reads the diff without lockfiles, generated or vendored code, build output and snapshots (`:(exclude)pnpm-lock.yaml`, `:(exclude)package-lock.json`, `:(exclude)yarn.lock`, `:(exclude)**/dist/**`, `:(exclude)**/generated/**`, `:(exclude)**/*.snap`), plus any path the repo's `AGENTS.md` calls generated. A lockfile change is read only to confirm it matches `package.json`. When the filtered diff passes about 1500 changed lines, split each sub-reviewer by top-level folder or package, one agent per slice, and merge the findings.

## Extra sub-reviewers

One table serves every repo. Each row that matches a changed file is one more sub-reviewer, loading the row's skills over the files matched. Rows match on what a file is and what its package depends on, never on a folder name: "a package on `react`" is a file whose nearest `package.json` above it lists `react` in any dependency group.

| Changed file                                                                                     | Skills                                                                                                                                            |
| ------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| any                                                                                              | `ponytail:ponytail-review`                                                                                                                        |
| a `.ts` or `.tsx` file                                                                           | `react:typescript`                                                                                                                                |
| a component, hook, store or data fetching file in a package on `react`                           | `react:react-components`, `react:react-ui-quality`, `react:react-data-and-errors`, `vercel-react-best-practices`                                  |
| a route, loader, server function or router file in a package on `@tanstack/react-start`          | `react:tanstack-start`, `tanstack-start:tanstack-start`, `tanstack-router:tanstack-router`                                                        |
| a page, layout or component a site visitor sees, never an admin screen                           | `core:web-seo`, `web-quality-skills:accessibility`, `web-quality-skills:seo`, `web-quality-skills:performance`, `frontend-a11y`                   |
| text a user reads, in a repo whose instructions or docs set European Portuguese                  | `content:pt-pt`                                                                                                                                   |
| a public article, review, comparison or tutorial whose editorial copy changed                   | `content:article`                                                                                                                                 |
| a public caption, social headline or on-screen video line whose wording changed                 | `content:short-copy`                                                                                                                              |
| source in a package on `@nestjs/core`                                                            | `nestjs:nestjs-backend`, `nestjs-best-practices`                                                                                                  |
| a config, collection, global, block, field, hook, endpoint or migration in a package on `payload` | `payload:payload-conventions`, `payload`                                                                                                          |
| a schema, structure or GROQ query file in a repo with a package on `sanity`                      | `sanity:sanity-best-practices`                                                                                                                    |
| a database schema or migration                                                                   | `database-migrations`                                                                                                                             |
| sign-in, session or account code in a repo with a package on `better-auth`                       | `better-auth-security-best-practices`                                                                                                             |
| a file under a folder that holds a `wrangler` config                                             | `cloudflare:workers-best-practices`, `cloudflare:wrangler`                                                                                        |
| a CI workflow                                                                                    | `gha-security-review`, and `tooling:nx-release-oidc` when it releases packages with Nx                                                            |
| `turbo.json`, `pnpm-workspace.yaml` or a `package.json`, in a repo with a `turbo.json`           | `turborepo`                                                                                                                                       |
| a skill, agent, hook, rule file, `AGENTS.md` or `CLAUDE.md`                                      | `mattpocock-skills:writing-for-agents`                                                                                                            |

- Use the skills of a row that are in the list of skills you can load: a repo chooses its reviews by the plugins and skills it installs. A row that matches but has none installed does not run and is listed under `skipped`.
- The `security` sub-reviewer above already loads the security skills, so no row repeats them.
- A repo keeps no table of its own. One still found in a `## Review` section adds its rows to these, its paths read as git glob pathspecs, until the repo removes it.

## Repo rules

What is true for one repo lives in that repo's own docs, and every round looks for it. Build the list once, from the changed files:

1. The root `AGENTS.md` and `CLAUDE.md`, the nested ones above each changed file, and the rule docs they link.
2. Each `.claude/rules/**/*.md` whose `paths:` frontmatter matches a changed file, and each one with no `paths:`. When such a file only points to another doc, follow it.
3. Docs no step above reached whose name or headings cover what the diff changes: look in `docs/rules/`, `docs/conventions/`, `docs/adr/` and `CONTRIBUTING.md`, and in `DESIGN.md` when the diff changes UI.

`standards` gets the whole list. Every other sub-reviewer gets the entries that cover its files, reads them before its skills, and checks the diff against both. Where a repo rule and a skill disagree, the repo rule applies: the skill's version is not a finding. A finding that rests on a repo rule names the file and section.

## Severity

- `blocker`: breaks the build, the gate, data or security.
- `major`: a bug, or a broken hard rule of the repo.
- `minor`: polish a repo rule backs.
- `nit`: the smallest finding, with no rule behind it. Fixed in this change, except a nit first raised from fix round 4 on, which goes to follow-up.

## Area

Every finding carries one area, the first that fits: `Security`, `Accessibility`, `SEO`, `Performance`, `Copy`, `UI`, `Data`, `Types`, `Tests`, `Docs`, `Build`, `Cleanup` for code to delete, simplify or restyle, and `Bug` for wrong behaviour none of the others name.

## Conflicting findings

When two findings ask for opposite changes, keep the one higher in this order and drop the other with the reason: repo rules, security, correctness, simplicity.
