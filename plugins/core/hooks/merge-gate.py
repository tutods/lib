"""PreToolUse hook: an agent merges a PR into a gated branch only after the review loop ended ready on its head commit.

Runtime: python3 (3.9 or later, standard library only) and the GitHub CLI `gh`, authenticated.

Opt-in. Without `CORE_MERGE_GATE_BRANCHES` the hook does nothing. Set it in the repo's `.claude/settings.json`, branch
names separated by commas or spaces:

    {"env": {"CORE_MERGE_GATE_BRANCHES": "main,develop"}}

With the gate on, a PR whose base is a gated branch needs a comment whose first line is `## Review loop: ready` and
which holds the lines "- Head: `<full sha of the PR head>`" and "- Base: `<the branch the PR targets>`", as the `review-loop` skill posts them. A comment whose Base is not the PR's current base does not count, so a stacked PR that GitHub retargets to a gated branch needs a new loop. PRs into other
branches and PRs opened by Renovate or Dependabot pass. The merge command must also carry
`--match-head-commit <that sha>`, so GitHub refuses it when a commit was pushed after the check. The one merge that can be checked is a plain `gh pr merge <n>` as the
whole command: any other shape of merge (a chain, a pipe, `gh api`, an MCP `merge_pull_request` tool) is denied
whatever its base. A command or PR that cannot be read is denied with exit 2, and so is every Bash call of an opted-in
repo on a machine without a working python3.

Limits: this catches a skipped or unfinished review loop, not a forged one and not a merge hidden on purpose. The
comment's author is not verified, so anyone who can comment can satisfy it. Only a command that spells `gh pr merge`
or a merge endpoint of `gh api` is seen: a shell wrapper (`bash -c`, `eval`, a pipe into `sh`), a variable or a
substitution standing for `gh` or its subcommand, a merge inside backticks or a quoted `$(...)`, a `gh` alias, a
script, `curl` and a GraphQL query read from a file are not. A heredoc body is not read, and a quoted `<<X` hides the
lines up to a line `X` the same way. An assignment in front of `gh` other than `GH_REPO=` is not read, and a tool
other than Bash that runs a shell is not hooked. `git merge` plus `git push` is not seen. The GitHub UI, a `!` command and a session that edits the settings
go around it. Branch protection on GitHub is the real boundary.

Check: `python3 -I merge-gate.py --check`
"""

import json
import os
import re
import shlex
import subprocess
import sys

GATE_ENV = "CORE_MERGE_GATE_BRANCHES"
READY = "## Review loop: ready"
PIN = "--match-head-commit"
# `gh` reports an app's login with this prefix. Any other bot is gated: an agent can open a PR through an app or a bot token.
BOTS = ("app/renovate", "app/dependabot")
VALUE_FLAGS = (
    "-R",
    "--repo",
    "-b",
    "--body",
    "-F",
    "--body-file",
    "-t",
    "--subject",
    "-A",
    "--author-email",
    "--match-head-commit",
)
WRITE_FLAGS = ("-X", "--method", "-f", "-F", "--field", "--raw-field", "--input")
ENDPOINT = re.compile(r"[^\s=]*pulls/[^/\s]+/merge(?:[/?#]\S*)?")
MUTATION = re.compile(r"mergePullRequest|enablePullRequestAutoMerge")
HEREDOC = re.compile(r"(?<!<)<<(?!<)-?\s*(['\"]?)([\w.-]+)\1([^\n]*)\n.*?^\s*\2[ \t]*$", re.S | re.M)
ASSIGNMENT = re.compile(r"[A-Za-z_]\w*=")
FIELDS = "number,baseRefName,author,headRefOid,comments"
CLUSTER = re.compile(r"-[^-].")
COMMENT = re.compile(r"""('[^']*'|"(?:\\.|[^"\\])*"|\\.)|(?<![^\s;|&(])(?<!\\\n)#[^\n]*""")
OTHER = "other"
PLAIN = (
    "Merge with a plain `gh pr merge <n>` as the whole command, so the merge gate can check the PR. Flags are "
    "fine when each is written on its own (`-m -d`, `-R o/r`); a chain, a pipe, a redirect, a word in front of "
    "`gh` other than a `NAME=value` assignment, `gh api` or a merge tool is not."
)


