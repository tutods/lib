---

name: security
description: Secrets and irreversible-command handling for any repo. Use when a task touches credentials, tokens, .env files or environment variables, runs destructive or remote shell commands, or runs a network or security command that an AI wrote.
license: MIT
---

# Security

## Secrets

- Secrets come from whatever the repo uses: a secret manager, a gitignored `.env`, or the shell environment. The repo's `AGENTS.md` or `CLAUDE.md` names which one. Follow it, and never swap one for another.
- Never commit a secret. Never print a value: not in a reply, a log, a test fixture, a generated script or a commit message.
- Read one variable by name. Never dump the environment (`env`, `printenv`, `set`).
- To check that a key exists, test for presence and print nothing.
- A secret read from the environment has no fallback value in code. A missing one fails at startup.
- Secret manager write commands can echo values. With Doppler, add `--silent` to `secrets set`, `upload` and `delete`, and list keys with `--only-names`.
- Scrub generated scripts for plaintext secrets before showing them.
- A local-scope MCP server config stores its keys in plaintext. The user adds those servers, never an agent session.
- `.env` files stay out of git. `.env.example` with empty values is fine.
- Read the environment object (`process.env` on the server, `import.meta.env` in a Vite client) in one schema-validated module per scope and import its typed object everywhere else. In NestJS that object is the validated config provider. Only public-prefixed values reach a client bundle.

Detail: [references/environment.md](references/environment.md) when adding a variable, a flag or a config module.

## Environment variables

- Parse and validate the environment once, in one module, at startup. The failure names every bad key. Code elsewhere reads the parsed object, never `process.env`.
- A blank string counts as absent.
- Parse a flag as `"true"` or `"false"` only. A coercion that treats any non-empty string as true turns `"false"` on. A security flag defaults to the value that claims nothing about the deployment.
- Decide per variable what an unset value does: refuse to boot, warn that a feature is degraded, or stay quiet. The test is whether the system is wrong without it or only worse.
- Only variables with the bundler's public prefix reach the client. They are baked in at build time, so a change needs a rebuild, and a secret never takes that prefix.
- A value reaches a container only when the service definition lists it, and a running process only after a restart.

## Irreversible commands

Ask before `rm -rf`, `git reset --hard`, `git clean`, a whole-tree `git checkout`, `git push --force`, and `DROP` or `TRUNCATE`. The `core` hooks prompt for these. Look at the target first.

## Remote access

Ask before every `ssh`, `scp`, `rsync` or remote command on a server, read-only ones included. A deploy approval does not cover it.

## Production

Never deploy to production, dispatch a deploy workflow, promote a build or write to a production bucket. Prove a production gate from its config. A production run is the user's to do.

## AI-written commands

Read a network or security command an AI wrote before running it with `sudo`. Verify flags, targets and what it deletes or opens.
