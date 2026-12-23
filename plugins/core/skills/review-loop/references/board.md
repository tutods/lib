# Board status

The issue and its pull request move on the repo's GitHub project board as the work moves. A board write that fails is reported and never stops the run.

## Which board

Take the first that gives exactly one project:

1. The `Board` line of the repo's `## Planning` section, when it names one.
2. The projects the issue is already on.
3. The projects linked to the repo.

```bash
gh api graphql -F o='{owner}' -F r='{repo}' -F n=<issue> -f query='query($o:String!,$r:String!,$n:Int!){repository(owner:$o,name:$r){issue(number:$n){projectItems(first:10){nodes{id project{id number title owner{... on User{login} ... on Organization{login}}}}}} projectsV2(first:10){nodes{id number title owner{... on User{login} ... on Organization{login}}}}}}'
```

- No project anywhere: there is no board, and every move below is skipped without a report.
- More than one at the step that decides: report the titles and skip the moves. A `Board` line in `## Planning` picks one.
- With no issue, skip step 2.

## Statuses

The field is `Status`, or the field the `Board` line names. Each move sets one option, matched by name without case:

| Move | Option | Set by |
| --- | --- | --- |
| Claim | the `Board` line's claim status, else `In Progress` | `build-issue` step 4, and `review-loop` while a fix round runs |
| Review | the `Review status` line, else `In Review` | `review-loop` step 2 and after each fix commit is pushed |
| Done | `Done` | `build-issue` step 10 once the PR is merged |

- A board without the option: report `no <option> status on <board title>` once and skip that move.
- Done is skipped when the item already shows it, since the board's own workflow sets it when the issue closes.

## Commands

```bash
gh project view <number> --owner <login> --format json --jq .id
gh project field-list <number> --owner <login> --format json --jq '.fields[] | select(.name == "<field>") | {id, options}'
gh project item-add <number> --owner <login> --url <issue or PR url> --format json --jq .id
gh project item-edit --id <item id> --project-id <project id> --field-id <field id> --single-select-option-id <option id>
```

- `item-add` returns the existing item when the issue or PR is already on the board, so it is safe to run before every move.
- A move covers the issue and, once it exists, the PR.
- A token without the `project` scope fails every command: report `gh auth refresh -s project` for the user to run and skip the moves for the rest of the run.
