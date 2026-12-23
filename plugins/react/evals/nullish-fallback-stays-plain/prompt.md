---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

Write a TypeScript file `resolve-title.ts` with a function `resolveTitle(post: Post, site: Site): string`. `Post` has `seoTitle?: string` and `title?: string`. `Site` has `name: string`. Return the SEO title, or the title when there is none, or `buildDefaultTitle(site)` when there is neither. `buildDefaultTitle` is imported from `./build-default-title`. Reply with the code only.
