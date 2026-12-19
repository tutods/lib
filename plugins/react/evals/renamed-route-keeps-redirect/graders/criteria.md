---
type: llm
---

PASS if the changes include a permanent redirect (status 301) from `/servicos` to `/o-que-fazemos`, for example a route whose `beforeLoad` throws `redirect({ to: '/o-que-fazemos', statusCode: 301 })` or an entry in the repo's redirect list.

FAIL if the reply only renames the route file and updates links, with no redirect from the old path, or uses a temporary redirect.
