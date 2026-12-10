# Module architecture

## Use cases

- Put each business operation in its own class with one `execute` method, under the module's `usecases/` folder, and inject it into the controller.
- Do not grow a `*.service.ts` with several business methods.
- Keep `*Service` for infrastructure that wraps a resource, such as a database client or a logger transport.
- A facade whose methods are one-line delegates to use cases is acceptable when many callers depend on it. It holds no logic.

## Module boundaries

- To share behaviour, list the specific use case in `exports`, and have the consumer import the module and inject it.
- Do not use `@Global()` to skip an import. Reserve it for cross-cutting infrastructure.

## Caching

- Query the database directly until profiling shows reads are a bottleneck or the team records a decision to cache.
- Choose in-memory or shared cache by deployment shape: in-memory state diverges across instances.
- Before adding a cache, list every operation that mutates the cached data and wire invalidation into all of them in the same change.
- Treat cached identity or permission data as security sensitive: a missed invalidation keeps revoked access alive until expiry.
