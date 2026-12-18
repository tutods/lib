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

```mermaid
flowchart LR
    A["Agent calls a tool"] --> B{"Payload CLI, database write<br/>or CMS write over MCP?"}
    B -- no --> OK(["Runs"])
    B -- yes --> C{"Target is local?"}
    C -- yes --> OK
    C -- no --> D(["Denied"])

    classDef stop stroke:#dc2626,stroke-width:2px
    class D stop
```

| Hook | Runs on | What it does |
| --- | --- | --- |
| `local-only-guard` | Bash and MCP create, update, delete and upload tools | Payload CLI and database writes reach a local database only. CMS writes over MCP reach a local CMS unless `PAYLOAD_MCP_LOCAL=1` is set on that machine |
| `new-migration-guard` | Write | Denies a hand-written migration file unless `PAYLOAD_HAND_MIGRATIONS=1` is set. Editing a generated one stays allowed |

## Checking a change

```bash
claude plugin validate ./plugins/payload --strict
bash scripts/test-payload-hooks.sh
claude plugin eval ./plugins/payload --trust-plugin --no-publish --threshold 0.8 --model sonnet --judge-model haiku
```
