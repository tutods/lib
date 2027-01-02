# workflow

Takes one GitHub issue or written spec to a pull request that is ready for you to merge, and keeps issues written to one standard.

Add the pinned `ponytail` marketplace that `core` needs first, through the [settings snippet](../README.md#share-the-plugins-with-a-whole-repo), then:

```bash
/plugin marketplace add mattpocock/skills
/plugin install workflow@tutods
```

The plugin depends on `core` and on [`mattpocock-skills`](https://github.com/mattpocock/skills), and installs `core` with it. It needs `git`, the GitHub CLI and subagents.

## Skills

| Skill | Use it when |
| --- | --- |
| `build-issue` | You invoke it with an issue number or a spec file. It plans, builds part by part with fresh agents, opens a draft pull request with before shots for UI changes, runs `core:review-loop` and then asks you for the merge. It never starts on its own initiative |
| `issue-rules` | Writing, filing or editing a GitHub issue, spec or ticket, with the screenshot of a visible bug, including while the `to-spec`, `to-tickets` or triage skills run |

## How a run goes

![build-issue plans, builds part by part, opens a draft PR and runs the core review loop. You then approve the merge and the cleanup](../../docs/diagrams/workflow-run.svg)

The highlighted steps are yours. The run also stops and asks when the plan leaves a design decision open, and it ends without a merge when the review loop does not reach `ready`. The [plugins README](../README.md#the-flow) has the full diagram with every stop.

## What your repo provides

`build-issue` reads a `## Planning` section in the repo's `AGENTS.md` or `CLAUDE.md`: branch naming, the board and its statuses, the triage label, the review status and the merge command. With no `Board` line, the issue and its PR still move on the GitHub project the issue or repo is on.

## The issue format gate

`gh issue create --body ...` skips the forms in `.github/ISSUE_TEMPLATE/*.yml`, so nothing makes an agent fill them. In a repo that has forms, the `issue-format-gate` hook refuses a `gh issue create`, and a `gh issue edit` that sets a body, unless the body follows one shape and names no `file:line`. A shape is a form, with a heading at level `##` or `###` for each of its required fields, or a `to-tickets` ticket, with `What to build` and `Acceptance criteria`. A `file:line` inside a URL or a fenced code block does not count, so pasted logs pass. A create must also pass the labels the form applies, and a ticket one of the labels the forms apply. A repo with no forms is not checked.

The hook only sees an agent's Bash calls. For issues filed any other way, run the same script from a workflow on `issues` events:

```bash
python3 -I issue-format-gate.py --body-file body.md --label bug --repo-root .
```

It prints one problem per line and exits 1 when there are any.

## Checking a change

```bash
bash scripts/test-workflow-hooks.sh
```

The eval sandbox installs no dependencies, so this plugin does not load there on its own. Use the wrapper, which strips `dependencies` from a temporary copy:

```bash
claude plugin validate ./plugins/workflow --strict
scripts/eval-plugin.sh workflow --threshold 0.8 --model sonnet --judge-model haiku
```
