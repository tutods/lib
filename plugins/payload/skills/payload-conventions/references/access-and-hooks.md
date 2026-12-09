# Access and hooks

## Access

- Compose rules from named helpers (`isAdmin`, `adminOrOwn(field)`, `publishedOrOwn`).
- Anonymous reads of draft content are constrained to `_status: published`.
- `readVersions` queries need the `version.` prefix on field paths, so write a twin of the update rule.
- Restoring a version writes old field values back. Whoever may read versions of a sensitive global or collection can undo restricted settings, so restrict `readVersions` as tightly as `update`.
- A field the user cannot write is dropped without an error. Refuse the request in a hook or `validate` when silence would mislead.
- Omitted fields are filled from the stored document before hooks see the data. Do not treat a present value as one the user sent.
- Changing your own password or email should require the current password.

## Drafts

- With drafts on, the main row keeps the published content until the next publish. Public queries and search indexes read the main row.
- Unpublishing over a pending draft has a draft as `previousDoc`. Check the live row before the write if a side effect depends on it.
- Autosave arrives with `req.query.autosave`. It creates an empty draft on "Create new" and changes `updatedAt` on every tick, so optimistic concurrency checks must expect that.
- `updatedAt` moves on every save. Keep a separate field for an editorial "last updated" date.
- Publishing rules belong in a `beforeChange` hook or access function, so scheduled jobs and API calls obey them like the admin does.

## Hooks

- One responsibility per hook.
- Derive values in `beforeValidate` or `beforeChange`, so no second write is needed.
- Avoid network calls inside the transaction unless the save depends on the answer.
- A failed write returns a clear editor-facing error with no internal detail.
- Cleanup that must hold for every delete path goes in `beforeDelete` or `afterDelete`, not in the admin UI.
