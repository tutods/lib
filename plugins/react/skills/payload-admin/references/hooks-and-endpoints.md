# Hooks, endpoints and access

## Hooks

- A hook used by one collection lives in that collection's `hooks/` folder. One used by two or more lives in the shared `hooks/` folder.
- A file that derives a field value is prefixed `auto-`: `auto-slug.ts` exports `autoSlug`. A file without the prefix does something else, such as `revalidate-cache.ts`.
- A hook that needs configuration is a factory that returns the typed hook:

```ts
function autoSlug(sourceField: string): CollectionBeforeValidateHook {
  return ({ data }) => {
    if (!data || data.slug) {
      return data;
    }

    return { ...data, slug: slugify(String(data[sourceField] ?? '')) };
  };
}

export { autoSlug };
```

- Payload does not tell a hook that a save is an autosave. Read the request's `autosave` query value in one helper, and skip work that should only run on a real save.
- A failed write is never hidden. Throw an error the editor can read, with no credential or internal service detail in it.

## Preventing recursion

```ts
const SKIP_KEY = 'myFeature.skipSync';

const syncAfterChange: CollectionAfterChangeHook = async ({ context, doc, req }) => {
  if (context[SKIP_KEY]) {
    return doc;
  }

  await req.payload.update({
    collection: 'posts',
    id: doc.id,
    data: { syncedAt: new Date().toISOString() },
    context: { [SKIP_KEY]: true },
    req,
  });

  return doc;
};
```

## Endpoints

An endpoint file does these steps in order and holds no business logic:

1. Parse the route params and the body with a schema. Answer 400 on failure.
2. Check `req.user` and the permission. Answer 401 or 403.
3. Call the work, which lives in the owner's `helpers/` folder.
4. Map the result. An expected error maps to its own status and message. Anything else is logged and answered with a fixed message and a 5xx status.

- It lives in the owner's `endpoints/` folder and is registered from that collection's config, or from the root config for a feature no collection owns.
- The file drops the role word and the export adds it: `endpoints/review.ts` exports `reviewEndpoint`.
- An endpoint a machine calls checks a secret from a header in constant time, and answers 403 with no detail.
- A public or expensive endpoint has a rate limit and a body size cap.

## Access

- Every predicate lives in one module and is named for what it allows: `isAdmin`, `isEditorOrAbove`, `isAuthenticated`, `adminOrOwn(field)`.
- A predicate that returns a query constraint is preferred over one that loads the document to decide.
- A read that may miss uses `disableErrors: true` and handles `null`, where a missing record is expected.

## Errors and logging

- Throw Payload's own errors from hooks and endpoints, such as `APIError` with a status or `Forbidden`.
- Log through `req.payload.logger` with a message and fields. Log the error's name and a stable code, never the whole error object, a request body or a credential.
- `console` is only for scripts.
