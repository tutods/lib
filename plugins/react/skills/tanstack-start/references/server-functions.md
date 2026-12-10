# Server functions

```ts
const getItemById = createServerFn({ method: 'GET' })
  .validator(itemInputSchema)
  .handler(async ({ data }) => findItem(data.id));

export { getItemById };
```

- Never read `data` without a validator.
- Start adds its CSRF check for server functions only when the app has no `src/start.ts`. A custom start file adds `createCsrfMiddleware` itself. Requests without `Sec-Fetch-Site` are checked by `Origin` or `Referer`, so when the server sees `http://` behind a TLS-terminating proxy, set its `origin` option to the public origin.
- One server function per file, exported through the feature like any other symbol.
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

Keep modules that read server env or create clients with secrets in `.server.ts` files, behind one facade.
