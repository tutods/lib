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
- `strict` stays at its default, as `SKILL.md` says. Fix a returned shape that fails the check instead of opting out.
- No `try` and `catch` that only re-throws.
- Mutations answer failures with a safe public message. Diagnostics stay on the server.
- Start serializes thrown errors into the response. Log a transport or SDK error on the server instead of attaching it as `cause`.
- For a non-500 status such as 429, call `setResponseStatus` (and `setResponseHeader` for `Retry-After`) from `@tanstack/react-start/server` before throwing.
- Public anonymous forms are the exception: answer a throttled or bot submission exactly like an accepted one.

## Execution boundaries

| Function             | Use for                                                        |
| -------------------- | -------------------------------------------------------------- |
| `createServerFn`     | Server logic callable from the client                          |
| `createServerOnlyFn` | Code that must never run in the browser, such as secret access |
| `createClientOnlyFn` | Browser APIs that must not run during server rendering         |
| `createIsomorphicFn` | One operation with a different implementation per side         |

- `createServerOnlyFn` throws when called from the browser, so it guards database connections and secret access. Use it for the code a server function calls, not as a replacement for the server function.

Keep modules that read server env or create clients with secrets in `.server.ts` files, behind one facade.

## Caching

- A server-side fetcher cached by key builds the key as `domain:entity:qualifier` and includes every parameter that changes the result, so one visitor's filter is never served to another.
- Revalidation purges by key prefix, so a webhook drops every key of an entity at once, for example `blog` for `blog:list:1` and `blog:post:<slug>`.
- If the repo caches server fetchers, a miss is never cached: throw `notFound()` inside the cached callback so the miss is not stored.
- Writes never use the cache.
