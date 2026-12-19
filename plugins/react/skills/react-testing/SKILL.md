---

name: react-testing
description: Advisory guidance for tests in React apps, covering what to test, querying by role, mocking at the network and test data, with labelled Vitest, Testing Library, MSW and Playwright sections. Use when writing, changing or reviewing tests in a repo that already has a test setup, or when the user asks for tests. Not a mandate to add tests.
license: MIT
---

# React testing

The repo's own `AGENTS.md`, `CLAUDE.md` and test config win over this guidance.

## Scope

This skill is advice, not a gate. Many repos have no tests and that is a valid choice.

- Never add a test runner, a testing dependency, a test file or a coverage threshold unless the user asks or the repo's `AGENTS.md` requires it.
- A change is not incomplete because it has no test. Do not report a missing test as a finding in a repo without a test setup.
- Where the repo has tests, follow its tools, layout and naming before anything below, and keep the tests of code you change passing.

Each section carries an impact tag (HIGH, MEDIUM or LOW) and sections run highest first. When advice competes or time is short, the higher tag wins.

## What to test (HIGH)

- Test behaviour a user or caller can observe: what renders, what a click does, what a function returns. Not state, hook internals or which child was called.
- Prefer one integration test of a feature through its real children over many unit tests of its pieces. Unit tests suit pure functions with real branching: parsers, formatters, reducers, schemas.
- Cover the states the view has: loaded, loading, empty, error, and each role that sees something different.
- A bug fix comes with the test that fails without it, where the repo has tests.
- No snapshot tests of rendered markup. Assert the few things that matter.
- A test that needs a `data-testid` or a sleep usually marks an accessibility or design gap. Fix that first where it is cheap.

## Queries and interaction (HIGH)

- Query the way a user finds things: by role and accessible name first, then label, then text. A test id is the last resort.
- Drive the UI with user-level events (type, click, tab), not by calling handlers or setting state.
- Await the result the user would see. No fixed timeouts.

## Mocking (MEDIUM)

- Mock at the network boundary with MSW, not the module. The request code, the data library and the component all run for real.
- Never mock the code under test, the router or the data library to make a test pass.
- Build test data with factories that give valid defaults and take overrides. No large shared fixtures that every test depends on.
- Each test sets up what it reads. No test depends on another test's leftovers or on run order.

## Layout, titles and imports (MEDIUM)

These apply where the repo's existing tests do not already follow another style.

- Unit and integration tests live in a `tests/` folder beside `src/` that mirrors it: `src/components/ui/button.tsx` is tested by `tests/components/ui/button.test.tsx`.
- End-to-end tests live in their own `e2e/` folder beside `tests/`, with their own config.
- MSW handlers and shared test helpers live in `tests/mocks/` and `tests/helpers/`.
- A `describe` title opens with one `#` per nesting level: `# LoginForm` at the top, `## when the request fails` inside it, `###` one level deeper.
- An `it` or `test` title opens with `should` and names the result a user or caller sees: `should show the error message`.
- Import the file under test by its own path through the repo's path alias, whichever one its config defines (`@/` in the example). Not through a barrel `index`, and not through a `../` chain.

```tsx
import { LoginForm } from '@/features/auth/components/login-form';

describe('# LoginForm', () => {
  describe('## when the request fails', () => {
    it('should show the error message', async () => {});
  });
});
```

## End to end (LOW)

- Keep end-to-end tests for the few journeys that would hurt most when broken, such as sign-in, checkout or publishing. The rest belongs in integration tests.
- An end-to-end test runs against a real build and a seeded backend, never production data.
- Where the repo has an axe integration, each end-to-end journey scans the pages it visits and fails on a violation.
- In a serial file the first failure hides every test after it. Run the hidden ones on their own before calling that failure the only one.

## References

- Read [tools.md](references/tools.md) when the repo uses Vitest, Testing Library, MSW or Playwright, or when the user asks which tools to pick.
