# decisions

A structured second opinion on a decision. Advisors answer in isolation, a reviewer judges their answers, and you get one recommendation.

```bash
/plugin install decisions@tutods
```

Claude Code only: the council runs as a workflow, so it needs the Workflow tool.

## Skill

| Skill | Use it when |
| --- | --- |
| `llm-council` | You ask for a council on a decision |

## How it runs

![Your question goes to advisors who each see only the question, a blind peer review judges the answers, and a chairman gives one recommendation](../../docs/diagrams/council-flow.svg)

| Mode | Panel |
| --- | --- |
| Default | One advisor and one independent reviewer |
| Full, on request | Five advisors, a blind peer review and a chairman |

The advisors see nothing but the question string, so put all the context in it. Asking for the council is the opt-in to running several agents.

The workflow script is `workflows/llm-council.js`, and the skill invokes it as `decisions:llm-council`.

## Checking a change

```bash
claude plugin validate ./plugins/decisions --strict
claude plugin eval ./plugins/decisions --trust-plugin --no-publish --threshold 0.8 --model sonnet --judge-model haiku
```
