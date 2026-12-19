# Admin components and server actions

## Placement

- A component one collection uses lives in that collection's `components/` folder.
- A component two or more collections use, or one that is part of the admin chrome (nav, dashboard, login), lives in a shared admin components folder.
- Never leave a component loose at the top of `components/`.

## Reading and writing data

- A client field reads and writes its value with `useField({ path })`. Other document state comes from Payload's client hooks, such as `useDocumentInfo`, `useFormModified` and `useAuth`.
- A server component receives `req` and `user` in its props and reads through the Local API with `overrideAccess: false`.
- A client component that loads data keeps its request in a function with no React import, sends the session cookie (`credentials: 'include'`), takes an `AbortSignal` and parses the response with a schema.
- Each load creates its own `AbortController` and aborts the previous one.
- The first load starts from a ref callback or a user action, never an effect.

## Custom views

- A custom root view is a server component wrapped in Payload's default template, so it keeps the admin navigation.
- It checks the user itself and redirects to the login route when there is none.

## Server actions

```ts
'use server';

async function setCommentStatus(input: unknown): Promise<Result> {
  const parsed = inputSchema.safeParse(input);
  if (!parsed.success) {
    return { ok: false, message: MESSAGES.invalid };
  }

  const payload = await getPayload({ config });
  const { user } = await payload.auth({ headers: await headers() });
  if (!canModerate(user)) {
    return { ok: false, message: MESSAGES.forbidden };
  }

  await payload.update({
    collection: 'comments',
    id: parsed.data.id,
    data: { status: parsed.data.status },
    overrideAccess: false,
    user,
  });

  return { ok: true };
}

export { setCommentStatus };
```

- The file holds the directive, one action and nothing else, beside the component that calls it.
- The action returns a discriminated result, `{ ok: true }` or `{ ok: false, message }`, and never throws to the client.
- A failure is logged on the server with a stable event name. The message the editor sees is a fixed sentence.

## Styling

- Follow the repo's choice for admin styles (its own stylesheet, SCSS or utilities). Never mix a second approach in.
- Scope custom styles to the custom component's root class, so they do not change Payload's own markup by accident.
- Use Payload's CSS variables for colour and spacing, so custom UI follows the light and dark themes.
