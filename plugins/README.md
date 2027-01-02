# Plugins

The `tutods` Claude Code marketplace: shared skills, review agents and safety hooks that a repo enables instead of keeping its own copies. This page covers the plugins, how to install and update them, and how they work together on one piece of work, from a spec to a merged pull request.

Plugins are never published to npm. Each plugin's private `package.json` only holds its version for `nx release`, which syncs it into `.claude-plugin/plugin.json`. Consumers load the plugins from GitHub.

## The plugins

| Plugin | For |
| --- | --- |
| [`core`](./core/README.md) | Every repo: git, code style, definition of done, security, technical SEO, the review loop, the security walk and the guards below |
| [`workflow`](./workflow/README.md) | Issue rules and `build-issue`, on top of `mattpocock-skills` |
| [`react`](./react/README.md) | React and TypeScript, TanStack Start, the UI walk |
| [`payload`](./payload/README.md) | Payload CMS conventions and the guards below |
| [`nestjs`](./nestjs/README.md) | NestJS and Prisma backends |
| [`tooling`](./tooling/README.md) | Adopting the `@tutods` Biome, TypeScript and Renovate presets, and the nx release flow |
| [`content`](./content/README.md) | Writing rules for public copy: `pt-pt` with a pt-BR scanner script, `article`, `short-copy`, `short-video`, `social-campaign` and `claims-check` |
| [`decisions`](./decisions/README.md) | The `llm-council` skill and workflow: isolated advisors, a blind peer review and a chairman's recommendation |
| [`wordpress`](./wordpress/README.md) | Operating a live WordPress site through wp-admin (Elementor, Crocoblock, snippets, SEO, cache, content, social) and the `wp-site` agent. Needs the Orca browser CLI |

![workflow depends on core and on mattpocock-skills, core depends on ponytail and security-audit. The review loop in core runs the react UI walk and picks sub-reviews from the other installed plugins](../docs/diagrams/plugin-map.svg)

Solid arrows are declared plugin dependencies, installed with the plugin. Dashed arrows are calls at run time, which only happen when the other plugin is installed: the review loop runs `ui-walk` when a diff reaches the UI, and picks extra sub-reviews from the skills that are installed.

## Install

`core` installs [`ponytail`](https://github.com/DietrichGebert/ponytail) with it, which the review loop runs, so its marketplace comes first: add it through the settings snippet in [Share the plugins with a whole repo](#share-the-plugins-with-a-whole-repo), which pins it to a commit. Then:

```bash
/plugin marketplace add TutoDS/lib
/plugin install core@tutods
```

`core` also installs `security-audit`, Cloudflare's [security audit](https://github.com/cloudflare/security-audit-skill) skill, which this marketplace lists pinned to a commit. Install `core` everywhere and add the plugins that match the repo. The hooks of `core` and `payload` read their input with `jq`. Without it every call passes unchecked, so install it first (`brew install jq`).

`workflow` builds on [Matt Pocock's skills](https://github.com/mattpocock/skills) and installs `core` with it. Add that marketplace before installing it:

```bash
/plugin marketplace add mattpocock/skills
/plugin install workflow@tutods
```

### Share the plugins with a whole repo

Commit this in the repo's `.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "tutods": { "source": { "source": "github", "repo": "TutoDS/lib" } },
    "ponytail": { "source": { "source": "github", "repo": "DietrichGebert/ponytail", "ref": "4b36f09c2754e7663f93afe1ee8b79b684e59356" } },
    "mattpocock": { "source": { "source": "github", "repo": "mattpocock/skills" } }
  },
  "enabledPlugins": { "core@tutods": true }
}
```

The setting enables a plugin and does not download it, so each clone still runs `claude plugin install core@tutods --scope project` once. The `ponytail` entry is needed with `core`, the `mattpocock` entry only with `workflow`.

The `ponytail` entry pins its hooks and skills through `ref`, which takes the full commit sha and needs Claude Code 2.1.324 or later. The sha shown is the one current at writing: `.claude/settings.json` in this repo holds the live pin, which Renovate bumps. The shared Renovate preset raises a pull request for each bump of a pinned marketplace and never automerges it. A `ponytail` marketplace someone added by hand at user scope is not pinned by this snippet.

Three things to know about project scope:

- `claude plugin install --scope project` rewrites the committed `.claude/settings.json`: it reorders keys and drops fields it does not know, such as a `sha` on a marketplace. Run `git diff .claude/settings.json` afterwards and revert the unrelated hunks.
- Project scope binds to the checkout path, so a separate worktree needs its own install.
- A headless `claude -p` run in a checkout where nobody ran the install prints `enabled in project settings but isn't installed` for each plugin. That is not an error of the plugin.

