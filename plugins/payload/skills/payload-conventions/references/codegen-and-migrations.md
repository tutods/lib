# Codegen and migrations

## Generated files

| File               | Source                  | Command                         |
| ------------------ | ----------------------- | ------------------------------- |
| `payload-types.ts` | collections and globals | `payload generate:types`        |
| `importMap.js`     | admin component paths   | `payload generate:importmap`    |
| `migrations/*`     | database schema         | `payload migrate:create <name>` |
| `app/(payload)/**` | Payload scaffolder      | leave as is, except the hand-written admin stylesheet (`custom.scss` or `custom.css`) |

- A hand edit passes typecheck and is lost at the next regeneration. Change the source.
- One types file is the source of truth. If another app consumes it, set `typescript.outputFile` there instead of copying.

## Migrations

- Commit the `.ts` file, the `.json` snapshot and `migrations/index.ts` together with the collection change.
- A field without a migration compiles and then fails at runtime on every read of that collection.
- Generate migrations; do not write one from scratch. The plugin's hook denies creating a new migration file. A repo that writes them by hand on purpose sets `PAYLOAD_HAND_MIGRATIONS=1` in the `env` of its committed `.claude/settings.json`. Two reasons hold up: `migrate:create` asks about renames through a prompt that needs a real terminal, so an agent cannot answer it, and a generated file can bundle unrelated changes that would have to be cut out by hand. A migration written by hand needs its `.json` snapshot too, because the next `migrate:create` diffs against the latest snapshot and would bundle the missing change into its own file.
- Edit a generated migration only to fix generator statement order or to add data steps around the DDL so rows survive, and run it on a throwaway database.
- Check `down` before relying on it: removing an enum value fails while rows still use it.
- When a migration drops stored values, archive them first, and keep `down` from overwriting later edits.
- When old and new code run at the same time during a deploy, or a rollback must work, split a rename or drop: add the new column and write both, copy the rows, read the new one, then drop the old one in a later deploy. A deploy that stops the app first can do it in one step.
- Dev `push` leaves a `batch: -1` row in `payload-migrations`. `migrate` then asks for confirmation and exits 0 without it, so an unattended deploy skips migrations and looks successful. Never push to a database that migrations deploy to.
- With more than one replica, migrate-on-boot races and `jobs.autoRun` cron runs on each. Migrate in a release step and gate cron with `shouldAutoRun`.

## Drift checks

- Types: regenerate in CI, then `git diff --exit-code` on the types file.
- Schema: fail CI when `migrate:create` would produce statements. Make sure the check writes nothing.

## Environment

- `generate:*` and `migrate:create` import the config, so required environment variables must be set. They need no live database; `migrate` does.
- Validate the environment at config load and fail on a missing variable.
- Admin route moves can leave stale paths in `.next`. Delete that folder when typecheck reports files that no longer exist.
