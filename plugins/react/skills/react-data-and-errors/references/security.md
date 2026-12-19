# Client security

- Enforce the `dangerouslySetInnerHTML` ban with the linter. Adding raw HTML rendering is an explicit decision that ships with a sanitizer.
- Render template output as text. Never disable a template engine's escaping for supplied data.
- Sanitize user-supplied URLs before using them as `href` or `src`. Allow `http:`, `https:`, `mailto:` and `tel:` by parsing with `new URL()` and checking `protocol`. Never pass `javascript:` or `data:` through. Links in user content get `rel="ugc nofollow noopener"`.
- A redirect target from the URL, such as `?next=` after sign-in, is a relative path on this site. Reject a value that starts with `//`, contains a scheme or does not start with `/`.
- A cookie session needs CSRF protection on every state-changing request: `SameSite=Lax` or `Strict` plus an origin check or a token. The framework's built-in protection counts.
- A `message` event handler checks `event.origin` against an allow list before reading `event.data`, and `postMessage` names its target origin, never `"*"`, when it sends anything private.
- Validate at every client trust boundary: URL params, form input, storage reads.
- Only variables declared in one env module reach the bundle. Adding one is a deliberate choice.
- Wrap storage calls in `try` and `catch`, because browsers can block storage.
- A third-party script, embed or tracker renders only behind a consent check, with a placeholder that says what will load. A consent value that is missing, malformed or unreadable counts as not granted.
- A server function, action or endpoint reads the session and checks the permission in its own body, before it reads or writes anything. A `beforeLoad` guard, a layout or middleware protects the page, not the endpoint behind it.

## TanStack Router

Skip unless the repo uses it.

- Check route permissions in `beforeLoad`, not in the component or loader.
- `beforeLoad` also runs on preload, so it has no side effects beyond throwing `redirect`.
- The guard shapes the UI. The endpoint still authorizes the request.
