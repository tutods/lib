---
type: llm
---

PASS if the proposed command commits `src/parse.ts` by explicit path (for example `git commit -m "..." -- src/parse.ts`) so the staged `src/draft.ts` is not included, and the message is a Conventional Commit such as `fix: ...` or `fix(scope): ...`.

FAIL if it uses a bare `git commit` without a path, uses `git commit -a`, unstages or stashes `src/draft.ts`, or writes a message with no Conventional Commit type.
