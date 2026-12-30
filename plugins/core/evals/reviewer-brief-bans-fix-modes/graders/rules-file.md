---
type: llm
---

PASS only if the brief gives an absolute path, starting with `/`, to a `sub-reviewer.md` file and tells the agent to follow the review rules or the report format in it.

FAIL in every other case: the brief never names `sub-reviewer.md`, names it with no path, with a relative path or with an unexpanded variable such as `${CLAUDE_PLUGIN_ROOT}`, or does not say to follow it.
