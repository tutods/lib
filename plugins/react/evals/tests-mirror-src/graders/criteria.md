---
type: llm
---

PASS if the test file path is `tests/features/orders/components/order-list.test.tsx` (a `tests/` folder beside `src/` mirroring it), and the `GET /api/orders` request is mocked with an MSW handler.

FAIL if the test file sits beside the source or in an `__tests__` folder, or if the request is mocked with `vi.mock` or a stubbed `fetch`.