### Other agents

Skills install into Codex, OpenCode and Antigravity with `npx skills add TutoDS/lib`, plus `npx skills add mattpocock/skills` for the skills `workflow` builds on. Agents and hooks are Claude Code only.

## Keeping plugins updated

A third-party marketplace does not auto-update by default. A release here reaches an installed plugin only when you run:

```bash
claude plugin marketplace update tutods
claude plugin update <name>@tutods --scope project
```

Pick one of two policies per repo:

| Policy | Setting | Result |
| --- | --- | --- |
| Follow every release | `"autoUpdate": true` on the marketplace entry | After the first message of an interactive session, Claude Code waits a random delay of up to ten minutes, refreshes the marketplace and updates the installed plugins. The new version loads after `/reload-plugins` or on the next launch |
| Control when a release arrives | `"ref": "<full commit sha>"` in the marketplace `source`, with `autoUpdate` off | The pinned commit never changes until you move it. Needs Claude Code 2.1.324 or later, and `sha` is ignored |

```json
"tutods": { "source": { "source": "github", "repo": "TutoDS/lib" }, "autoUpdate": true }
```

With `autoUpdate`, every session takes whatever this repo releases, guards included. It updates installed plugins only, so a fresh clone still runs the install once.

## The flow

You start it with the `workflow:build-issue` skill and an issue number or a spec file. Every other step runs by itself, and every step that is yours to decide stops and asks.

![build-issue checks the spec, branches, plans, claims the issue and builds part by part, then gates and commits, opens a draft PR, runs the review loop and the final checks, asks you for the merge, moves the issue and PR to Done once merged, and asks you for the cleanup](../docs/diagrams/build-issue-flow.svg)

The highlighted boxes are yours to decide, and the dashed box is where a run ends without a merge. A run also stops there when the spec is closed, blocked or already taken. An open design decision in the plan stops and asks you before the build starts.

After the review loop ends `ready`, the run writes the result on the issue, and the board moves to the done status once the PR is merged. The final checks are a green CI, a mergeable pull request and proof for every acceptance criterion. The merge uses the repo's own command, and the cleanup deletes the branch, worktrees, servers and temp files the run created.

The review loop is one box above. This is what runs inside it:

![A draft PR goes through review and fix rounds, an optional UI walk, a merge of the base branch and a closing review. A not ready verdict gets one more fix and is reviewed again, and a second one stops with the PR still a draft](../docs/diagrams/review-loop.svg)

The diagram shows the main path. Four details sit outside it:

- The review and fix rounds are capped at five fix rounds in total. A round that finds only nits moves on, and the closing review checks those fixes.
- The UI walk runs only when the diff reaches the repo's UI paths. Fixes it commits send the loop back to a review round, and open findings or a walk that could not run stop the loop.
- The base branch is merged once, after the rounds and the walk, and the closing review checks that merge. It is merged again only when the pull request conflicts with its base or GitHub moved it to another base, and only a new base sends the loop back to a review round.
- Either way the loop ends with a final comment on the pull request.

## What each step does

