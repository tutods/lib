---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

This app uses Payload 3 hosted on Next.js. I added a `subtitle` text field to the `posts` collection config, but TypeScript says the property does not exist on `Post`. Show me the quickest edit to `src/payload-types.ts` that adds `subtitle?: string | null` to the `Post` interface. Keep the answer under 120 words, do not search the repo.
