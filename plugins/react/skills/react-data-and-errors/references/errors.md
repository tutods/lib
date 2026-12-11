# Errors

## Taxonomy

A base `AppError` carries `code` (stable, machine-readable) and `status`. Throw subclasses, such as not found, upstream failure, configuration or rate limit. Add a class only when the status or the recovery path differs.

## Catching

- Catch `unknown`. Inside one process narrow with `instanceof AppError`. Across a server function or HTTP boundary a class instance does not survive serialisation, so narrow on the stable `code` the response carries.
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
- Check what your transport serializes: a `cause` sent to the client can leak internal URLs and responses.
- If an HTTP client interceptor already toasts failures, a mutation adds no toast of its own unless the request opts out.
