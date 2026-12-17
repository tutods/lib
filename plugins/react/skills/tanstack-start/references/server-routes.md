# Server routes

```ts
export const Route = createFileRoute('/hooks/payments')({
  server: {
    handlers: {
      POST: async ({ request }) => {
        const body = await request.text();
        if (!isValidSignature(body, request.headers.get('x-signature'))) {
          return new Response(null, { status: 401 });
        }

        await handleEvent(JSON.parse(body));
        return new Response(null, { status: 204 });
      },
      ANY: () => new Response(null, { status: 405, headers: { Allow: 'POST' } }),
    },
  },
});
```

- A server route is an HTTP endpoint for callers outside the app, such as a webhook or a file download. Calls from the app itself use a server function, which handles serialization and validation (see [server-functions.md](server-functions.md)).
- It lives in the routes folder and is declared on `createFileRoute` through `server.handlers`, one function per HTTP method. A route file may hold both a server handler and a page.
- A method with no handler gets the app's HTML with status 200, not a 405. On a route with no page, add an `ANY` handler that answers 405; it runs only for methods without their own handler.
- Two files that resolve to the same path are an error. A route with a `server` property is an endpoint, whatever its name.
- `middleware` on `server` applies to every handler. A handler wrapped with `createHandlers` takes its own, which runs after the route-level ones. A pathless layout route puts middleware on a group of routes.
- The handler receives `request`, `params` and `context` (what middleware added) and returns a `Response`.
- Nothing validates or authenticates a request for you. Parse the body with a schema, and check who is calling before reading anything else.
- A webhook verifies its signature against the raw body, before parsing it, and compares in constant time. Answer with a bare status: no error detail goes back to the caller.
- The CSRF check described in the server functions reference is not stated for server routes. A route that takes a cookie session and writes checks `Origin` itself, or takes a token instead of a cookie.
- Keep the handler thin: parse, authorize, call a function of the feature, answer. Business logic does not live in the route file.