def segments(command):
    """The simple commands of a shell line, each a list of unquoted words."""
    # A heredoc body is text, not commands. Comments go by the shell's rule: shlex would also cut at a `#` inside a word.
    command = COMMENT.sub(lambda match: match.group(1) or "", HEREDOC.sub(r"\3", command))
    # A line continuation is joined after the comments are gone: a comment ends at its newline, backslash or not.
    command = command.replace("\\\n", "")
    lexer = shlex.shlex(command.replace("\n", " ; "), posix=True, punctuation_chars=True)
    lexer.whitespace_split = True
    lexer.commenters = ""
    found = [[]]
    for word in lexer:
        if word and not word.strip("();<>|&"):
            found.append([])
        else:
            found[-1].append(word)
    return [segment for segment in found if segment]


def parse(words):
    """The positionals, the flags, the `-R` repo and the pinned head of a `gh` call. A value flag takes the next word, once."""
    names, flags, repo, pin, taker = [], [], None, None, None
    for word in words:
        if taker:
            if taker in ("-R", "--repo"):
                repo = word
            elif taker == PIN:
                pin = word
            taker = None
        elif word.startswith("-"):
            flags.append(word)
            if word in VALUE_FLAGS:
                taker = word
            elif word.startswith("--repo="):
                repo = word.removeprefix("--repo=")
            elif word.startswith(PIN + "="):
                pin = word.removeprefix(PIN + "=")
        else:
            names.append(word)
    return names, flags, repo, pin


def classify(segment):
    """`(selector, repo, pin)` of a plain merge, OTHER for a merge that cannot be checked, or None."""
    # A leading assignment is never the command, whatever its value ends in (`GH_CONFIG_DIR=~/.config/gh`).
    lead = next((i for i, word in enumerate(segment) if not ASSIGNMENT.match(word)), len(segment))
    start = next((i for i in range(lead, len(segment)) if os.path.basename(segment[i]) == "gh"), None)
    if start is None:
        return None
    call = segment[start + 1 :]
    names, flags, repo, pin = parse(call)
    if names[:1] == ["api"]:
        # A bare GET of the merge endpoint only reads the merge state.
        writes = any(word.startswith(WRITE_FLAGS) for word in call) and any(map(ENDPOINT.fullmatch, names[1:]))
        mutates = any("query=" in word and MUTATION.search(word) for word in call)
        return OTHER if writes or mutates else None
    if names[:2] != ["pr", "merge"]:
        return None
    # `-db 5 7`, `-Ro/r` and `-R=o/r` hide a flag's value from `parse`.
    if any(CLUSTER.match(word) for word in flags):
        return OTHER
    # A help call or a cancelled auto-merge merges nothing, and a lookup would deny it on a PR with no ready comment.
    if {"-h", "--help", "--disable-auto"} & set(flags):
        return None
    if not all(ASSIGNMENT.match(word) for word in segment[:start]):
        return OTHER
    env = next((word.removeprefix("GH_REPO=") for word in reversed(segment[:start]) if word.startswith("GH_REPO=")), None)
    return "".join(names[2:3]), repo or env, pin


def refusal(command, view, gated):
    """Why the command is denied, or None."""
    try:
        parts = segments(command)
    except ValueError:
        bare = re.sub(r"[\\'\"]", "", command).lower()
        if re.search(r"\bgh\b", bare) and "merge" in bare:
            return f"The command names `gh` and a merge and could not be parsed. {PLAIN}"
        return None
    found = [kind for kind in map(classify, parts) if kind]
    if not found:
        return None
    if OTHER in found or len(parts) > 1:
        return PLAIN
    selector, repo, pin = found[0]
    pr = view(selector, repo)
    if pr["baseRefName"] not in gated or pr["author"].get("login") in BOTS:
        return None
    head = pr["headRefOid"]
    for comment in pr["comments"]:
        lines = comment["body"].splitlines()
        if lines[:1] == [READY] and f"- Head: `{head}`" in lines and f"- Base: `{pr['baseRefName']}`" in lines:
            if pin == head:
                return None
            # Without the pin, a commit pushed after this check would be merged unreviewed.
            return f"The review loop ended ready on {head[:7]}. Merge that commit only: add `{PIN} {head}` to the command."
    return (
        f"PR #{pr['number']} targets `{pr['baseRefName']}` and has no `{READY}` comment for its head commit "
        f"{head[:7]} and this base: the review loop has not ended ready on this commit and base. Ask the user to run /core:review-loop."
    )


