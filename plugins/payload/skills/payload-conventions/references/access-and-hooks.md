# Access and hooks

## Access

- Compose rules from named helpers (`isAdmin`, `adminOrOwn(field)`, `publishedOrOwn`).
- A public read is a deliberate, named rule that matches only public documents. It does not trim fields, so a field the public must not see needs the field-level access in the skill's Access control section.
- Anonymous reads of draft content are constrained to `_status: published`.
- `readVersions` queries need the `version.` prefix on field paths, so write a twin of the update rule.
- Restoring a version writes old field values back. Whoever may read versions of a sensitive global or collection can undo restricted settings, so restrict `readVersions` as tightly as `update`.
- A field the user cannot write is dropped without an error. Refuse the request in a hook or `validate` when silence would mislead.
- Omitted fields are filled from the stored document before hooks see the data. Do not treat a present value as one the user sent.
- Changing your own password or email should require the current password.

## Drafts

- With drafts on, the main row keeps the published content until the next publish. Public queries and search indexes read the main row.
- Over REST, a draft save needs `?draft=true`, on create and on update. `_status: 'draft'` in the body alone still runs full validation, so a missing required field is refused. The Local API takes `draft: true`.
- Unpublishing over a pending draft has a draft as `previousDoc`. Check the live row before the write if a side effect depends on it.
- Autosave arrives with `req.query.autosave`. It creates an empty draft on "Create new" and changes `updatedAt` on every tick, so optimistic concurrency checks must expect that.
- `updatedAt` moves on every save. Keep a separate field for an editorial "last updated" date.
- Publishing rules belong in a `beforeChange` hook or access function, so scheduled jobs and API calls obey them like the admin does.
- A rule that limits a role to drafts must also cover restoring a version: `restoreVersion` is its own operation in `beforeOperation`, separate from `update`.

## Hooks

- One responsibility per hook. A hook is deterministic: the same document and request give the same result, with no clock or random value read where the data could carry it.
- Derive values in `beforeValidate` or `beforeChange`, so no second write is needed.
- Avoid network calls inside the transaction unless the save depends on the answer.
- A failed write returns a clear editor-facing error with no internal detail.
- Cleanup that must hold for every delete path goes in `beforeDelete` or `afterDelete`, not in the admin UI.
- Nested Local API calls inside a hook pass `req`, so they join the transaction. A hook that writes its own collection sets a `context` flag and returns early on it.
- Namespace the `context` key, since every hook shares `context`.

## Server actions and endpoints

- A server action called from the admin starts with `payload.auth({ headers: await headers() })`, then checks the role the action needs, then writes with `overrideAccess: false` and `user`.
- It returns a discriminated result, `{ ok: true }` or `{ ok: false, message }`, and never throws to the client. The message the editor sees is a fixed sentence.
- An endpoint file parses params and body with a schema (400), checks `req.user` and the permission (401 or 403), calls the work in the owner's `helpers/` and maps the result. It holds no business logic.
- A public or expensive endpoint has a rate limit and a body size cap.
- A read that may miss uses `disableErrors: true` and handles `null`, where a missing record is expected.
- Log through `req.payload.logger` with a message and fields. Log the error's name and a stable code, never the whole error object, a request body or a credential.

## Auth and admin

- First-user registration stays open while the users collection is empty. Create the first admin server-side from the environment, close the route with a hook, remove the seed credentials, then make the CMS public.
- Any admin user can take over another's document lock. A lock is not access control.
- Draft preview uses a signed, short-lived token for one document, minted on click, with access still enforced. The response is `no-store` and `noindex`, with a strict referrer policy and no analytics.
- `cors` and `csrf` list only real origins, including the one the admin is served from. A missing port gives 401 on admin writes.
- The app secret is long and random.
- Machine ingest authenticates with a dedicated secret header compared in constant time, separate from user auth.
- `telemetry` and Gravatar avatars (`admin.avatar`, which sends an email hash) are on by default. Turn them off unless wanted.
