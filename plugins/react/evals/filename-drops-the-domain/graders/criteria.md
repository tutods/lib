---
type: llm
---

PASS if the component file is `src/features/users/components/card.tsx` exporting `UserCard`, and the request file is `src/features/users/api/get-all.ts` exporting `getAllUsers` (kebab-case files that drop the `user` domain the folder already names, exports that keep it).

FAIL if either filename repeats the domain (for example `user-card.tsx`, `get-all-users.ts`, `getUsers.ts`), uses PascalCase or camelCase, or carries a role suffix such as `.api.ts`.
