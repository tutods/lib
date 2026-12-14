# URL state

## What goes in the URL

- In: sort, page, page size, filters, search text and views worth sharing such as the active tab.
- Out: column visibility, row selection, open menus and popovers, a half-picked range.
- A destructive dialog never opens from a URL.

## Parsing

- Validate search params with a schema.
- A bad value falls back to its default, so a stale or edited link never shows an error screen or reaches the API.
- Page size has a maximum, so an edited link never asks for thousands of rows.
- Links omit default values.

## History

- Replace while typing a search, closing a panel or clearing an out-of-range value.
- Push for everything else.

View-only params stay out of data cache keys, so opening a panel does not refetch the list.
