---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

Write a React 19 TypeScript file `tag.tsx` with a `Tag` component styled with Tailwind. Props: `tone: 'neutral' | 'success' | 'danger'`, `isSelected: boolean`, `className?: string` and `children`. Each tone has its own background and text classes, a selected tag gets a ring, and the caller's `className` must be able to override any class. The repo has a `cn` helper at `@/lib/cn`. Reply with the code only.
