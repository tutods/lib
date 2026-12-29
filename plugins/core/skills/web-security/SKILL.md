---
name: web-security
description: Application security rules for web apps and APIs. Use when writing or reviewing an endpoint, a public form, a server-side fetch of a URL, response headers, a third-party script or any feature that calls a model. Secrets and dangerous commands are the security skill.
license: MIT
---

# Web security

A feature that calls a model also follows [llm-features.md](references/llm-features.md).

## Input

- Validate at the server boundary and treat input as unknown until a schema has narrowed it.
- Every user-supplied string has a server-side maximum length.
- A state-changing request passes an `Origin` allowlist. An origin that never calls the API from a browser is in neither the CORS nor the CSRF list.
- User input never sets a mail `from`, `to`, `cc`, `bcc` or `replyTo`. Strip CR and LF from anything that reaches a header.
- A user-supplied `href` passes a scheme allowlist (`http`, `https`, `mailto`, `tel`). Render rich text as components, not as an HTML string.

## Rate limiting

- Take the client IP from a proxy header only when the origin is reachable through that proxy alone. Never take the first `X-Forwarded-For` entry. In production, a request without the trusted header is limited, not pooled into one shared bucket.
- An in-process limiter counts per replica: say so where it is configured.
- Its store is bounded and refuses new keys when full. Evicting live counters lets an attacker clear their own.
- Reserve the hit before the side effect, so concurrent requests cannot overspend. Release it only when the side effect certainly did not happen, and keep it on a timeout.
- One bucket per action, so a flood on one never locks out another.

## Public forms

- Layer a rate limit, a hidden honeypot field, a minimum fill time measured on the client's monotonic clock and, where spam justifies it, a single-use challenge. All checked on the server.
- A submission flagged as a bot (filled honeypot, failed challenge, too fast a fill) gets the same response as an accepted one, in timing as well as status, so the sender learns nothing.
- A rate limit hit by a real person gets a 429 with `Retry-After` and a plain message asking them to wait, because they need to know the message was not sent. Authenticated and API callers get the same 429.
- A failed send shows a fixed, generic message. Mail server responses, hosts, account names and stack traces never reach the client.

## Server-side fetches

A URL that a user or a model can influence needs: `https`, an allowlisted host or a public-IP check on the address actually connected to, no redirects, a timeout and a size cap. Check file types from the bytes, not from the name or the declared MIME type.

- Where the target is a known service, take a validated identifier from the input and build the URL yourself instead of fetching the submitted one.
- Apply the size cap to `Content-Length` before reading the body and again to the bytes read.
- Send a credential only to the host it belongs to, never to a sibling or a redirect target.

## Response headers

- Set the baseline in application code, on static files too: `X-Content-Type-Options`, `Referrer-Policy`, `Strict-Transport-Security`, `Permissions-Policy` and a frame rule (`frame-ancestors`).
- CSP with a nonce: a fresh nonce per request, and the HTML is `private, no-store`. A nonce in a directive disables `'unsafe-inline'` there. Under `'strict-dynamic'` the host list is ignored.
- A library that probes `eval` shows up as a violation. Turn the probe off (Zod: `z.config({ jitless: true })`, before any schema is built) instead of allowing `'unsafe-eval'`.

## Third parties and personal data

- A new third-party script or non-essential storage write needs a consent category and a consent version bump. Embeds load only after consent, with a static fallback.
- Withdrawing consent stops code that already ran, in every open tab. Removing the `<script>` tag does not: listeners and patched `history` methods live on. Reload the page unless the vendor documents a full stop.
- The version also bumps when a category is removed or its description changes what the reader is told.
- Validate the stored choice on every read. A malformed, outdated or expired one counts as undecided.
- A consent record holds no personal data and has a retention period. A failed write of that record never fails the reader's choice.
- Never log cookies, request bodies or credentials. Log a code, a status and a path.
