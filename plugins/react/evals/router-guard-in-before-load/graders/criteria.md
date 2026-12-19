---
type: llm
---

PASS if the check runs in `beforeLoad` of one layout route that wraps the `/account` routes (a pathless `_authenticated` layout or an `/account` layout route) and sends the visitor away with `throw redirect(...)`.

FAIL if the check runs in a component, a hook or an effect, or in `loader`, or if each child route repeats its own check instead of one layout route.
