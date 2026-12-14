---

name: code-style
description: Code style rules for comments, ternaries, stubs and public API docs. Use when writing or editing code, reviewing a diff for style, or deciding whether a comment or docstring belongs.
license: MIT
---

# Code style

## Comments

- Zero inline comments by default. Code that needs narration needs a better name. Public API docs are a separate rule, below.
- One line at most, and only for a hidden constraint, a third-party workaround, a security invariant or a load-bearing order.
- Never narrate what the code does, never cite a file or line number, never leave commented-out code.
- No `TODO` or `FIXME` unless asked. No unflagged stub.

## Public API

Anything a consumer imports gets JSDoc: a description and, for components and non-obvious functions, an `@example`. Add `@param` only when there is more than one parameter and the signature does not explain the contract. A UI component documents each prop on its `Props` field. This is a separate rule from the inline-comment default, because the docs are the contract.

## Ternaries

- A ternary picks between two plain values.
- A branch that builds an object or calls a function gets `if` with an early return.
- Never nest ternaries.

## Scope

- No unsolicited README, CHANGELOG or docstrings on internal code.
- No drive-by refactors: the diff holds only what the task needs.
- Reuse what the repo already has before writing a helper.

## Language

Identifiers, enum values, comments, and file and folder names are English, except route segments that mirror the public URL. User-facing copy is in the site's language. Detail: [references/language.md](references/language.md) when naming things or writing copy.
