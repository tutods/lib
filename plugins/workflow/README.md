# workflow

Takes one GitHub issue or written spec to a pull request that is ready for you to merge, and keeps issues written to one standard.

```bash
/plugin marketplace add mattpocock/skills
/plugin install workflow@tutods
```

The plugin depends on `core` and on [`mattpocock-skills`](https://github.com/mattpocock/skills), and installs `core` with it. It needs `git`, the GitHub CLI and subagents.

## Skills

| Skill | Use it when |
| --- | --- |
| `build-issue` | You invoke it with an issue number or a spec file. It plans, builds part by part with fresh agents, opens a draft pull request, runs `core:review-loop` and then asks you for the merge. It never starts on its own initiative |
| `issue-rules` | Writing, filing or editing a GitHub issue, spec or ticket, including while the `to-spec`, `to-tickets` or triage skills run |

## How a run goes

```mermaid
flowchart LR
    A(["build-issue #123"]) --> B["Plan"]
    B --> C["Build<br/>part by part"]
    C --> D["Draft PR"]
    D --> E[["core:review-loop"]]
    E --> F[/"You approve the merge"/]
    F --> G[/"You approve the cleanup"/]

    classDef you stroke:#d97706,stroke-width:2px
    class F,G you
```

Amber steps are yours. The run also stops and asks when the plan leaves a design decision open, and it ends without a merge when the review loop does not reach `ready`. The [plugins README](../README.md#the-flow) has the full diagram with every stop.

## What your repo provides

`build-issue` reads a `## Planning` section in the repo's `AGENTS.md` or `CLAUDE.md`: branch naming, the board and its statuses, the triage label, the review status and the merge command.

## Checking a change

The eval sandbox installs no dependencies, so this plugin does not load there on its own. Use the wrapper, which strips `dependencies` from a temporary copy:

```bash
claude plugin validate ./plugins/workflow --strict
scripts/eval-plugin.sh workflow --threshold 0.8 --model sonnet --judge-model haiku
```
