# nestjs

Conventions for NestJS backends that use Prisma.

```bash
/plugin install nestjs@tutods
```

## Skill

| Skill | Use it when |
| --- | --- |
| `nestjs-backend` | Writing, changing or reviewing controllers, guards, use cases, providers, DTOs, cron jobs, logging setup, Prisma schemas or migrations |

## What it covers

- Module architecture
- Authorization that denies by default
- Data integrity
- Validation at the HTTP boundary, and API docs
- Logging without personal data
- Prisma schema design

The skill holds the rules themselves.

## Checking a change

```bash
claude plugin validate ./plugins/nestjs --strict
claude plugin eval ./plugins/nestjs --trust-plugin --no-publish --threshold 0.8 --model sonnet --judge-model haiku
```
