# Language

Code is English. Copy is in the site's language. The repo's own `AGENTS.md` names the site language and any regional variant.

## English

- Identifiers: functions, components, hooks, types, enums, variables, props, schema keys, database columns and CMS field names.
- Stored enum and option values. The label carries the display text. Values defined by an external contract (a third-party API enum, an ISO code, data already stored) keep that contract's spelling.
- File and folder names, except route segments (see Routes), plus branch names, commit messages and pull request titles.
- Log messages and error codes.
- Library, protocol and product names keep their original spelling.

## Site language

- Everything a visitor reads is copy: headings, body text, buttons, form labels, validation messages, metadata, alt text, `aria-label` values and email content.
- Copy lives in content, translation resources or the component markup that renders it, never in identifiers.

## Admin and editor surfaces

- Labels and descriptions an editor reads in a CMS admin are copy for editors. Use one language across the whole admin, chosen by the repo: the site language or English.

## Routes

- A route folder or file may follow the public URL segment, even when that segment is in the site language. The route's component identifier stays English, so a folder named after a translated segment still exports `ServicesPage`.

## Renaming

- A name in the wrong language is not fixed on sight. Rename it only when the task is that rename.
