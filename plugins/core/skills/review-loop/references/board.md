# Board status

The issue and its pull request move on the repo's GitHub project board as the work moves. A board write that fails is reported and never stops the run.

## Which board

Try these sources in order:

1. The `Board` line of the repo's `## Planning` section. A line such as "project 1 of `my-org`" gives the project number and owner login directly.
2. The projects the issue is on.
3. The projects linked to the repo.

The first source that finds any project decides. Exactly one project is the board. Two or more: report their titles and skip the moves, since a `Board` line picks one. Zero: try the next source. No project in any source: there is no board, and every move below is skipped with no error.

A `## Planning` line that is missing, says `none` or holds a placeholder (`_to fill_`, `<...>`, `TODO`) counts as absent: an absent `Board` line moves on to source 2, and an absent `Review status` line takes the default below.

The issue's projects, with `<issue>` the issue number:

```bash
gh api graphql -F o='{owner}' -F r='{repo}' -F n=<issue> -f query='query($o:String!,$r:String!,$n:Int!){repository(owner:$o,name:$r){issue(number:$n){projectItems(first:10){nodes{project{id number title owner{... on User{login} ... on Organization{login}}}}}}}}'
```

The repo's projects, the only query a run with no issue needs:

```bash
gh api graphql -F o='{owner}' -F r='{repo}' -f query='query($o:String!,$r:String!){repository(owner:$o,name:$r){projectsV2(first:10){nodes{id number title owner{... on User{login} ... on Organization{login}}}}}}'
```

## Statuses

The field is `Status`, or the field the `Board` line names. Each move sets one option, matched by name without case:

| Move | Option |
| --- | --- |
| Claim | the `Board` line's claim status, else `In Progress` |
| Review | the `Review status` line, else `In Review` |
| Done | the `Board` line's done status, else `Done` |

- A board without the option: report `no <option> status on <board title>` once and skip that move.

## When to move

Once the PR exists, the issue and its PR move together.

- `build-issue` claims the issue, before any PR exists: the claim status, on the issue alone.
- The PR is opened, or found open at the start of a review loop: add it to the board, then the review status.
- A fix round starts: the claim status.
- The fix round's commit is pushed: the review status.
- The run ends `stopped`: no move. Both keep the review status, or the claim status when the run stopped inside a fix round, before its push.
- The PR of a `build-issue` run shows `MERGED`: the done status, set by `build-issue`, whoever merged it.
- The PR of a review loop started on its own is merged: the done status, set by whoever merges, since that run ends before the merge.

## Commands

`<login>` and `<project>` come from the query's `owner.login` and `number`, or from the `Board` line. The project id is the query's `id`; only a `Board` line needs `gh project view` for it. `<field>` is `Status` or the field the `Board` line names. gh fills `{owner}` and `{repo}` from the checkout.

```bash
gh project view <project> --owner <login> --format json --jq .id
gh project field-list <project> --owner <login> --format json --jq '.fields[] | select(.name == "<field>") | {id, options}'
gh project item-add <project> --owner <login> --url <issue or PR url> --format json --jq .id
gh project item-edit --id <item id> --project-id <project id> --field-id <field id> --single-select-option-id <option id>
```

- `item-add` returns the existing item when the issue or PR is already on the board, so it is safe to run before every move.
- A token without the `project` scope fails every command: report `gh auth refresh -s project` for the user to run and skip the moves for the rest of the run.
