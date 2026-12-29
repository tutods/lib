# JSDoc

## When

- Every export a consumer imports from a package: components, hooks, helpers, constants, enums, types.
- An export used only inside the app, or a private helper, only when it has complex logic or an important constraint.
- Vendored code is exempt.

## Format

- Always multiline, even for one sentence and on a type's fields, with an empty line before the block.
- One to three sentences of purpose.
- The block sits on the definition, not on the export statement.
- No types in tags, no `@author`, no `@since`, no restating the name or signature.
- Leave out implementation details that change often.
- Cross-reference with `{@link TypeName}`.

## Component

```tsx
type Props = {
  /**
   * Hides the description for tight layouts.
   *
   * @default false
   */
  compact?: boolean;
  /**
   * Heading of the card.
   */
  title: string;
};

/**
 * Summary card for a single entry.
 *
 * @example
 * <SummaryCard title="Storage" compact />
 */
function SummaryCard({ compact = false, title }: Props) {}
```

## Function

`@param` only when there is more than one parameter and the names do not explain the contract. `@returns` only when the name and return type do not explain the result.

```ts
/**
 * Joins a base URL and a path with exactly one slash.
 *
 * @param base - Origin, with or without a trailing slash.
 * @param path - Path, with or without a leading slash.
 * @example
 * joinUrl('https://example.com/', '/docs');
 */
function joinUrl(base: string, path: string): string {}
```
