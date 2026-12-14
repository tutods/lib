# Environment variables

## One module

- Each app or package reads the environment object (`process.env` on the server, `import.meta.env` in a Vite client) in one module per scope, for example a server module and a public one. It parses once with a schema and exports a typed object. Everything else imports that object. A missing or malformed value fails at startup and names every failing key.
- In Next.js the public module names each public variable literally (`process.env.NEXT_PUBLIC_X`). The bundler inlines only literal references, so parsing the whole `process.env` in browser code gets nothing. A Vite client may parse `import.meta.env` as one object.
- Exceptions: `NODE_ENV` or the bundler's mode flag, a bundler or framework config file that loads before the env module (say why in a one-line comment), and standalone scripts outside the app's boot path.
- In NestJS, validate in `ConfigModule.forRoot({ validate })` and treat the injected `ConfigService` as the typed object.

## Secrets and defaults

- A secret is required (non-empty), or optional with an empty default that carries no usable value and switches its feature off. A non-secret setting, such as a base URL or a rate limit, may default.
- A blank value counts as absent for strings, flags and numbers, and the default applies after that. An empty interpolation never reaches a URL check.

## Required, warned or quiet

- Required: the app cannot work. Fail at startup. A variable required only in production fails at startup in production only. Where a framework build imports the module with `NODE_ENV=production`, that check fails the build: inject the variable at build time or skip the check in the build step, and the repo says which.
- Warned: unset degrades a feature. Log it so the gap shows.
- Quiet: unset is a valid choice, such as an optional analytics key.

## Flags

- Never `z.coerce.boolean()` or `Boolean(value)`: every non-empty string is truthy, so `"false"` would enable the flag.
- Accept the strings `true` and `false` only and fail on anything else.
- A security-relevant flag defaults to the value that makes no claim about the deployment.

## Reaching the client

- Only values with the framework's public prefix reach the browser bundle. They are public by definition: never put a secret behind that prefix.
- Public values are baked in at build time. Setting one at runtime has no effect: rebuild.
- A module that both the server and the browser import guards server-only secrets behind a server check, or server and public parsing live in separate modules.

Values load when the process starts: restart or redeploy after changing one.
