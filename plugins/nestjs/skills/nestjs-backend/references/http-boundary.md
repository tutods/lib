# HTTP boundary

## Validation

- Run every `@Param`, `@Query` and `@Body` through a validation or parse pipe.
- Query values are strings: `@Query('force') force = false` receives `'false'`, which is truthy and takes the destructive branch.
- Parse booleans explicitly (`ParseBoolPipe`, or `z.stringbool()` with Zod).
- Validate id format (`ParseUUIDPipe` or equivalent) before it reaches the database.
- When the body schema depends on another input, validate that input first, then validate the body in the handler and fail with a stable error code.

## Status and verbs

- `PATCH` for partial field updates. `POST` for actions that trigger a transition.
- `DELETE` returns 204 with no body, on sub-resources too.
- A 204 handler is typed `Promise<void>` and returns nothing: the body is dropped.
- Branches that need different status codes or response shapes belong in different routes.
- Do not keep two routes for one operation: their checks drift apart.

## Responses

- Return a response class instance. `ClassSerializerInterceptor` applies `@Exclude()` to instances (or to the type set with `@SerializeOptions`), not to plain objects, so a spread database row leaks every column.
- Make sure the response type includes what the endpoint changed. A type that excludes that field hides whether the action worked.

## API docs completeness

- Request body schema on every write endpoint, generated from the validation schema where possible. A description with no schema is not documentation.
- Success response body, including on endpoints mostly watched for failure.
- Every path and query param.
- Every error status and error code the handler can produce, including 401 and 403.
- For uploads, declare the binary field as well as `multipart/form-data`.
