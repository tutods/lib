# Prisma schema

## Naming and layout

- camelCase fields in Prisma, snake_case columns through `@map("...")`, and `@@map` for table names.
- With a multi-file schema, keep one file per domain and only `generator` and `datasource` in the main file.

## Soft delete

- Add soft-delete fields to a model as one set, the same set on every soft-deletable model.
- The shared read filter covers every field in the set.

## Partial uniqueness

- When a value must become reusable after soft delete, a plain `@unique` is wrong. Use a partial unique index over live rows.
- Prisma supports `where` on `@unique` and `@@unique` behind the `partialIndexes` preview feature. Check the installed version and the database support.
- Without it, leave out `@unique`, create the index with SQL in a migration, and add a one-line comment on the field saying where the constraint lives.
- Application pre-checks must use the same condition as the index.

## Migrations

- Never edit or delete an applied migration. Add a new one.
- For custom SQL, generate with `prisma migrate dev --create-only`, edit that unapplied file, then apply it.
- When old and new code run at the same time during a deploy, or a rollback must work, split a rename or drop: add the new column and write both, copy the rows, read the new one, then drop the old one in a later deploy. A deploy that stops the app first can do it in one step.