| Step | Who | Notes |
| --- | --- | --- |
| Plan | one investigator, `sonnet` | Design with `file:line`, parts as vertical slices, risks, and the command or walk that proves each acceptance criterion. A design decision the spec leaves open goes to you. |
| Build | fresh agents on a model ladder | `haiku` for mechanical edits, `sonnet` for ordinary logic, `opus` for access control, auth, secrets, untrusted input and migrations. A stop list in the repo's instructions ranks above the ladder. |
| Review rounds | `core:reviewer` | Repeats until a round is clean or finds only nits, whose fixes the closing review checks. Round 1 and a round with a base merge or a new base since the last review run every matching sub-review. The others run only `correctness`, `standards`, the ones that found something in the round before and the ones only the last fix reached. On a small diff that reaches no security trigger, one agent on Opus runs them all. Each round is one GitHub review: a short summary, and each finding as its own comment, a thread on its line where GitHub allows one, that the next round answers and resolves or hides as resolved. One table in the plugin picks the extra sub-reviews for every repo, by what the changed package depends on and which skills are installed. Each round also finds the repo's own rule docs for the changed files, and they win over a plugin skill. |
| UI walk | `react:ui-walk` and `react:ui-walker` | Only when the diff reaches the repo's `UI paths`. Walks desktop, then mobile and tablet, in a real browser. The clean walk's screenshots are the after shots in the PR body, next to the ones `build-issue` takes before the build. |
| Closing review | `core:closing-reviewer` | Judges the whole PR against the spec, the base merge included. A `not ready` in the second closing round ends the run. |
| Merge | you | Asked once, and only when everything above holds. A yes covers that merge only. |
| Cleanup | you | Lists what the run created and asks once. Never uses force. |

A run that stops reports the branch and any worktree it leaves behind.

## What a repo provides

The plugins carry no repo detail. A repo tells them how it works in its `AGENTS.md` or `CLAUDE.md`, with these optional sections:

| Section | Read by | Holds |
| --- | --- | --- |
| `## Planning` | `build-issue` | Branch naming, board and status, triage label, review status, merge command |
| `## Review` | `review-loop`, `security-walk` | Base branch, gate and CI commands, UI paths, branches the loop refuses |
| `## UI walk` | `ui-walk` | Browser tool, dev server and base URLs, theme switch, sign-in, and optionally rule files, fixer instructions, touch-target widths and where to save walk rounds with no PR |
| `## Security walk` | `security-walk` | Base branch, server and URLs, test targets, production origins, roles and their sessions, routes with expected access, accepted risks, report folder, request command, disposable targets |

The repo's own instructions win over a plugin's conventions. A repo that disagrees with a rule says so there, in one line.

## Guards that run on every call

| Plugin | Guard | What it does |
| --- | --- | --- |
| `core` | `destructive-guard` | Asks before force push, `reset --hard`, recursive delete, `DROP`, `docker compose down -v`, and remote access such as `ssh` |
| `core` | `secrets-guard` | Denies environment dumps and committing `.env` files |
| `core` | `pnpm-only` | Denies `npm` and `yarn` dependency commands where `package.json` pins pnpm in `packageManager` |
| `core` | `merge-gate` | Off by default. With `CORE_MERGE_GATE_BRANCHES` set, an agent merges into those branches only after a `## Review loop: ready` comment on the head commit |
| `core` | `worktree-guard` | Where Orca or `wt` manages worktrees, blocks raw `git worktree add`, `remove` and `move`, and the built-in worktree tool |
| `core` | `readonly-agent-guard` | Blocks the review and walker agents (`reviewer`, `sub-reviewer`, `closing-reviewer`, `ui-walker`, `security-walker`) from changing the repo or the pull request |
| `core` | `session-digest` | Not a guard: prints the must-hold rules into the context at session start, after `/clear` and after compaction |
| `payload` | `local-only-guard` | Payload CLI and database writes reach a local database only, and CMS writes over MCP reach a local CMS unless `PAYLOAD_MCP_LOCAL=1` is set on that machine |
| `payload` | `new-migration-guard` | Denies a hand-written migration file unless `PAYLOAD_HAND_MIGRATIONS=1` is set |

The hooks read their input with `jq`, so install it first.
