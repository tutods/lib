# Environment variables

## One module

- Each app or package reads `process.env` in exactly one module. It parses the environment once with a schema and exports a typed object. Everything else imports that object.
- A missing or malformed value fails at startup and names every failing key, instead of surfacing later as an `undefined` deep inside a request.
- Exceptions: the build-time `NODE_ENV` flag, and standalone scripts that run outside the app's boot path.
- A repo may split the module by scope, for example a server module and a public one. The rule stays the same: one parse per scope, no `process.env` elsewhere.

## Secrets and defaults

- A secret has no fallback value. It is required (non-empty), or optional with an empty default that switches its feature off.
- A non-secret setting, such as a base URL or a rate limit, may default.
- A blank string counts as absent, so an empty interpolation does not reach a URL check.
- A missing-variable failure is a configuration problem. Never answer it with a committed `.env`, a hardcoded value or a "just for local" default.
- Secrets come from the repo's secrets manager, never from a committed file.

## Required, warned or quiet

Decide per variable whether the system is wrong without it or only worse.

- Required: the app cannot work. Fail at startup. A variable that is required only in production fails there and nowhere else.
- Warned: an unset value degrades a feature. Log it so the gap shows in the logs.
- Quiet: unset is a valid choice, such as an optional analytics key. Add a variable here only when not setting it is a defensible answer.

## Flags

- Never `z.coerce.boolean()` or `Boolean(value)`: every non-empty string is truthy, so `"false"` would enable the flag.
- Accept the strings `true` and `false` only and fail on anything else.
- A security-relevant flag defaults to the value that makes no claim about the deployment.

## Reaching the client

- Only values with the framework's public prefix reach the browser bundle. They are public by definition: never put a secret behind that prefix.
- Public values are baked in at build time. Setting one at runtime has no effect: rebuild.
- A module that both the server and the browser import requires a server-only secret only when running on the server.
- Loaders and other code that runs on both sides never read a secret. Put that work in a server-only function.

## Changes

Values load when the process starts. After changing one, restart the process or redeploy.