def gh_view(cwd):
    def view(selector, repo):
        args = ["gh", "pr", "view", *([selector] if selector else []), *(["-R", repo] if repo else [])]
        done = subprocess.run(
            [*args, "--json", FIELDS], cwd=cwd, capture_output=True, text=True, check=True, timeout=30
        )
        return json.loads(done.stdout)

    return view


def check():
    head = "0123456789abcdef0123456789abcdef01234567"
    ready = f"{READY}\n\n- Head: `{head}`\n- Base: `main`\n- Rounds: 2 specialist"
    seen = []

    def pr(comments, base="main", login="someone"):
        return {
            "number": 7,
            "baseRefName": base,
            "author": {"login": login, "is_bot": login.startswith("app/")},
            "headRefOid": head,
            "comments": [{"body": body} for body in comments],
        }

    def denied(command, found=None):
        def view(selector, repo):
            seen.append((selector, repo))
            return found or pr([])

        return refusal(command, view, {"main"}) is not None

    reviewed = pr(["## Review round 1: clean", ready])
    pinned = f"gh pr merge 7 {PIN} {head}"
    assert not denied(f"{pinned} --merge --delete-branch", reviewed) and not denied(f"({pinned})", reviewed)
    assert not denied(f"gh pr merge 7 {PIN}={head}", reviewed)
    assert denied("gh pr merge 7", reviewed) and denied(f"gh pr merge 7 {PIN} {head[::-1]}", reviewed)
    assert denied(f"gh pr merge 7 -b '{PIN} {head}'", reviewed)
    assert denied(f"({pinned})")
    assert not denied(f"GH_REPO=o/r /usr/local/bin/{pinned}", reviewed) and seen[-1] == ("7", "o/r")
    assert not denied("gh pr merge 7", pr([], base="topic")) and not denied("gh pr merge 7", pr([], login="app/renovate"))
    assert denied(pinned, pr([], login="app/some-agent"))
    for comments in (
        [],
        ["## Review round 1: findings"],
        [ready.replace(head, head[::-1])],
        [f"quote:\n{ready}"],
        [ready.replace("ready", "readyx")],
        [f"{READY}\n\nmentions {head} outside the Head line"],
        [ready.replace("ready", "stopped: budget")],
        [ready.replace("- Base: `main`\n", "")],
        [ready.replace("`main`", "`topic`")],
    ):
        assert denied("gh pr merge 7 --merge", pr(comments)), comments
    for command, selector in (
        ("gh pr merge", ("", None)),
        ("gh pr merge --auto -R o/r -b 'a && b' 12", ("12", "o/r")),
        ("gh pr -R o/r merge 7", ("7", "o/r")),
        ("gh --repo=o/r pr 'merge' https://github.com/o/r/pull/9", ("https://github.com/o/r/pull/9", "o/r")),
        ("gh pr merge --match-head-commit abc123 7", ("7", None)),
        ("gh pr merge 7 -b '-h'", ("7", None)),
        ("gh pr merge 7 --body --help", ("7", None)),
        ("gh pr \\\n merge 7", ("7", None)),
        ("gh pr m'e'rge 7", ("7", None)),
        ("gh pr mer\\ge 7", ("7", None)),
        ("gh pr merge 7 # after the loop", ("7", None)),
        ('gh pr merge 7 -b "closes #12"', ("7", None)),
        ("gh pr merge 7 # isn't reviewed", ("7", None)),
        ("GH_CONFIG_DIR=~/.config/gh gh pr merge 7", ("7", None)),
        ("gh pr merge -b -b 7", ("7", None)),
        ("gh pr merge 7 -b --repo=x/y", ("7", None)),
        ("gh pr merge 7 -t -R x/y", ("7", None)),
        ("GH_REPO=a/b gh pr merge 7 -R o/r", ("7", "o/r")),
        ("GH_REPO=a/b GH_REPO=c/d gh pr merge 7", ("7", "c/d")),
        ("gh pr merge 7 --body-file - <<'EOF'\nit's reviewed\nEOF", ("7", None)),
    ):
        assert denied(command) and seen[-1] == selector, command
    looked = len(seen)
    for command in (
        "gh pr merge 7 && gh pr merge 8",
        "cd elsewhere && gh pr merge 7",
        'echo "gh pr merge 7"; gh pr merge 8',
        "echo 9 | xargs gh pr merge",
        "command gh pr merge 7",
        "gh api -X PUT repos/o/r/pulls/31/merge",
        "gh api -X PUT 'repos/o/r/pulls/5/merge?x=1'",
        "gh api --method=PUT /repos/o/r/pulls/31/merge -f merge_method=merge",
        "gh api graphql -f query='mutation { mergePullRequest(input: {}) { clientMutationId } }'",
        "gh pr merge 7 -b 'unclosed",
        "gh pr merge 7 2>&1",
        "echo a#b && gh pr merge 7",
        'echo "a #" ; gh pr merge 7',
        "echo hi # note \\\ngh pr merge 7",
        "echo $(true)#x; gh pr merge 7",
        "echo a\\\n#b; gh pr merge 7",
        "cat <<<X\ngh pr merge 7\nX",
        "gh pr merge -db 5 7",
        "gh pr merge -b -b -db 7",
        "gh pr merge 7 -Ro/r",
        "gh pr merge 7 -R1o/r",
        "gh pr merge 7 -R=o/r",
    ):
        assert denied(command, reviewed), command
    for command in (
        "ls",
        "git merge origin/main",
        "gh pr view 7 && git merge origin/main",
        'git commit -m "gh pr merge" -- file',
        "rg 'gh pr merge' docs",
        "gh pr merge --help",
        "gh pr comment 7 --body merge",
        "gh pr list --search merge",
        "echo it's a merge",
        "gh pr merge 7 -h",
        "gh api repos/o/r/issues/$n/sub_issues",
        "gh api graphql -f query='{ viewer { login } }'",
        "gh api graphql -f query='query($o: String!) { viewer { login } }' -f o=$O -f body=@note.md",
        "gh api repos/o/r/issues/5/comments -f body='see pulls/5/merge'",
        "gh api repos/o/r/pulls/5/merge",
        "gh pr comment 7 --body-file - <<'EOF'\nthe gate isn't merged yet; gh pr merge 7 waits\nEOF",
        "git commit -F - -- f <<X\nfix: gh pr merge gate\nX",
        "gh pr comment 7 --body-file - <<'END-NOTE'\nit's: gh pr merge gate\nEND-NOTE",
        "gh pr merge --disable-auto 7",
        "gh pr merge 7 \\\n  --help",
        "gh pr view 7 # merge status isn't known",
        "# don't merge yet\ngh pr view 7",
        "echo hi # gh pr merge 7",
        'git commit -m "fix: the pr merge gate" -- scripts/bash',
        "gh pr merge 7 -b '-md' --help",
        "git commit -m \"$(cat <<'EOF'\nfix: the gh pr merge gate\nEOF\n)\" -- $F",
        'git commit -m "fix: pr merge gate" -- $F',
    ):
        assert not denied(command), command
    assert len(seen) == looked, "only a plain merge looks a PR up"
    print("ok")


def main():
    gated = set(re.split(r"[,\s]+", os.environ.get(GATE_ENV, ""))) - {""}
    if not gated:
        return
    try:
        call = json.load(sys.stdin)
        tool = call.get("tool_name", "Bash")
        if tool == "Bash":
            reason = refusal(call["tool_input"]["command"], gh_view(call.get("cwd")), gated)
        elif "merge_pull_request" in tool:
            reason = PLAIN
        else:
            reason = None
    except BaseException:
        # Exit 2 is the only failing exit code that blocks the call.
        print("merge-gate: the command or the PR could not be read, merge denied.", file=sys.stderr)
        sys.exit(2)
    if reason:
        output = {"hookEventName": "PreToolUse", "permissionDecision": "deny", "permissionDecisionReason": reason}
        print(json.dumps({"hookSpecificOutput": output}, separators=(",", ":")))


if __name__ == "__main__":
    if sys.argv[1:] == ["--check"]:
        check()
    else:
        main()
