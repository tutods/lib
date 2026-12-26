# TypeScript

- Strict mode stays on.
- `type X = Y & { }` instead of `interface X extends Y`.
- Discriminated unions for state with distinct variants, never parallel booleans or a `data: null` beside an `error: ''`.
- No non-null assertion outside a documented invariant.
- A cast that cannot be removed carries a one-line reason. Try fixing the call site or the source type first. Where the repo extends `@tutods/biome-config/strict`, the reason is the lint comment `// biome-ignore lint/plugin/no-unexplained-cast: <reason>`, since the preset reports every other cast.

## Enums

Use an `enum` for a finite set of domain values. Unions stay for derived or one-off shapes.

- String values only. No numeric enums, no `const enum`.
- A member's value is the machine value it stands for, such as the API's or the database's (`InReview = 'in_review'`), never a label.
- The enum and its maps live in the same file.
- Never widen a map to `Record<string, T>`: a new member must fail the type check wherever it is unhandled.

```ts
enum Status {
  Active = 'active',
  Archived = 'archived',
}

const STATUS_LABELS: Record<Status, string> = {
  [Status.Active]: 'Active',
  [Status.Archived]: 'Archived',
};

export { STATUS_LABELS, Status };
```

A repo with `erasableSyntaxOnly` cannot use enums. Follow its config.
