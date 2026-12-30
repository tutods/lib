# MCP server

Rules for exposing Payload to AI clients with `@payloadcms/plugin-mcp`. The plugin behaviour below was read in 3.95.0, unless a section names another version. Recheck it against the installed version.

## Identity and permissions

- A key acts as its owner. Built-in tools pass the owner with `overrideAccess: false`. A custom tool has to do that itself.
- Collection operations are off on a new key. Checkboxes for custom tools, resources and prompts are **on**. Set their `defaultValue: false` through `overrideApiKeyCollection`, and `DEFAULT false` on the migrated column, otherwise existing Postgres keys gain every new tool.
- Update on a collection or global lets the key change every document there that its owner can, within the write rules below.
- If the keys UI offers a select-all, keep delete out of it.
- Expose the fewest collections and operations that work. Users and end-user submissions stay unexposed without a recorded decision.

## Writes

Enforce these in a hook or access function for `req.payloadAPI === 'MCP'`, not in the tool description.

- On draft collections, save drafts and refuse publishing.
- A collection without drafts writes live. Keep it read-only unless live writes are intended.
- Require an `id` on update and delete, so `where` bulk operations are refused.
- Force `overrideLock: false`. The built-in update tool defaults it to `true`.
- Drop client `createdAt` and `updatedAt`.
- Limit delete to documents that were never published.
- Built-in tools report a refused or failed call as text without `isError`. Read the text before assuming a write happened.

## Batches

Read in 3.97.0.

- Every call in a JSON-RPC batch gets the same `req`, custom tools included, unless the tool creates its own. The calls run concurrently.
- Overlapping writes share the transaction the first one opened, so one failure can roll back a sibling that still reports success. A read beside a write, even one that succeeds, can also clear `req.transactionID`. Either way, a write can be lost or left half saved without an error.
- Refuse the whole batch when it holds a tool that writes on the shared `req`:
  - `create`, `update` or `delete` plus the slug in PascalCase, globals included (`updateBlogPosts` for `blog-posts`);
  - the experimental `runJob`, `unlock` and `forgotPassword`;
  - a custom write tool, until it creates its own request.
- With localization on, refuse every batch, reads included: the calls overwrite each other's `req.locale` and `req.fallbackLocale`, so one can return another's language.
- Refuse in `overrideAuth`, because hooks and access functions see one operation and never the batch. Run the default key check first. Then, on POST only, read the body from `req.clone()`, since the handler still needs the original stream. To refuse, throw `new APIError(message, 400)`.
- Give each custom write tool its own request with `createLocalReq`, and set `payloadAPI` to `'MCP'` on that request so the write rules still apply. Pass `createLocalReq` the user, never the shared `req`: it changes and returns the `req` it is given.

## Upload tool

- Check the owner's create access with `executeAccess` before downloading or decoding anything.
- Decide the type from the bytes. Cap pixels from the header before decoding.
- Enforce your own byte limit: the Local API skips `upload.limits.fileSize`.
- Run uploads one at a time and cap how many may wait.
- Pass the file, never `filename` and `url` in `data`: without a file, Payload fetches that URL itself.
- Fetching a client URL: https only, a public IP on the address actually connected to, no redirects, a timeout and a size cap. The `web-security` skill of the `core` plugin has the detail, when that plugin is installed.
- Failures set `isError: true` and never echo addresses, response bodies or internal errors.

## Redaction

- Strip linked user data from responses at any depth with `overrideResponse` on every collection and global that can reach users.
- A `where` or `sort` on a linked field can still probe the value. Redaction hides the value, not the match.

## Keys and upgrades

- Never rename the `payload-mcp-api-keys` slug. Both MCP auth and the exclusion from REST and GraphQL key auth depend on it.
- A key belongs to one person and is never shared, since it acts as its owner.
- Delete a user's keys with the user. Revoke a leaked key at once.
- Tool input schemas are compiled with the TypeScript JS API. A `Schema conversion failed` warning means create and update lose their document fields. After upgrading the plugin, TypeScript or zod, compare `tools/list`.

## Editing a document over MCP

For an agent changing content in a CMS, production included:

1. Read the latest draft (`draft: true`) and note its `updatedAt`. An earlier read in the same session may be stale.
2. Show the full new text and get a yes for it.
3. Read `updatedAt` again just before saving. If it moved, stop and merge the other edit first.
4. Save exactly the approved text, with `draft: true` on a collection with drafts: the built-in create and update tools default to `draft: false`, a live write. Send each write call as its own request, never in a JSON-RPC batch. A correction found while saving goes back to the user before the write.
5. Send a rich text or array field whole, with its block and row ids kept. An update replaces the field, it does not merge it.
6. Read back every field you wrote, with `draft: true` again, and compare it with the approved text. A success message is not proof.

What a server refuses depends on its tool schemas and its own rules. Read the exposed schema before a call and the response after it:

- If a server rejects `null` in an optional rich text field inside an array row, omit the key only when the approved value is empty and the schema permits omission. Check in the read-back that the field is empty.
- Check the upload tool's schema before sending a file. If it accepts bytes, send the file contents. Keep local paths private and never publish a file to obtain a URL. If the schema offers no way to send the file, use the signed-in Admin form only where the project's write rules allow it and the user approves that file and target CMS. Report a permission refusal to the user.
- A project may refuse a media delete while an older saved version of a document still uses the file. The refusal names what uses it and the way through, when the project has one. Tell the user and never retry the same call.

## Client side

The plugin's hook checks Payload CLI writes and MCP tools named `create*`, `update*`, `delete*` or `upload*` followed by a capital letter (`createPosts`, not `create_pull_request`, so other vendors' snake_case tools are never touched), and refuses a server whose `/api/mcp` URL is not local. It asks when the server is defined in no config scope. It guards accidents only: access rules and key permissions are the real limit.

- `PAYLOAD_LOCAL_HOSTS` names extra local hosts such as a compose service.
- `PAYLOAD_MCP_PREFIX` narrows the check to one server's tool names, for example `mcp__cms__`.
- `PAYLOAD_MCP_LOCAL=1` switches the MCP check off and leaves the CLI and database checks on. A launcher whose servers are all local sets it on that one command.
- To manage production content, set it in the gitignored `.claude/settings.local.json` of that machine, never in a shell profile or a committed file. Add the production server in local scope under a name of its own, write to it only when the user asks for that change, and rely on the server's write rules and key permissions.
- Local-scope MCP config stores the key in plaintext. The user adds it in their own terminal, never an agent session, and never in a committed `.mcp.json`.
