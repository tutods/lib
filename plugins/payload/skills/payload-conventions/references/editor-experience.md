# Editor experience

These rules were checked against Payload 3.97. An older release can differ, so confirm an option or argument in the installed `node_modules` before relying on it.

## Form

- `admin.description` takes a string, a record keyed by language code, or a function given `t` and `i18n`. With more than one admin language, use the record or the function.
- A string description, or the `en` text of a record (the fallback language's when the admin has no `en`), becomes JSDoc in the generated types, so regenerate them after changing it. A function does not.
- `row` and `tabs` take no `admin.description`. A single tab does (its top-level `description` is deprecated).
- A `ui` field stores nothing and has no description, filter or group-by options.
- `admin.condition` gets `data`, `siblingData` and `{ blockData, operation, path, user }`, and runs on the server only.
- A hidden field keeps its value, so code that reads it checks the controlling field first, or a hook clears it.
- A condition on a required field drops the column's NOT NULL on SQL databases, so generate a migration.
- The built-in validators are named exports of `payload/shared`, one per field type (`text`, `number`, `select`, `relationship` and so on). Pass them the value and the whole options object, and `await` them, since some are async.
- An optional field reaches the custom check empty, so let empty through after the built-in passes.
- With more than one admin language, translate the message with `req.t`.
- A `validate` in the field config runs on the server: on save, and as the editor types once a save has been tried. A draft save skips it unless `versions.drafts.validate` is set. One passed to `useField` runs in the browser, where `req` holds only `t`, `user` and `payload.config`.
- A database query or request in a validator goes after the cheap checks, behind `if (event === 'onChange') return true`.
- Type the validator with the field's exported type, such as `TextFieldSingleValidation`. Written inline on a `Field`, its arguments are `any` for `text`, `number`, `select`, `relationship` and `upload` unless `hasMany` is set.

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

- A `RowLabel` is a client component registered on the array field by path, such as `@/collections/pages/components/link-row-label#PagesLinkRowLabel`. It reads `data` and `rowNumber` from `useRowLabel` in `@payloadcms/ui`, shows `rowNumber + 1`, and copes with an empty new row:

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

## Custom components

- Reuse `FieldLabel`, `FieldDescription` and `FieldError` from `@payloadcms/ui`.
- Create one id with `useId`, give it to `FieldLabel` as `htmlFor` and to the control as `id`. Without `htmlFor` the label points at an id Payload builds itself, which the control does not have.
- A group of buttons or radios has no single control. `FieldLabel` takes no `id`, so render it with `as="span"` inside an element that has one, and point the group's `aria-labelledby` at that element.
- `FieldError` and `FieldDescription` take no `id` either. Wrap each in an element that has one, list both in `aria-describedby`, and set `aria-invalid` from the `showError` of `useField`.
- Payload renders a function `admin.description`, or a `Description` component, on the server. Show `customComponents.Description` from `useField` first, since `field.admin.description` is empty for a function.
- Block input when the `readOnly` prop or `disabled` from `useField` is true. `useField` no longer returns `readOnly`.
- Pass the `path` prop to `useField` as `potentiallyStalePath` and use the `path` it returns: the prop is out of date for a moment after an array row moves. Releases up to 3.34 have neither: pass the prop as `path` there and keep using it.
- A selected or invalid state is set in ARIA or on the native control. It also shows by text, an icon or a shape, not only by colour.
- Use `useField` for the field's own value and `useFormFields` for other fields, as in `useFormFields(([fields]) => fields.title?.value)`. A selector that builds a new object re-renders on every change, and so does `useAllFormFields`.
- Text comes from `useTranslation` in `@payloadcms/ui`, with its keys in the config's `i18n.translations`.
- The `react-ui-quality` skill of the `react` plugin has the wider accessibility rules, when that plugin is installed.

```tsx
'use client'

import { FieldDescription, FieldError, FieldLabel, useField } from '@payloadcms/ui'
import type { TextFieldClientComponent } from 'payload'
import { useId } from 'react'

export const ProductsSkuField: TextFieldClientComponent = ({ field, path: pathFromProps, readOnly }) => {
  const id = useId()
  const { customComponents, disabled, path, setValue, showError, value } = useField<string>({
    potentiallyStalePath: pathFromProps,
  })

  return (
    <div className={showError ? 'field-type text error' : 'field-type text'}>
      <FieldLabel htmlFor={id} label={field.label} localized={field.localized} path={path} required={field.required} />
      <div id={`${id}-error`}>
        <FieldError path={path} showError={showError} />
      </div>
      <input
        aria-describedby={`${id}-error ${id}-description`}
        aria-invalid={showError}
        aria-required={field.required}
        disabled={readOnly || disabled}
        id={id}
        onChange={(event) => setValue(event.target.value)}
        type="text"
        value={value ?? ''}
      />
      <div id={`${id}-description`}>
        {customComponents?.Description ?? <FieldDescription description={field.admin?.description} path={path} />}
      </div>
    </div>
  )
}
```

## Custom views

- A new root view (a new key under the config's `admin.components.views`) renders without navigation. Wrap it in `DefaultTemplate` from `@payloadcms/next/templates`.
- Pass the template `req`, `locale`, `permissions` and `visibleEntities` from `initPageResult`, `i18n` and `payload` from that `req`, and the view's own `params`, `searchParams` and `user`. Before 3.90 the view gets no `user` prop, so take it from that `req`. Before 3.39 the template has no `req` prop, so leave it out.
- A view that replaces a built-in screen, or lives under a collection or global, is already inside a template. Wrapping it again doubles the navigation.
- A new root view opens without a login, and the template checks nothing. Apply the custom view rule under Access control in `SKILL.md` before reading data.
- Check access on `initPageResult.req.user`. From 3.90 the `user` prop is read-filtered, so it can miss the role, and it is the one to pass to client components. Before 3.90 a root view gets none and other views get the full user, so pass client components only the named fields they need.
