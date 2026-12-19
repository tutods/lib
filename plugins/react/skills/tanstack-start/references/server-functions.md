# Server functions

```ts
const getItemById = createServerFn({ method: 'GET' })
  .validator(itemInputSchema)
  .handler(async ({ data }) => findItem(data.id));

export { getItemById };
```

- Never read `data` without a validator.
- Start adds its CSRF check for server functions only when the app has no `src/start.ts`. A custom start file adds `createCsrfMiddleware` itself. Requests without `Sec-Fetch-Site` are checked by `Origin` or `Referer`, so when the server sees `http://` behind a TLS-terminating proxy, set its `origin` option to the public origin.
- A server function is never defined inside a route file or a component file. It lives in its feature, one function per file by default, or in one `api.ts` per feature when the repo prefers that. Routes import it.
- A function the whole app uses, such as site settings, lives in `src/api/`.
- The handler reads the session and checks the permission itself before it reads or writes. A route's `beforeLoad` guard shapes the page and does not run when the function is called directly.
- `strict` stays at its default. Fix a returned shape that fails the check instead of opting out. The one exception is a function that returns CMS or SDK documents whose generated types fail the serializable check: it sets `strict: { input: true, output: false }`, and the repo's docs state that reason once.
- A missing record throws the app's not-found error, an `AppError` with code `NOT_FOUND`. Never import `notFound` from the router here: the loader maps the error (see [loaders.md](loaders.md)).
- No `try` and `catch` that only re-throws.
- Mutations answer failures with a safe public message. Diagnostics stay on the server.
- Start serializes thrown errors into the response. Log a transport or SDK error on the server instead of attaching it as `cause`.
- For a non-500 status such as 429, call `setResponseStatus` (and `setResponseHeader` for `Retry-After`) from `@tanstack/react-start/server` before throwing.
- On a public anonymous form, a submission flagged as a bot (filled honeypot, failed challenge) is answered exactly like an accepted one, so the sender learns nothing.
- A rate limit hit by a real session is different: answer 429 with a plain message asking the person to wait, because they need to know the message was not sent.

## Execution boundaries

| Function             | Use for                                                        |
| -------------------- | -------------------------------------------------------------- |
| `createServerFn`     | Server logic callable from the client                          |
| `createServerOnlyFn` | Code that must never run in the browser, such as secret access |
| `createClientOnlyFn` | Browser APIs that must not run during server rendering         |
| `createIsomorphicFn` | One operation with a different implementation per side         |

- `createServerOnlyFn` throws when called from the browser, so it guards database connections and secret access. Use it for the code a server function calls, not as a replacement for the server function.

Keep modules that read server env or create clients with secrets in `.server.ts` files, behind one facade. A `.server.ts` module is imported only from another `.server.ts` module, a `createServerFn` handler or a route's `server.handlers`. A component, hook or loader that needs its result calls a server function.

## Caching

- A server-side fetcher cached by key builds the key as `domain:entity:qualifier` and includes every parameter that changes the result, so one visitor's filter is never served to another.
- Revalidation purges by key prefix, so a webhook drops every key of an entity at once, for example `blog` for `blog:list:1` and `blog:post:<slug>`.
- If the repo caches server fetchers, a miss is never cached: throw the not-found error inside the cached callback so the miss is not stored.
- Writes never use the cache.
