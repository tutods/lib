# core

The plugin every repo installs. It carries the conventions that hold in any codebase, the review loop that takes a branch to a ready pull request, and the hooks that stop an agent before a dangerous command runs.

```bash
/plugin install core@tutods
```

`core` installs [`ponytail`](https://github.com/DietrichGebert/ponytail) and Cloudflare's [`security-audit`](https://github.com/cloudflare/security-audit-skill) with it, so add the pinned `ponytail` marketplace first through the [settings snippet](../README.md#share-the-plugins-with-a-whole-repo). A repo that updates `core` without that marketplace loses `core`, its hooks included, until the marketplace is added. Needs `jq` for the hooks, `git` plus the GitHub CLI for the review loop, and Node 18 or later for the security audit's scripts.

## What is inside

![Skills load when the task matches, review-loop dispatches the reviewer and closing-reviewer agents, and hooks run on every call, with one guard keeping the review agents read-only](../../docs/diagrams/core-inside.svg)

## Skills

| Skill | Use it when |
| --- | --- |
| `git-conventions` | Creating a commit, pushing, branching, opening or merging a pull request, or when a commit type decides a release version |
| `code-style` | Writing or editing code, or deciding whether a comment or docstring belongs |
| `definition-of-done` | About to say work is complete, fixed or verified, or a bug report needs a root cause |
| `repo-hygiene` | Changing build tooling or config, reverting work, writing docs or decision records, or choosing where a rule lives |
| `security` | Touching a secret, API key, token or environment variable, or about to run a destructive or remote command |
| `web-security` | Writing or reviewing an endpoint, a public form, a server-side fetch of a URL, response headers or a feature that calls a model |
| `web-seo` | Writing page metadata, a sitemap, an `llms.txt`, JSON-LD or a paginated listing on a server-rendered site |
| `unslop` | Prose a human reads as writing needs a careful pass: content, docs, commit bodies, pull request descriptions |
| `review-loop` | You ask for it. Takes a feature branch through review rounds, pushed fixes, an optional UI walk and a closing review, recorded as pull request comments. On a pull request that reaches UI, the walk adds after screenshots, next to any before shots `build-issue` took |

## Agents

| Agent | Job |
| --- | --- |
| `reviewer` | Runs one review round of the branch against its base. Dispatches a fresh sub-reviewer per responsibility, or a single one on Opus for a small diff that reaches no security trigger, verifies the findings, has every `blocker` and `major` checked by an agent that did not find it and returns one report |
| `sub-reviewer` | Reviews one responsibility of the diff for the reviewer, `security-audit` included, or all of them for a small diff that reaches no security trigger, or checks another reviewer's findings. No edit tools, and the read-only guard covers its Bash calls |
| `closing-reviewer` | The final review before the pull request leaves draft. Reads the issue and the diff blind, audits the earlier rounds, gives a verdict per acceptance criterion and gets the full CI result: from GitHub's checks on the head, and from a local run for the steps they do not cover |

None of the three edits files. `review-loop` dispatches a fresh one per round. The [plugins README](../README.md#the-flow) draws the whole loop.

## Hooks

| Hook | Runs on | What it does |
| --- | --- | --- |
| `session-digest` | Session start, `/clear`, compaction | Prints the must-hold rules into the context |
| `destructive-guard` | Bash | Asks before force push, `reset --hard`, recursive delete, `DROP`, `docker compose down -v`, and remote access such as `ssh` |
| `secrets-guard` | Bash | Denies environment dumps and committing `.env` files |
| `pnpm-only` | Bash | Denies `npm` and `yarn` dependency commands where `package.json` pins pnpm in `packageManager` |
| `readonly-agent-guard` | Bash | Blocks the review agents from changing the repo or the pull request |
| `worktree-guard` | Bash, worktree tool | Where Orca or `wt` manages worktrees, blocks raw `git worktree add`, `remove` and `move` |
| `merge-gate` | Bash, merge tools | Off by default. With `CORE_MERGE_GATE_BRANCHES` set, an agent merges into those branches only after a `## Review loop: ready` comment on the head commit, with `--match-head-commit` naming that commit. Only Renovate and Dependabot PRs pass without one |

A hook that fails to read its input allows the call, so a missing `jq` means no guard at all.

## What your repo provides

`review-loop` reads a `## Review` section in the repo's `AGENTS.md` or `CLAUDE.md`: the base branch, the gate and CI commands, the UI paths and the branches the loop refuses. The repo's own instructions win over anything in this plugin.

## Checking a change

The eval sandbox installs no dependencies, so this plugin does not load there on its own. Use the wrapper, which strips `dependencies` from a temporary copy:

```bash
claude plugin validate ./plugins/core --strict
bash scripts/test-core-hooks.sh
scripts/eval-plugin.sh core --threshold 0.8 --model sonnet --judge-model haiku
```
