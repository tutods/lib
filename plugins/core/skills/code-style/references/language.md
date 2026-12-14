# Language

Code is English. Copy is in the site's language. The repo's own `AGENTS.md` names the site language and any regional variant.

## English

- Identifiers: functions, components, hooks, types, enums, variables, props, schema keys, database columns and CMS field names.
- Stored enum and option values. The label carries the display text.
- File and folder names, branch names, commit messages and pull request titles.
- Code comments, log messages and error codes.
- Library, protocol and product names keep their original spelling.

```ts
{ name: 'address', type: 'textarea', label: 'Adresse' }
{ label: 'Dienst', value: 'service' }
```

## Site language

- Everything a visitor reads is copy: headings, body text, buttons, form labels, validation messages, metadata, alt text, `aria-label` values and email content.
- Copy lives in content, translation resources or the component markup that renders it, never in identifiers.
- Follow the repo's style guide for spelling variant, tone and forms of address.

## Admin and editor surfaces

- Labels and descriptions an editor reads in a CMS admin are copy for editors. Use one language across the whole admin. The repo picks it: the site language, or English. Never mix the two.
- A second admin language goes through the CMS's own i18n, not through ad hoc strings.

## Routes

- A route folder or file may follow the public URL segment, even when that segment is in the site language.
- The route's component identifier stays English: a route folder named after a translated URL segment still exports `ServicesPage`.
- A feature or component is never named in the site language. Rename it when you touch it.
