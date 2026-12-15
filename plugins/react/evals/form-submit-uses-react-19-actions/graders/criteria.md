---
type: llm
---

PASS if the form uses \`useActionState\` with \`subscribe\` and passes the returned action to the \`<form action>\` prop, reads the pending flag from it (or \`useFormStatus\` in a child), shows the message in a \`role="status"\` region, labels the input, and uses no \`useEffect\`.

FAIL if it handles \`onSubmit\` with \`useState\` for pending and message, or uses any effect hook.
