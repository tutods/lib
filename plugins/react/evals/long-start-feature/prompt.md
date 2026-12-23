---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I have a React 19 app on TanStack Start with `zod`, `@tanstack/react-form` and `@tutods/components` installed. The import alias is `@/` for `src/`. The app already has an `AppError` class with a `code`, an `isAppError(error, code)` helper in `@/lib/errors`, and a typed client in `@/lib/cms` with `cms.issues.list()`, `cms.issues.bySlug(slug)` (resolves to `null` when there is none) and `cms.subscribers.create(email)`.

Build a `newsletter` feature:

1. `/newsletter` lists past issues (title, date, link to the issue) and shows a short note when there are none.
2. `/newsletter/$slug` shows one issue and answers with the not-found page when the slug matches nothing.
3. A subscribe form on `/newsletter` with one email field. After it succeeds, show a confirmation line.

Do not look for existing files, there are none beyond what I listed. Reply with every file you would create, each under its path, code only.
