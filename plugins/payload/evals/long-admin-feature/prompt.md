---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I have a Payload 3 CMS hosted in a Next.js app, with `zod` installed. Users have a `role` of `admin` or `editor`. Access helpers `isAdmin` and `isSignedIn` already exist in `src/access/index.ts`.

Add an `events` collection with drafts enabled:

1. Fields: `title`, `startsAt`, and `internalNotes`, which only admins may see or change.
2. `publishedAt` is filled in the first time an event is published.
3. The edit screen gets a "Duplicate event" button. It creates a copy as a draft and is for admins only.

Do not look for existing files, there are none beyond what I listed. Reply with every file you would create or change, each under its path, code only.
