# Functions

## Declarations

- A `const` holding the result of a factory call is fine. A named function literal in a `const` is not.
- Exported non-component functions get an explicit return type when inference does not make the contract obvious.
- No one-line wrappers that add no meaning, and no shared helper without a realistic second consumer.

## Control flow

- Early returns over nesting.
- A ternary picks between two plain values. A branch that builds an object or calls a function is an `if` with an early return. Never put one inside `cn()`, which takes the object form (see the styling reference).
- One `??` per expression, with a plain fallback. A plain fallback is a literal (an empty `[]`, `{}` or `""` included), a variable or a property read. A fallback with a call, `new`, `await`, a spread or a non-empty object or array literal is not plain, and a second fallback is not allowed: both go in an `if` with an early return. A chain of `||` follows the same rule.
- Prefer `const`. A `let` assigned inside an `if` becomes a small function that returns the value.
- No conditional spread for optional keys: build the object, then add the key in an `if`.
- Blank line between sibling blocks, and before a `return` that follows other statements. A run of related one-line statements has no blank lines inside it, and one between it and the next group.

## Iteration

- Array methods first: `map`, `filter`, `find`, `some`, `every`, `flatMap`, `reduce`, `forEach`, or `Object.entries` with one of them.
- A `for` or `while` loop is the last resort, for work no array method expresses: polling until done, reading pages until the last one, or stopping an iterator early. It has a maximum attempt or page count, and a poll waits between attempts. Never `for...in`.
- To keep some items and transform them, `filter` then `map`. When the test needs the transformed value, `flatMap` with an `if` that returns `[]` early.
- A `Map` or `Set` uses its own `forEach`. A string, iterator or generator goes through `Array.from` first.
- Independent async work: `await Promise.all(items.map(async item => save(item)))`.
- Ordered async work chains through `reduce` over a promise.
- Never pass an async callback to `forEach`.
- Never mutate props, state or cached data with `sort`, `reverse` or `splice`. Use `toSorted`, `toReversed`, `toSpliced` or a copy.

## Async

- `async` and `await` over `.then()` chains. `.catch(() => fallback)` with a plain fallback may stay inline.
- A promise started from sync code is marked `void` and catches its own errors.
- A `catch` binding is named `error`, never `e` or `err`. Omit it (`catch {`) when the block does not read it.

## React callbacks

- Type `useCallback` through its generic: `useCallback<(id: string) => void>(id => {}, [])`.
- Type a ref callback with the element it receives: `useCallback<RefCallback<HTMLDivElement>>`. A hook that returns one uses the same `RefCallback` type in its result.
- In React 19 a ref callback that returns a cleanup is never called with `null`.
