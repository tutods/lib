# Roster and severity

## Default sub-reviewers

`correctness`, `standards` and the `ponytail:ponytail-review` row match every diff, and Later rounds says which rounds run a narrower set: `core` installs the `ponytail` plugin that row loads. `security` and `security-audit` run only when the diff reaches the security triggers.

### Later rounds

Round 1 and a round with a base merge or a new base since the last reviewed sha run every sub-reviewer that matches. Any other round runs only:

- `correctness` and `standards`;
- each sub-reviewer that found something in the round before;
- each one whose trigger or table row only the last fix reached, such as `security` when the fix adds an entry point.

### Small diffs

First work out which sub-reviewers run, as above. When the whole branch diff adds and removes 200 lines or fewer in total, counted with the exclusions of Diff scope, and the same diff without those exclusions does not reach the security triggers, one sub-reviewer named `combined` on model `opus` does the work of all of them. The size is that of the branch, never of a fix delta: a small fix on a large branch keeps its separate sub-reviewers.

Its brief names every sub-reviewer it stands for and carries every section, row and rule file they would have had. `combined` reports under those names, as the Report section of [sub-reviewer.md](../../../agents/sub-reviewer.md) says. The round's report gives that name, not `combined`, as the one that found a problem, so Later rounds still knows which of them found something. The report's `roster:` line reads `combined (correctness, standards, ...)`. The independent check of each `blocker` and `major` stays a separate agent.

### correctness

Read each changed function with its callers and hunt bugs the diff adds: wrong conditions, missed cases, broken callers, races, swallowed errors, data loss.

Where the diff touches an entry point, auth, access control, secrets, environment variables, redirects, file uploads or queries built from input, also check:

- every new entry point authenticates and authorises by itself;
- input is validated where it crosses a trust boundary;
- no secret is printed, logged, committed or sent to a client, and a missing secret fails closed.

Read the history of each changed hunk with `git log -L <start>,<end>:<file> origin/<base>` before judging it, taking the range from the hunk's old side (`@@ -a,b`: start `a`, end `a+b-1`, or `a` when `b` is 0; a missing `b` is 1). A file the diff adds has no history and is skipped. A change that undoes an earlier fix, or breaks what a past commit message or a comment says the code must keep, is a finding that quotes that commit.

For each changed condition, branch or return value that a test covers, name the test that would fail if the change were reversed. When no test would, that is a `minor` finding in area `Tests`, or a `major` one when the code guards data, money or access. Only for code the repo already tests: a package with no tests gets no such finding.

### standards

Read the repo's `AGENTS.md`, `CLAUDE.md`, the nested ones above each changed file and the rule docs they link. Load the `core:code-style` skill; the repo's own rules win over it. Cite the rule a finding breaks, after reading it.

Then check the docs against the diff:

- every claim the diff adds or changes is true today: paths exist, scripts and commands are real, links resolve;
- for each thing renamed, moved, deleted or changed (file, export, script, env var, port, route), search the docs and flag each line now false;
- a doc that lists what the diff added to (skills, routes, rule files, scripts) names the new member, unless the list states a narrower scope of its own;
- a claim the diff touches that a second doc also states reads the same in both;
- comments on or directly above changed lines still describe the code under them.

A doc finding cites the line that is wrong and quotes the repo fact that contradicts it. It is a `blocker` when the false line sits in a file agents act on (`AGENTS.md`, `CLAUDE.md`, a rule doc, a skill or an agent file), a `major` in any other doc and a `minor` for comment style.

### unused code

Not a sub-reviewer: the reviewer runs it beside the gate. When the root `package.json` has a `knip` script, run it. Each unused file, export or dependency the diff added is a `minor` finding in area `Cleanup`, and one that was there before the diff is a `follow-up`. No `knip` script: list `skipped: knip: no script`.

### security

Runs when the diff touches an entry point, auth or access control, a public form, a server-side fetch of a supplied URL, response headers, a third-party script, a model call, secrets or environment handling, a new or bumped dependency (`package.json` or a lockfile), a CI or workflow file, a git hook or build script, a database migration or a raw query. Load the `core:web-security` and `core:security` skills and check the changed files against them. It repeats nothing `correctness` already checks: it applies the skills' rules, where `correctness` hunts bugs. A skill that is not installed is returned as `skipped`, never worked around.

Every security finding, from this sub-reviewer, `security-audit` or a row, names the boundary it crosses: who the attacker is, the input they control, the control that is missing and what they gain. A finding that cannot name all four is dropped. A missing best practice with no attack behind it, or a gap another layer already closes, is a `nit` at most. Severity never goes above the impact the finding shows: `blocker` needs a control that is fully defeated, a weakened one is `major`.

### security-audit

