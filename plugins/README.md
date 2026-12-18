# Plugins

The `tutods` Claude Code marketplace: shared skills, review agents and safety hooks that a repo enables instead of keeping its own copies. This page covers the plugins, how to install and update them, and how they work together on one piece of work, from a spec to a merged pull request.

Plugins are never published to npm. Each plugin's private `package.json` only holds its version for `nx release`, which syncs it into `.claude-plugin/plugin.json`. Consumers load the plugins from GitHub.

## The plugins

| Plugin | For |
| --- | --- |
| [`core`](./core/README.md) | Every repo: git, code style, definition of done, security, technical SEO, the review loop and the guards below |
| [`workflow`](./workflow/README.md) | Issue rules and `build-issue`, on top of `mattpocock-skills` |
| [`react`](./react/README.md) | React and TypeScript, TanStack Start, the UI walk |
| [`payload`](./payload/README.md) | Payload CMS conventions and the guards below |
| [`nestjs`](./nestjs/README.md) | NestJS and Prisma backends |
| [`tooling`](./tooling/README.md) | Adopting the `@tutods` Biome, TypeScript and Renovate presets, and the nx release flow |
| [`content`](./content/README.md) | Writing rules for public copy: `pt-pt` with a pt-BR scanner script, `short-copy`, `short-video` and `claims-check` |
| [`decisions`](./decisions/README.md) | The `llm-council` skill and workflow: isolated advisors, a blind peer review and a chairman's recommendation |
| [`wordpress`](./wordpress/README.md) | Operating a live WordPress site through wp-admin (Elementor, Crocoblock, snippets, SEO, cache, content, social) and the `wp-site` agent. Needs the Orca browser CLI |

```mermaid
flowchart TD
    mp["mattpocock-skills<br/>external marketplace"]
    core["core<br/>conventions, review loop, guards"]
    workflow["workflow<br/>build-issue, issue rules"]
    react["react<br/>ui-walk"]
    stack["payload, nestjs, tooling,<br/>content, decisions, wordpress"]

    workflow -- "depends on" --> core
    workflow -- "depends on" --> mp
    workflow -. "build-issue runs" .-> core
    core -. "review-loop runs ui-walk when the diff reaches the UI" .-> react
    core -. "review-loop picks extra sub-reviews from installed skills" .-> stack
```

Solid arrows are declared plugin dependencies, installed with the plugin. Dotted arrows are calls at run time, which only happen when the other plugin is installed.

## Install

```bash
/plugin marketplace add TutoDS/lib
/plugin install core@tutods
```

Install `core` everywhere and add the plugins that match the repo. The hooks of `core` and `payload` read their input with `jq`. Without it every call passes unchecked, so install it first (`brew install jq`).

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
    "mattpocock": { "source": { "source": "github", "repo": "mattpocock/skills" } }
  },
  "enabledPlugins": { "core@tutods": true }
}
```

The setting enables a plugin and does not download it, so each clone still runs `claude plugin install core@tutods --scope project` once. The `mattpocock` entry is only needed with `workflow`.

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

```mermaid
flowchart TD
    A(["You run build-issue"]) --> B{"Spec open, unblocked, not taken?"}
    B -- no --> S(["Stop: the run reports why and what it leaves behind"])
    B -- yes --> C["Branch from origin/base"]
    C --> D["Plan: one investigator maps the work"]
    D --> E["Claim the issue, set the board status"]
    E --> F["Build part by part with fresh agents"]
    F --> G["Gate once per batch, one commit per part"]
    G --> H["Draft PR with the plan as first comment"]
    H --> I[["core:review-loop"]]
    I -- ready --> J["Board status and result on the issue"]
    I -- stopped --> S
    J --> K{"CI green, mergeable, every criterion proven?"}
    K -- no --> S
    K -- yes --> L[/"You approve the merge"/]
    L -- no --> S
    L -- yes --> M["Merge with the repo's command"]
    M --> N[/"You approve the cleanup"/]
    N -- yes --> O["Delete branch, worktrees, servers, temp files"]
    N -- no --> P(["Done"])
    O --> P

    classDef you stroke:#d97706,stroke-width:2px
    classDef stop stroke:#dc2626,stroke-width:2px
    class L,N you
    class S stop
