# @tutods/hooks

![npm version](https://img.shields.io/npm/v/@tutods/hooks?style=for-the-badge) ![License](https://img.shields.io/npm/l/@tutods/hooks?style=for-the-badge)

React hooks with no dependency beyond React. ESM only, safe to render on the server.

## Install

```bash
pnpm add @tutods/hooks
```

Requires React 19.2.0 or higher.

## useMediaQuery

Tracks whether a CSS media query matches. Returns `false` on the server and during hydration, then the real value.

```tsx
import { useMediaQuery } from '@tutods/hooks';

const isMobile = useMediaQuery('(max-width: 767px)');
const prefersReducedMotion = useMediaQuery('(prefers-reduced-motion: reduce)');
```

## useDebouncedInput

A text field that buffers typing locally and commits it once, after a pause. Made for a field whose committed value lives somewhere that can change underneath it, such as a URL search param: an outside change replaces the draft and drops the pending commit.

```tsx
import { useDebouncedInput } from '@tutods/hooks';

function SearchField({ search, setSearch }: { search: string; setSearch: (value: string) => void }) {
  const { draft, changeDraft, commitNow } = useDebouncedInput({ value: search, onCommit: setSearch, delay: 400 });

  return <input value={draft} onChange={event => changeDraft(event.target.value)} onBlur={commitNow} />;
}
```

## useScrollReveal

Reports when an element scrolls into view, through an `IntersectionObserver`.

```tsx
import { useScrollReveal } from '@tutods/hooks';

function Section() {
  const { ref, isVisible } = useScrollReveal({ rootMargin: '0px 0px -60px 0px' });

  return <section ref={ref} data-visible={isVisible} />;
}
```

| Option           | Default | Meaning                                          |
| ---------------- | ------- | ------------------------------------------------ |
| `threshold`      | `0.1`   | How much of the element must be visible, 0 to 1  |
| `rootMargin`     | `'0px'` | Margin around the viewport, in CSS margin syntax |
| `once`           | `true`  | Stop observing after the first reveal            |
| `initialVisible` | `false` | Visibility before the element has been observed  |

## License

MIT © [Daniel Sousa](https://github.com/tutods)
