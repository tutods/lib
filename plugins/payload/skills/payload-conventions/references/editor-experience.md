# Editor experience

## Form

- `admin.description` takes a string, a record keyed by language code, or a function given `t` and `i18n`. With more than one admin language, use the record or the function.
- A description also becomes JSDoc in the generated types, so regenerate them after changing it.
- `row` and `tabs` take no `admin.description`. A single tab does (its top-level `description` is deprecated).
- A `ui` field stores nothing and has no description, filter or group-by options.
- `admin.condition` gets `data`, `siblingData` and `{ blockData, operation, path, user }`, and runs on the server too.
- A hidden field keeps its value, so code that reads it checks the controlling field first, or a hook clears it.
- A condition on a required field drops the column's NOT NULL on SQL databases, so generate a migration.
- The built-in validators are named exports of `payload/shared`, one per field type (`text`, `number`, `select`, `relationship` and so on). Pass them the value and the whole options object, and `await` them, since some are async.
- An optional field reaches the custom check empty, so let empty through after the built-in passes.
- With more than one admin language, translate the message with `req.t`.
- A `validate` in the field config runs on the server: on save, and as the editor types once a save has been tried. One passed to `useField` runs in the browser, where `req` holds only `t`, `user` and `payload.config`.
- A database query or request in a validator goes after the cheap checks, behind `if (event === 'onChange') return true`.
- Type the validator with the field's exported type, such as `TextFieldSingleValidation`: written inline on a `Field`, its arguments are `any`.

```ts
import type { Field, TextFieldSingleValidation } from 'payload'
import { text } from 'payload/shared'

const validateCampaignCode: TextFieldSingleValidation = async (value, options) => {
  const builtIn = await text(value, options)
  if (builtIn !== true) return builtIn
  if (!value) return true
  return /^[a-z0-9-]+$/.test(value) || 'Use lowercase letters, numbers and hyphens, such as spring-sale'
}

export const campaignCode: Field = { name: 'campaignCode', type: 'text', validate: validateCampaignCode }
```

- A `RowLabel` is a client component registered by path on the array field. It reads `data` and `rowNumber` from `useRowLabel` in `@payloadcms/ui`, shows `rowNumber + 1`, and copes with an empty new row:

```ts
import type { Field } from 'payload'

export const links: Field = {
  name: 'links',
  type: 'array',
  admin: { components: { RowLabel: '@/collections/pages/components/link-row-label#PagesLinkRowLabel' } },
  fields: [{ name: 'title', type: 'text' }],
}
```

```tsx
'use client'

import { useRowLabel } from '@payloadcms/ui'

export const PagesLinkRowLabel = () => {
  const { data, rowNumber = 0 } = useRowLabel<{ title?: string }>()
  return <span>{data?.title || `Link ${rowNumber + 1}`}</span>
}
```

## List

- `listSearchableFields` replaces what the search box looks in (otherwise `useAsTitle`, or the ID), so include the title field.
- Index each searched field with `index: true` (`unique` fields are indexed already) and generate the migration.
- `disableListColumn` removes the field from the column picker, `disableListFilter` from the filters, and `disableGroupBy` from grouping on a collection with `admin.groupBy`. They tidy the admin and are not access control.