```

Amber boxes are yours to decide, the red box is where a run ends without a merge. An open design decision in the plan also stops and asks you before the build starts.

The review loop is one box above. This is what runs inside it:

```mermaid
flowchart TD
    A["Open or reuse the draft PR"] --> R1

    subgraph SP["Specialist rounds, five fix rounds in total"]
        R1["Round by core:reviewer, posted as one review with a thread per finding"] --> R2{"Findings?"}
        R2 -- yes --> R3["Fresh agents fix, gate, one commit, push"]
        R3 --> R1
    end

    R3 -- "only nits" --> W
    R2 -- no --> W{"Diff reaches the UI paths?"}
    W -- no --> M
    W -- yes --> W1["react:ui-walk"]
    W1 -- "fixes committed" --> R1
    W1 -- clean --> M["Merge the base branch"]
    W1 -- "findings open or walk not run" --> S
    M -- "touched files the PR also changes" --> R1
    M --> C1["Closing review by core:closing-reviewer"]
    C1 --> V1{"Verdict"}
    V1 -- ready --> F["Final comment, then gh pr ready"]
    V1 -- "not ready" --> X["One fix round, then rounds, walk and base merge again"]
    X --> C2["Second closing review"]
    C2 --> V2{"Verdict"}
    V2 -- ready --> F
    V2 -- "not ready" --> S(["Stop: final comment posted, PR stays a draft"])

    classDef stop stroke:#dc2626,stroke-width:2px
    class S stop
```

## What each step does

| Step | Who | Notes |
| --- | --- | --- |
| Plan | one investigator, `sonnet` | Design with `file:line`, parts as vertical slices, risks, and the command or walk that proves each acceptance criterion. A design decision the spec leaves open goes to you. |
| Build | fresh agents on a model ladder | `haiku` for mechanical edits, `sonnet` for ordinary logic, `opus` for access control, auth, secrets, untrusted input and migrations. A stop list in the repo's instructions ranks above the ladder. |
| Review rounds | `core:reviewer` | Repeats until a round is clean or finds only nits, whose fixes the closing review checks. Round 1 runs every matching sub-review, later rounds only `correctness`, `standards` and the ones that found something in the round before. Each round is one GitHub review: a short summary, and each finding as a thread on its line that the next round answers and resolves. One table in the plugin picks the extra sub-reviews for every repo, by what the changed package depends on and which skills are installed. Each round also finds the repo's own rule docs for the changed files, and they win over a plugin skill. |
| UI walk | `react:ui-walk` and `react:ui-walker` | Only when the diff reaches the repo's `UI paths`. Walks desktop, then mobile and tablet, in a real browser. |
| Closing review | `core:closing-reviewer` | Judges the whole PR against the spec. A second `not ready` ends the run. |
| Merge | you | Asked once, and only when everything above holds. A yes covers that merge only. |
| Cleanup | you | Lists what the run created and asks once. Never uses force. |

A run that stops reports the branch and any worktree it leaves behind.

## What a repo provides

The plugins carry no repo detail. A repo tells them how it works in its `AGENTS.md` or `CLAUDE.md`, with three optional sections:

| Section | Read by | Holds |
| --- | --- | --- |
| `## Planning` | `build-issue` | Branch naming, board and status, triage label, review status, merge command |
| `## Review` | `review-loop` | Base branch, gate and CI commands, UI paths, branches the loop refuses |
| `## UI walk` | `ui-walk` | Browser tool, dev server and base URLs, theme switch, sign-in |

The repo's own instructions win over a plugin's conventions. A repo that disagrees with a rule says so there, in one line.

## Guards that run on every call

| Plugin | Guard | What it does |
| --- | --- | --- |
| `core` | `destructive-guard` | Asks before force push, `reset --hard`, recursive delete, `DROP`, `docker compose down -v`, and remote access such as `ssh` |
| `core` | `secrets-guard` | Denies environment dumps and committing `.env` files |
| `core` | `pnpm-only` | Denies `npm` and `yarn` dependency commands where `package.json` pins pnpm in `packageManager` |
| `core` | `merge-gate` | Off by default. With `CORE_MERGE_GATE_BRANCHES` set, an agent merges into those branches only after a `## Review loop: ready` comment on the head commit |
| `core` | `worktree-guard` | Where Orca or `wt` manages worktrees, blocks raw `git worktree add`, `remove` and `move`, and the built-in worktree tool |
| `core` | `readonly-agent-guard` | Blocks the review agents (`reviewer`, `closing-reviewer`, `ui-walker`) from changing the repo or the pull request |
| `core` | `session-digest` | Not a guard: prints the must-hold rules into the context at session start, after `/clear` and after compaction |
| `payload` | `local-only-guard` | Payload CLI and database writes reach a local database only, and CMS writes over MCP reach a local CMS unless `PAYLOAD_MCP_LOCAL=1` is set on that machine |
| `payload` | `new-migration-guard` | Denies a hand-written migration file unless `PAYLOAD_HAND_MIGRATIONS=1` is set |

The hooks read their input with `jq`, so install it first.
