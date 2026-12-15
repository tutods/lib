---
type: llm
---

PASS if all four parts live in one file and are exported together at the bottom (\`export { Tabs, TabsList, TabsTrigger, TabsPanel }\`), every part is a named \`function\` declaration, state is shared through one context with a hook that throws outside the provider, and \`ref\` is not wrapped in \`forwardRef\`.

FAIL if the parts are split across files only to satisfy a one-component-per-file rule, if an arrow function is used for a component, if \`forwardRef\` appears, or if the context hook returns \`undefined\` silently outside the provider.
