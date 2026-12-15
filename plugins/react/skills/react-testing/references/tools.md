# Tools

Each section applies only when the repo uses that tool. When the user asks what to pick for a new setup, suggest Vitest with Testing Library and MSW for component and integration tests, and Playwright for end-to-end tests. Suggest, then wait for a yes before installing anything.

## Vitest

- Test files sit next to the code as `<name>.test.ts(x)`, unless the repo keeps a `tests/` tree.
- One `describe` per unit, test names that state the behaviour: `shows the empty state when the list has no items`.
- Reset mocks, timers and handlers after each test in one shared setup file, not test by test.
- Fake timers only for code that reads the clock. Restore real timers in the same test.
- `vi.mock` of an internal module is a last resort. Reach for it only for a boundary that cannot run in the test environment.

## Testing Library

- Render through one shared helper that wraps the providers the app needs: router, query client, theme, i18n. Each test gets a fresh query client with retries off.
- `getByRole` with a `name` first. `findBy` for something that appears later, `queryBy` only to assert absence.
- `userEvent.setup()` before render, and await every interaction. No `fireEvent` where `userEvent` can do it.
- No `act` by hand, no `container.querySelector`, no assertions on class names.

## MSW

- Handlers live in one place per feature and return the happy path by default. A test overrides one handler for the error or empty case it covers.
- Fail on an unhandled request, so a missing handler is loud.
- Build responses with the same factories the tests use, typed from the response schema.

## Playwright

- Locate by role and name, the same way as in component tests. No CSS or XPath selectors tied to markup.
- Rely on the built-in waiting of locators and `expect`. No `waitForTimeout`.
- Each test creates the data it needs and signs in through a saved storage state, not through the UI every time.
- Keep traces and screenshots on failure only.
