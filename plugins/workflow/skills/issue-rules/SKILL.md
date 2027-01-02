---
name: issue-rules
description: Rules for what goes inside a GitHub issue, spec or ticket. Use whenever writing, filing or editing an issue, including while running the to-spec, to-tickets or triage skills, and when work turns up a problem that deserves its own issue.
license: MIT
---

# Issue rules

`to-spec` and `to-tickets` give the process and the shape. These rules govern the content and win where they differ. The repo's own issue rules and templates win over both.

- **Form.** Where the repo has `.github/ISSUE_TEMPLATE/*.yml`, read the form for the issue's type before writing the body. The body carries a `### <label>` heading for each of its fields, required ones always, and `gh issue create` passes the labels the form applies. A ticket from `to-tickets` keeps that skill's template (`## What to build`, `## Acceptance criteria`) and carries one of the labels the forms apply. `gh` does not apply a form on its own, and the `issue-format-gate` hook refuses a body that follows neither shape.
- **Title** names the symptom or the outcome, not the fix, in about 70 characters: "Every feed item links to a 404", not "Fix feed links".
- **Type**: a bug is code doing the wrong thing now, a feature is new behaviour a user sees, a task is other work (infrastructure, refactor, docs), and an epic is a parent with no implementation of its own.
- **A bug a user can see** has numbered steps to reproduce with the URL, width and theme, and a screenshot of the wrong state, attached with `--attach '<path>'` and referenced in the body as `![<what it shows>](./<file>)`, under the form's screenshots field when it has one. Copy the image into a new `mktemp -d` folder, write the body file there, and pass both paths, the copy as `--attach` and the body as `--body-file`, so `./<file>` resolves.
- **Any other bug** has the failing command and its output in a fenced code block, with every secret, credential and piece of personal data removed, and no screenshot, a picture of a terminal included.
- **Every bug**, with an image or without, also follows the rules for issues under **Screenshots** in `references/formats.md` of the `core:review-loop` skill, such as the `Missing:` line for a screenshot of a visible bug that could not be taken: read them before writing the body.
- **Acceptance criteria** are each a command or an observable behaviour with its expected result. "Works correctly", "no regressions" and "or equivalent" are not criteria. Not knowing the check yet means the issue needs more investigation first.
- **Behaviour, not locations.** `file:line` belongs only in a dated comment that backs a claim about the code.
- **Owner** is the assignee field. No Owner section in the body.
- **Parents and blockers** use native sub-issues and `blocked_by`, never a checklist of issues in a body.
- **Blocked** means blocked outside the repo: a credential, an external account, a hosting choice or a human answer. The comment names what unblocks it and the command that fails. Waiting on unmerged work is a `blocked_by` edge.
- **Adjacent problems** get their own issue while the current work carries on. A fix the current task cannot be correct without goes in, and the PR body says why.
- **A confirmed vulnerability never goes in a public issue**, PR or comment. Tell the user and use the repo's private channel, such as a GitHub security advisory.

A new issue goes on the project board, when "Which board" in `references/board.md` of the `core:review-loop` skill finds one, with the fields the repo's `## Planning` section names.
