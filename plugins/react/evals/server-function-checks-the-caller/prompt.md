---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

My app depends on `@tanstack/react-start`. The route `/admin/comments` already has a `beforeLoad` guard that redirects visitors who are not admins. `getSession()` returns `{ user: { role } } | null`, and the roles include `'admin'`. Write the `deleteComment` server function, which deletes a comment by id with the existing `removeComment(id)`. Reply with the code only.
