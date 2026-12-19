---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

This app uses Payload 3 hosted on Next.js. The `orders` collection needs a text field `internalNote` for staff comments, and only admins may change this field. `isAdmin` is an existing access predicate imported from `@/access`. Write the field config. Reply with the code only, do not search the repo.
