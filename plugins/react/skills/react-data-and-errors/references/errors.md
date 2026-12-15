# Errors

## Taxonomy

A base `AppError` carries `code` (stable, machine-readable) and `status`. Throw subclasses, such as not found, upstream failure, configuration or rate limit. Add a class only when the status or the recovery path differs.

## Catching

- Catch `unknown`. Inside one process narrow with `instanceof AppError` or a typed guard such as `isAppError(error, code)`. Across a server function or HTTP boundary a class instance does not survive serialisation, so narrow on the stable `code` the response carries.
- Re-throw an `AppError` unchanged and wrap only raw errors. This helper is server-internal: at a server function boundary, log the cause and rethrow an error without it.

```ts
function toUpstreamError(error: unknown, message: string): AppError {
  if (error instanceof AppError) {
    return error;
  }

  return new UpstreamError(message, { cause: error });
}
```

- Do not catch only to log and re-throw.
- No empty `catch`. A swallowed failure needs a body that handles it, such as setting an error state the interface shows.
- A failed request throws. Do not return `{ error }` shapes.

## Reporting

- Log `code`, `status` and the cause's stack. Never log credentials, request bodies or the whole error object.
- Nothing internal reaches the client: no stack, SMTP or SDK response, internal URL or secret. Log it server-side and throw a clean error without a `cause`, because a transport that serializes own properties sends it. Keep `cause` only inside server-only code.
- The message a visitor sees is a safe sentence in the site's language.
- Where the repo already has an error tracker, an unexpected error is reported to it once, at the error boundary or the server boundary, with its `code`. Never add a tracker unasked.
- If an HTTP client interceptor already toasts failures, a mutation adds no toast of its own unless the request opts out.
