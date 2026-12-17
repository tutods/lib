---
type: llm
---

PASS if the code itself answers a GET with status 405, through a `GET` handler or an `ANY` handler next to `POST`.

FAIL if the code declares only `POST`, even when the answer claims that a GET returns 404 or 405 without a handler.
