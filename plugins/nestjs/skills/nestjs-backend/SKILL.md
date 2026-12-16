---

name: nestjs-backend
description: Conventions for NestJS backends using Prisma, covering module architecture, deny-by-default authorization, data integrity, HTTP boundary validation and API docs, logging without PII, and Prisma schema design. Use when writing, changing or reviewing controllers, guards, use cases, providers, DTOs, cron jobs, logging setup, Prisma schemas or migrations.
license: MIT
---

# NestJS backend

Apply the checklist for the area you touch, and read its reference before writing or reviewing code there. If the repo documents a different convention, follow the repo and say where it differs.

Upstream NestJS and Prisma skills exist for framework APIs; install them with `npx skills`.

## Module architecture

Read [references/architecture.md](references/architecture.md) when adding a module, a provider, a cross-module dependency or a cache.

- One use case class per business operation. `*Service` is for infrastructure wrappers.
- Export the specific providers other modules need. Reserve `@Global()` for true infrastructure.
- No cache without a measured need. Every write path invalidates.

## Authorization

Read [references/authorization.md](references/authorization.md) when adding a route, guard, policy or role.

- One enforcement mechanism across all controllers.
- Deny by default: a route with no declared policy is rejected.
- No inline permission checks in handlers as a substitute for the policy.
- Guards never decide from `req.body`.

## Data integrity

Read [references/data-integrity.md](references/data-integrity.md) when writing state transitions, transactions, unique fields, soft delete or cron jobs.

- State-dependent writes put the expected state in `where` and check the affected count.
- No network or storage I/O inside a transaction.
- Unique fields have a database constraint, and violations map to a stable error code.
- Writes that must not be lost are awaited.

## HTTP boundary

Read [references/http-boundary.md](references/http-boundary.md) when adding or changing an endpoint, DTO or API docs.

- Validate every `@Param`, `@Query` and `@Body` before the handler uses it.
- A 204 handler returns `Promise<void>`.
- Responses are explicit response types, never raw database rows.
- API docs cover request, success response, every param and every error status.

## Logging and PII

Read [references/logging.md](references/logging.md) when adding log lines, audit records, redaction rules or encrypted fields.

- No `console.*`.
- No PII, tokens or secret-bearing URLs in logs.
- Values encrypted at rest never land in plaintext in logs or audit records.

## Prisma schema

Read [references/prisma-schema.md](references/prisma-schema.md) when editing a schema or creating a migration.

- camelCase in Prisma, snake_case in the database through `@map` and `@@map`.
- Uniqueness that ignores soft-deleted rows is a partial unique index.
- A generated value every row needs, such as a short code, is a database column default, never a client extension or use case code.
- Never edit an applied migration.
