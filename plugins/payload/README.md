# payload

Conventions and pitfalls for Payload CMS 3 projects, with two guards that keep an agent away from a database or CMS that is not local.

```bash
/plugin install payload@tutods
```

Needs `jq` for the hooks.

## Skill

| Skill | Use it when |
| --- | --- |
| `payload-conventions` | Adding or changing a collection, global, field, block, access rule, hook, endpoint, admin component, MCP tool or migration, or reviewing such a diff |

It complements the upstream `payload` skill, which documents the APIs. This one covers how to use them without the known mistakes.

## Guards

![A tool call that is not a Payload CLI command, a database write or a CMS write runs. One that is runs only when its target is local, and is denied otherwise](../../docs/diagrams/payload-guards.svg)

| Hook | Runs on | What it does |
| --- | --- | --- |
| `local-only-guard` | Bash and MCP create, update, delete and upload tools | Payload CLI and database writes reach a local database only. CMS writes over MCP reach a local CMS unless `PAYLOAD_MCP_LOCAL=1` is set on that machine. It asks when the first write it detects is behind a secrets wrapper, see [Doppler lookup](#doppler-lookup) |
| `new-migration-guard` | Write | Denies a hand-written migration file unless `PAYLOAD_HAND_MIGRATIONS=1` is set. Editing a generated one stays allowed |

### Doppler lookup

When the first Payload write the hook detects in a command is behind a secrets wrapper (`doppler`, `dotenv`, `infisical`, `op`), the hook asks, because it cannot see the address. With `PAYLOAD_DOPPLER_LOOKUP=1` it looks up that address in Doppler, so an unattended session does not stop when the database is local. It is off by default. Turn it on in `.claude/settings.local.json`, or in `~/.claude/settings.json` for every project:

```json
{ "env": { "PAYLOAD_DOPPLER_LOOKUP": "1" } }
```

The hook runs `doppler secrets get` for `DATABASE_URI`, `DATABASE_URL` and `POSTGRES_URL` in the directory the command runs in, and never prints the values. Doppler has to hold at least one of the three. For a name it does not hold, the hook uses the value from its own environment. When at least one address is found and all are local, the hook stays silent and your other permission rules still apply. When at least one is found and none is local, it denies the write. `PAYLOAD_LOCAL_HOSTS` sets which hosts count as local.

The lookup covers these forms, alone or joined with `&&`, `;` or a new line, with an optional `2>&1` and `| tail` or `| head` at the end. `migrate` stands for any write the hook guards (`migrate`, `migrate:down`, `migrate:fresh`, `migrate:refresh`, `migrate:reset`, `jobs:run`, `jobs:handle-schedules` and `run`), with plain arguments:

- `doppler run -- payload migrate`, also through `npx`, `bunx` or `pnpm exec`
- `doppler run -- pnpm payload migrate`, also with `yarn` or `bun`, when that directory's `package.json` has no `prepayload` or `postpayload` script, and its `payload` script is absent or is exactly `payload`, optionally after `cross-env` and `NODE_OPTIONS=--no-deprecation`

A detected write behind `doppler` keeps the prompt when the hook cannot confirm the address:

- the command has a Doppler flag, such as `-c` or `-p`, or a `pnpm --filter`
- there is a `cd`, a variable assignment, quotes or any other command in the same call
- the write runs through a `migrate` or `migrate:*` package script, such as `pnpm migrate`
- the `package.json` cannot be read, for the `pnpm payload` form
- Doppler holds none of the three names, or holds an empty or restricted value for one
- the addresses disagree
- a name is missing from both Doppler and the environment, and a dotenv file that Payload can load (`.env`, `.env.local`, `.env.production` and the like) sets it in that directory or a parent, or cannot be read
- the lookup fails or takes over 3 seconds
- the machine has no `timeout` or `gtimeout` (`brew install coreutils`)

With the setting on, the hook also checks every write it detects in a command that has several. A visible address that is not local, set on a write outside a wrapper, denies the whole command. If one of the writes cannot be confirmed, the command asks.

#### What the lookup does not see

- Only the three names above are looked up. Leave the setting off when your Payload config reads its address from another variable.
- Among package scripts that wrap a write, only `migrate` and `migrate:*` (`down`, `fresh`, `refresh`, `reset`) are detected. Scripts with other names are not checked, with the setting on or off.
- The hook sees the environment Claude Code started with. A `doppler` alias or function, direnv, or a shell profile or session env file that sets `DOPPLER_CONFIG`, `DOPPLER_PROJECT` or another `DOPPLER_*` variable can change what the command uses without the hook seeing it. Leave the setting off on a machine that has one of these.

## Checking a change

```bash
claude plugin validate ./plugins/payload --strict
bash scripts/test-payload-hooks.sh
claude plugin eval ./plugins/payload --trust-plugin --no-publish --threshold 0.8 --model sonnet --judge-model haiku
```
