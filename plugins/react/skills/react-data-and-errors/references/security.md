# Client security

- Enforce the `dangerouslySetInnerHTML` ban with the linter. Adding raw HTML rendering is an explicit decision that ships with a sanitizer.
- Render template output as text. Never disable a template engine's escaping for supplied data.
- Sanitize user-supplied URLs before using them as `href` or `src`. Links in user content get `rel="ugc nofollow noopener"`.
- Validate at every client trust boundary: URL params, form input, storage reads.
- Only variables declared in one env module reach the bundle. Adding one is a deliberate choice.
- Wrap storage calls in `try` and `catch`, because browsers can block storage.

## TanStack Router

Skip unless the repo uses it.

- Check route permissions in `beforeLoad`, not in the component or loader.
- `beforeLoad` also runs on preload, so it has no side effects beyond throwing `redirect`.
- The guard shapes the UI. The endpoint still authorizes the request.
