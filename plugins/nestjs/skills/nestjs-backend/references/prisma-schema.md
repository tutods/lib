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

## Generated values

- A client extension on `create`, a use case or a helper misses `createMany`, `upsert` and raw SQL. Put the generator in a SQL function and make it the column default: `code String @unique @default(dbgenerated("generate_code()"))`.
- Create the function and the default in a migration. `prisma db push` on an empty database fails, because only the migration creates the function.
- For a random code, the function draws again when the code is taken, with a limit on the tries. Keep the unique constraint: two inserts at the same moment can still draw the same code.

## Migrations

- Never edit or delete an applied migration. Add a new one.
- For custom SQL, generate with `prisma migrate dev --create-only`, edit that unapplied file, then apply it.
- When old and new code run at the same time during a deploy, or a rollback must work, split a rename or drop: add the new column and write both, copy the rows, read the new one, then drop the old one in a later deploy. A deploy that stops the app first can do it in one step.
