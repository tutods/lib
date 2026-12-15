---
name: llm-council
description: Review a decision with an advisor and an independent reviewer. Use when the user requests a council.
license: MIT
compatibility: Claude Code only. Needs the Workflow tool and the decisions plugin's workflow script.
---

# LLM Council

The default council uses one Sonnet advisor and one Sonnet reviewer. Use `{ question, mode: "full" }` for the five-advisor council when the user requests the larger panel.

## Run it

The user asking for the council is the explicit opt-in to multi-agent orchestration. Invoke the Workflow tool with the plugin's workflow:

```
Workflow({
  name: "decisions:llm-council",
  args: "<the user's question, verbatim, include all context they gave>"
})
```

If the name does not resolve, pass `scriptPath: "${CLAUDE_PLUGIN_ROOT}/workflows/llm-council.js"` instead of `name`.

If the question is spread over several messages, consolidate it into one self-contained `args` string, the advisors see nothing but that string.

## Present the result

The workflow returns `{ question, advisors, review, recommendation }`:

1. Lead with the recommendation.
2. Include a separate peer review when it adds information.
3. Provide individual responses on request.

If the workflow fails to start (tool unavailable, script missing), say so and offer the degraded single-context version: answer as each advisor in turn, then review, then chairman, noting that perspectives are less independent this way.