Runs beside `security`, on the same triggers. It loads Cloudflare's [security audit](https://github.com/cloudflare/security-audit-skill) skill, `security-audit:security-audit` from the plugin `core` installs, or `security-audit` where it was installed on its own. It runs that skill's diff review mode in its own session, as the skill's `DIFF-REVIEW.md` describes for an agent. `<skill>` below is the base directory the Skill tool prints when it loads `security-audit`, and `<out>` is the absolute path `mktemp -d` prints. Write both out literally in every command: the read-only hook lets a redirect through only when its target starts with a temporary directory, so `"$OUT/..."` is blocked.

1. Run `mktemp -d` once on its own. Then build the packet: `node <skill>/diff-review/build-packet.cjs --base origin/<base> --head HEAD --out <out>/review-packet.md --meta <out>/review-meta.json`. Exit 10 means nothing to review: report `clean: security-audit: nothing to review`. Exit 2 means the packet was not built: go to the not-covered case below. Otherwise read `<out>/review-meta.json`: when `coverage.complete` is `false`, the diff passed the default budget of 160000 bytes, so run the same command once more with `--max-diff-bytes 400000` added. The packet is partial only when `coverage.complete` is still `false` after that, and then step 3 reports it as the not-covered case.
2. Read `<out>/review-packet.md` and answer it yourself as the reviewer, with read-only tools and no sub-agent, in the JSON format the packet's `## Output` section gives. Write that JSON with `cat > <out>/review-output.txt <<'EOF'`, the JSON, then `EOF`. The read-only hook scans the JSON as part of the command, so keep it free of `>`, of `sed -i`, `sed --in-place` and `perl -i`, and of any shell command word (`rm`, `tee`, `git`, `gh`, `curl`, `bash`, `sh`, `eval` and the like) right after a newline, `;`, `|`, `&`, `(` or backtick: reword instead, such as `greater than` for `>`.
3. Run `node <skill>/diff-review/gate.cjs --input <out>/review-output.txt --meta <out>/review-meta.json --repo . --show-low low --json <out>/review-result.json`. Exit 0, 1 and 4 write `review-result.json`. The skill's own second check is left out: the reviewer's independent check of every `blocker` and `major` does that job.
4. Map each finding of `review-result.json` to one report line in area `Security`, starting from this severity: `critical`, or `high` with confidence `medium` or more, is a `blocker`; any other `high` and `medium` are `major`; `low` is `minor`. The impact ceiling above can lower it. The skill's attacker, path and missing control go in the problem, its fix in the fix.

The review did not cover the change when `build-packet.cjs` or the gate exits 2, or when the gate exits 4. It also did not when the gate exits 1 and `summary.coverage` in `review-result.json` names lines the packet left out, or when `dropped` in `review-result.json` is above 0, since the gate keeps only its first 30 findings. On exit 4, that exit 1 and a `dropped` count, report the findings of step 4 first. Then, in every one of these cases, report `skipped: security-audit: <exit reason>`, which makes the round `incomplete`, never as no findings. Neither skill loadable, as in a harness without plugins: `skipped: security-audit: not installed (npx skills add cloudflare/security-audit-skill)`, which does not.

## Diff scope

Every sub-reviewer reads the diff without lockfiles, generated or vendored code, build output and snapshots (`:(exclude)pnpm-lock.yaml`, `:(exclude)package-lock.json`, `:(exclude)yarn.lock`, `:(exclude)**/dist/**`, `:(exclude)**/generated/**`, `:(exclude)**/*.snap`), plus any path the repo's `AGENTS.md` calls generated. A lockfile change is read only to confirm it matches `package.json`. When the filtered diff passes about 1500 changed lines, split each sub-reviewer by top-level folder or package, one agent per slice, and merge the findings.

## Extra sub-reviewers

One table serves every repo. Each row that matches a changed file is one more sub-reviewer, loading the row's skills over the files matched. Rows match on what a file is and what its package depends on, never on a folder name: "a package on `react`" is a file whose nearest `package.json` above it lists `react` in any dependency group.

| Changed file                                                                                     | Skills                                                                                                                                            |
| ------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| any                                                                                              | `ponytail:ponytail-review`                                                                                                                        |
| a `.ts` or `.tsx` file                                                                           | `react:typescript`                                                                                                                                |
| a component, hook, store or data fetching file in a package on `react`                           | `react:react-components`, `react:react-ui-quality`, `react:react-data-and-errors`, `vercel-react-best-practices`, `vercel-composition-patterns`   |
| a test file in a package on `vitest`                                                             | `vitest`                                                                                                                                          |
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
| a CI workflow                                                                                    | `gha-security-review`, `agentic-actions-auditor` when a step runs an AI agent, and `tooling:nx-release-oidc` when it releases packages with Nx    |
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

When two findings ask for opposite changes, keep the one higher in this order and drop the other with the reason: repo rules, security, correctness, `ponytail`. Never cut validation at a trust boundary, error handling that prevents data loss, security or accessibility to make code smaller.
