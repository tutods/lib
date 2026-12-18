# @tutods/utils

![npm version](https://img.shields.io/npm/v/@tutods/utils?style=for-the-badge) ![License](https://img.shields.io/npm/l/@tutods/utils?style=for-the-badge)

Small TypeScript helpers for text, pagination and formatting. No dependencies, ESM only, works in the browser and in Node.js.

## Install

```bash
pnpm add @tutods/utils
```

## API

| Function          | What it does                                                             |
| ----------------- | ------------------------------------------------------------------------ |
| `slugify`         | URL-safe slug: lowercased, accent-stripped, hyphen-separated             |
| `foldText`        | Strips accents and case so two strings compare equal in a search         |
| `clipDescription` | Clips text to a length at a sentence, clause or word boundary            |
| `getInitials`     | Up to two uppercase initials from a name                                 |
| `buildPageRange`  | Page numbers for a pagination control, with `'ellipsis'` for hidden runs |
| `formatFileSize`  | Bytes as `"1.2 MB"`, in 1000-based units                                 |

```ts
import { buildPageRange, clipDescription, foldText, formatFileSize, getInitials, slugify } from '@tutods/utils';

slugify('Promoções de Verão!'); // 'promocoes-de-verao'
foldText('  Ação ') === foldText('acao'); // true
clipDescription('First sentence. Second sentence that runs long.', 30); // 'First sentence.'
getInitials('ada lovelace'); // 'AL'
buildPageRange(5, 10); // [1, 'ellipsis', 4, 5, 6, 'ellipsis', 10]
buildPageRange(10, 20, 2); // two pages either side of the current one
formatFileSize(1_240_000); // '1.2 MB'
```

## License

MIT © [Daniel Sousa](https://github.com/tutods)
