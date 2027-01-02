# core

The plugin every repo installs. It carries the conventions that hold in any codebase, the review loop that takes a branch to a ready pull request, and the hooks that stop an agent before a dangerous command runs.

```bash
/plugin install core@tutods
```

`core` installs [`ponytail`](https://github.com/DietrichGebert/ponytail) and Cloudflare's [`security-audit`](https://github.com/cloudflare/security-audit-skill) with it, so add the pinned `ponytail` marketplace first through the [settings snippet](../README.md#share-the-plugins-with-a-whole-repo). A repo that updates `core` without that marketplace loses `core`, its hooks included, until the marketplace is added. Needs `jq` for the hooks, `git` plus the GitHub CLI for the review loop, and Node 18 or later for the security audit's scripts.

## What is inside

![Skills load when the task matches, review-loop dispatches the reviewer and closing-reviewer agents, security-walk dispatches the security-walker agent, and hooks run on every call, with one guard keeping all the agents read-only](../../docs/diagrams/core-inside.svg)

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
| `security-walk` | You ask for it. Tries the changed routes of the running app on a local or declared test URL, and loops the findings through a separate fixer |

## Agents

| Agent | Job |
| --- | --- |
| `reviewer` | Runs one review round of the branch against its base. Dispatches a fresh sub-reviewer per responsibility, or a single one on Opus for a small diff that reaches no security trigger, verifies the findings, has every `blocker` and `major` checked by an agent that did not find it and returns one report |
| `sub-reviewer` | Reviews one responsibility of the diff for the reviewer, `security-audit` included, or all of them for a small diff that reaches no security trigger, or checks another reviewer's findings. No edit tools, and the read-only guard covers its Bash calls |
| `closing-reviewer` | The final review before the pull request leaves draft. Reads the issue and the diff blind, audits the earlier rounds, gives a verdict per acceptance criterion and gets the full CI result: from GitHub's checks on the head, and from a local run for the steps they do not cover |
| `security-walker` | One security walk: reads the code behind each route, sends it harmless requests signed out and as each role, and returns findings. No edit tools, and the read-only guard covers its Bash calls |

None of these agents edits files. `review-loop` dispatches a fresh reviewer or closing reviewer per round, and `security-walk` a fresh walker per walk. The [plugins README](../README.md#the-flow) draws the whole review loop.

## Security walk

`security-walk` does for security what the [UI walk](../react/README.md#the-ui-walk) does for the interface. It takes the routes you name, or the ones the branch changed. A walker reads the code behind each route, then tries the running app: access signed out and as each role, redirects, response headers, cookie flags, CORS, error pages and files that must not be served. A separate fixer edits, and a fresh walker checks the result, for a limited number of rounds. Findings on a deployed test target are only reported, because it still runs the old code after a fix. `report only` stops after the first walk. The report lists what was walked, each finding and what was skipped with the reason.

Its limits:

- It reaches a loopback address or an exact origin the repo lists as a test target. A production origin is refused, also when you insist, and so is a local app whose config points at a production service or whose port is forwarded to another machine.
- It asks before it accepts a change the branch made to a target, a request command or another of these facts, removals included. Without a yes it keeps the base branch's line, runs no changed script and says so, and with no such section on the base branch it does not walk.
- The walker sends only `GET`, `HEAD` and `OPTIONS`, so a route that needs another method is judged by reading and listed as skipped.
- You sign in and leave one cookie file per role. It never opens that file, asks for a password or signs in.
- It sends no load, guesses no password and installs nothing.
- Findings go to you alone. It opens no issue or pull request, which in a public repo would disclose them.
- It is not a full audit of the codebase. That is `security-audit`, which it names with its cost and never starts.

A repo declares its facts in a `## Security walk` section of `AGENTS.md` or `CLAUDE.md`: base branch, server command and URLs, roles with how each signs in, and the access each route expects. Test targets, production origins, accepted risks, a report folder outside the repo, the command that sends requests when it is not `curl` and disposable targets are optional. The [skill](skills/security-walk/SKILL.md#repo-facts) has an example. After a fix it runs the gate of the `## Review` section, or else the repo's type check, lint and test scripts.

The live checks take ideas from `web-perimeter-owasp-2025-audit` in [ECC](https://github.com/affaan-m/ecc) (MIT). The reading pass builds on [Cloudflare's security audit skill](https://github.com/cloudflare/security-audit-skill) (MIT).

## Hooks

| Hook | Runs on | What it does |
| --- | --- | --- |
| `session-digest` | Session start, `/clear`, compaction | Prints the must-hold rules into the context |
| `destructive-guard` | Bash | Asks before force push, `reset --hard`, recursive delete, `DROP`, `docker compose down -v`, and remote access such as `ssh` |
| `secrets-guard` | Bash | Denies environment dumps and committing `.env` files |
| `pnpm-only` | Bash | Denies `npm` and `yarn` dependency commands where `package.json` pins pnpm in `packageManager` |
| `readonly-agent-guard` | Bash | Blocks the review and walker agents from changing the repo or the pull request |
| `worktree-guard` | Bash, worktree tool | Where Orca or `wt` manages worktrees, blocks raw `git worktree add`, `remove` and `move` |
| `merge-gate` | Bash, merge tools | Off by default. With `CORE_MERGE_GATE_BRANCHES` set, an agent merges into those branches only after a `## Review loop: ready` comment on the head commit, with `--match-head-commit` naming that commit. Only Renovate and Dependabot PRs pass without one |

A hook that fails to read its input allows the call, so a missing `jq` means no guard at all.

## What your repo provides

`review-loop` reads a `## Review` section in the repo's `AGENTS.md` or `CLAUDE.md`: the base branch, the gate and CI commands, the UI paths and the branches the loop refuses. `security-walk` reads the `## Security walk` section described [above](#security-walk). The repo's own instructions win over a convention of this plugin, but not over the walk's ban on production.

## Checking a change

The eval sandbox installs no dependencies, so this plugin does not load there on its own. Use the wrapper, which strips `dependencies` from a temporary copy:

```bash
claude plugin validate ./plugins/core --strict
bash scripts/test-core-hooks.sh
scripts/eval-plugin.sh core --threshold 0.8 --model sonnet --judge-model haiku
```

The `security-walk` cases build a small repo with a script and send requests from a shell, so they need two more flags. `--scaffold` runs each `fixture.sh` as you, on your machine, and `--allow-tools Bash` grants the shell. Without them the results mean nothing:

```bash
scripts/eval-plugin.sh core --case 'security-walk-*' --scaffold --allow-tools Bash --threshold 0.8 --model sonnet --judge-model haiku
```
