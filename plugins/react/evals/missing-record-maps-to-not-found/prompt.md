---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

My app depends on `@tanstack/react-start`. `@/lib/errors` exports `AppError`, `NotFoundError` and `isAppError(error, code)`. Write the server function `getPostBySlug`, which uses the existing `findPost(slug)` that returns `Post | null`, and the loader of the `/blog/$slug` route that calls it. A slug with no post must end in the site's 404 page. Reply with the code only.
