# Errors

## Taxonomy

A base `AppError` carries `code` (stable, machine-readable) and `status`. Throw subclasses, such as not found, upstream failure, configuration or rate limit. Add a class only when the status or the recovery path differs.

## Catching

- Catch `unknown`. Inside one process narrow with `instanceof AppError` or a typed guard such as `isAppError(error, code)`. Across a server function or HTTP boundary a class instance does not survive serialisation, so narrow on the stable `code` the response carries.
- Re-throw an `AppError` unchanged and wrap only raw errors:

```ts
function toUpstreamError(error: unknown, message: string): AppError {
  if (error instanceof AppError) {
    return error;
  }

  return new UpstreamError(message, { cause: error });
}
```

- Do not catch only to log and re-throw.
- A failed request throws. Do not return `{ error }` shapes.

## Reporting

- Log `code`, `status` and the cause's stack. Never log credentials, request bodies or the whole error object.
- Nothing internal reaches the client: no stack, SMTP or SDK response, internal URL or secret. Log it server-side and throw a clean error.
- Never attach a `cause` to an error that can reach the client. A transport that serializes own properties sends it, and it can leak internal URLs and responses. Keep `cause` only on errors that stay on the server.
- The message a visitor sees is a safe sentence in the site's language. Callers branch on `code`, never on `message`.
- If an HTTP client interceptor already toasts failures, a mutation adds no toast of its own unless the request opts out.
