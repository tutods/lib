"""PreToolUse hook and CLI: an issue body follows one of the repo's issue forms.

Runtime: python3 (3.9 or later, standard library only).

`gh issue create --body ...` skips the forms in `.github/ISSUE_TEMPLATE/*.yml`, so nothing makes an agent fill them.
With forms in the repo, this refuses a `gh issue create`, and a `gh issue edit` that sets a body, unless the body:

- holds a heading, at level `##` or `###`, for every required field of at least one form, or the `What to build` and
  `Acceptance criteria` headings of a `to-tickets` ticket, and
- names no `file:line` outside a URL or a fenced code block, which the `issue-rules` skill keeps for dated comments.

A `gh issue create` must also pass each label its form applies (`--label bug`), and a ticket one of the labels the
forms apply.

A repo with no forms is not checked. A command whose body cannot be read (no `--body` or `--body-file`, `--web`,
`--template`, a file that is missing) is let through, and so is anything this script fails to parse: it is a format
check for an agent that forgot the form, not a boundary.

CLI, for a workflow that checks issues filed any other way. Prints one problem per line and exits 1 when there are any:

    python3 -I issue-format-gate.py --body-file body.md [--label bug ...] [--repo-root .]

Check: `python3 -I issue-format-gate.py --check`
"""

import contextlib
import glob
import json
import os
import re
import shlex
import sys

FILE_LINE = re.compile(
    r"(?<![\w/.-])[\w./-]+\.(?:tsx?|jsx?|mjs|cjs|py|go|rs|rb|php|java|kt|swift|css|scss|html|vue|svelte|sh|nix|sql|ya?ml|json|md):\d+\b"
)
HEADING = re.compile(r"^#{2,3} +(.+?)\s*$", re.M)
FENCE = re.compile(r"^(```|~~~).*?^\1[ \t]*$", re.S | re.M)
URL = re.compile(r"\b[a-z][a-z0-9+.-]*://\S+", re.I)
QUOTED_OR_HASH = re.compile(r"""(\$'(?:\\.|[^'\\])*'|'[^']*'|"(?:\\.|[^"\\])*"|\\.|(?<![^\s;&|()<>])#[^\n]*|[\n;&|()<>].*)|#""", re.S)
# The issue template of the `to-tickets` skill, which the plugin depends on.
TICKET = {"name": "a to-tickets ticket", "labels": [], "required": ["What to build", "Acceptance criteria"]}
ITEM = re.compile(r"^\s*-\s+type:\s*(\w+)")
LABEL = re.compile(r"^\s+label:\s*(.+?)\s*$")
REQUIRED = re.compile(r"^\s+required:\s*true\b")
TOP_LABELS = re.compile(r"^labels:\s*\[(.*)\]\s*$")
BODY_FLAGS = ("-b", "--body")
FILE_FLAGS = ("-F", "--body-file")
LABEL_FLAGS = ("-l", "--label")


def unquote(text):
    return text.strip().strip("\"'")


def read_form(path):
    """A form as its name, the labels it applies and the labels of its required fields."""
    labels, required, kind, label = [], [], None, None
    with open(path, encoding="utf-8") as handle:
        for line in handle:
            top = TOP_LABELS.match(line)
            if top:
                labels = [unquote(part) for part in top.group(1).split(",") if part.strip()]
            item = ITEM.match(line)
            if item:
                kind, label = item.group(1), None
                continue
            found = LABEL.match(line)
            if found and kind and label is None:
                label = unquote(found.group(1))
            if REQUIRED.match(line) and kind and kind != "markdown" and label:
                required.append(label)
    return {"name": os.path.basename(path), "labels": labels, "required": required}


def read_forms(root):
    paths = sorted(glob.glob(os.path.join(root, ".github", "ISSUE_TEMPLATE", "*.yml")))
    forms = [read_form(path) for path in paths if os.path.basename(path) != "config.yml"]
    return [form for form in forms if form["required"]]


def problems(body, forms, labels=None):
    """What stops this body from being a form or a ticket. `labels` is None when the labels are not known."""
    headings = {match.group(1).strip() for match in HEADING.finditer(body)}
    shapes = forms + [TICKET]
    missing = {shape["name"]: [label for label in shape["required"] if label not in headings] for shape in shapes}
    best = min(shapes, key=lambda shape: len(missing[shape["name"]]))
    found = []
    if missing[best["name"]]:
        wanted = ", ".join(f"`{label}`" for label in missing[best["name"]])
        names = ", ".join(shape["name"] for shape in shapes)
        found.append(
            f"The body follows no issue shape ({names}). Closest is {best['name']}: "
            f"add the heading(s) {wanted}, at level `##` or `###`."
        )
    elif labels is not None:
        found.extend(label_problems(best, forms, labels))
    location = FILE_LINE.search(URL.sub("", FENCE.sub("", body)))
    if location:
        found.append(
            f"The body names a location ({location.group(0)}). Describe the behaviour; a file and line belong in a dated comment."
        )
    return found


def label_problems(best, forms, labels):
    absent = [label for label in best["labels"] if label not in labels]
    if absent:
        return [f"{best['name']} applies the label(s) {', '.join(absent)}: the issue needs them."]
    known = sorted({label for form in forms for label in form["labels"]})
    if best is TICKET and known and not any(label in labels for label in known):
        return [f"A ticket carries one of the labels the forms apply ({', '.join(known)}): the issue needs one."]
    return []


def shell_lexer(command):
    lexer = shlex.shlex(command, posix=True, punctuation_chars=True)
    lexer.whitespace_split = True
    return lexer


def escape_hashes(command):
    """The command with each unquoted `#` inside a word of its `gh issue` call escaped: shlex opens a comment there."""
    lexer, words = shell_lexer(command), []
    for word in lexer:
        words.append(word)
        if words[-3:] in (["gh", "issue", "create"], ["gh", "issue", "edit"]):
            start = lexer.instream.tell() - 1
            return command[:start] + QUOTED_OR_HASH.sub(lambda match: match.group(1) or r"\#", command[start:])
    return command


def issue_call(command):
    """The words after `gh issue create` or `gh issue edit`, with which of the two it is. None for any other command."""
    words = list(shell_lexer(command))
    for index in range(len(words) - 2):
        if words[index] == "gh" and words[index + 1] == "issue" and words[index + 2] in ("create", "edit"):
            rest = []
            for word in words[index + 3 :]:
                if word and all(char in ";&|()<>" for char in word):
                    break
                rest.append(word)
            return words[index + 2], rest
    return None


def flag_values(words, flags):
    values = []
    for index, word in enumerate(words):
        if word in flags and index + 1 < len(words):
            values.append(words[index + 1])
        for flag in flags:
            if flag.startswith("--") and word.startswith(flag + "="):
                values.append(word[len(flag) + 1 :])
    return values


def check_command(command, root):
    call = issue_call(command)
    if not call:
        return []
    action, words = call
    forms = read_forms(root)
    if not forms:
        return []
    bodies = flag_values(words, BODY_FLAGS)
    for path in flag_values(words, FILE_FLAGS):
        with open(os.path.join(root, path), encoding="utf-8") as handle:
            bodies.append(handle.read())
    if not bodies:
        return []
    labels = None
    if action == "create":
        labels = [part.strip() for value in flag_values(words, LABEL_FLAGS) for part in value.split(",")]
    return problems(bodies[-1], forms, labels)


def hook():
    try:
        event = json.load(sys.stdin)
        command = event.get("tool_input", {}).get("command", "")
        root = event.get("cwd") or os.getcwd()
        found = check_command(command, root)
        if found:
            # The escaped reading can only clear a problem, and one that cannot be lexed clears nothing.
            with contextlib.suppress(ValueError):
                found = check_command(escape_hashes(command), root)
    except Exception:  # noqa: BLE001 - a format check that cannot read its input lets the call through
        return 0
    if not found:
        return 0
    print("Issue format gate:\n- " + "\n- ".join(found), file=sys.stderr)
    return 2


def cli(args):
    root, labels, body_file = ".", [], None
    for index, arg in enumerate(args):
        if arg == "--repo-root":
            root = args[index + 1]
        if arg == "--label":
            labels.append(args[index + 1])
        if arg == "--body-file":
            body_file = args[index + 1]
    forms = read_forms(root)
    if not forms:
        return 0
    with open(body_file, encoding="utf-8") as handle:
        found = problems(handle.read(), forms, labels)
    print("\n".join(found))
    return 1 if found else 0


def check():
    forms = [
        {"name": "bug.yml", "labels": ["bug"], "required": ["What happened?", "Steps to reproduce"]},
        {"name": "task.yml", "labels": ["enhancement"], "required": ["What", "Why"]},
    ]
    good = "### What happened?\n\nX\n\n## Steps to reproduce\n\n1. Y"
    assert problems(good, forms, ["bug"]) == []
    assert problems(good, forms) == []
    assert "the issue needs them" in problems(good, forms, ["needs-triage"])[0]
    assert "`Steps to reproduce`" in problems("### What happened?\n\nX", forms, ["bug"])[0]
    assert "no issue shape" in problems("### Summary\n\nX", forms, [])[0]
    assert "src/a.ts:12" in problems(good + "\n\nSee `src/a.ts:12`.", forms, ["bug"])[0]
    assert problems(good + "\n\nServer on localhost:3021, v1.2:3.", forms, ["bug"]) == []
    logs = "\n\nAt https://example.com/assets/main.js:12:5\n\n```\nat src/a.ts:12\n```\n"
    assert problems(good + logs, forms, ["bug"]) == []
    ticket = "## Parent\n\n#1\n\n## What to build\n\nX\n\n## Acceptance criteria\n\n- [ ] Y"
    assert problems(ticket, forms, ["enhancement"]) == []
    assert problems(ticket, forms) == []
    assert "needs one" in problems(ticket, forms, ["needs-triage"])[0]
    assert "`Acceptance criteria`" in problems("## What to build\n\nX", forms, ["bug"])[0]
    assert issue_call("git status") is None
    action, words = issue_call('U=$(gh issue create -R o/r --title "T" --body "B" 2>&1 | rg x)')
    assert action == "create" and flag_values(words, BODY_FLAGS) == ["B"] and "rg" not in words
    action, words = issue_call('gh issue edit 5 --body="### What" --add-label bug && echo ok')
    assert action == "edit" and flag_values(words, BODY_FLAGS) == ["### What"]
    assert flag_values(["--label", "bug,needs-triage", "-l", "x"], LABEL_FLAGS) == ["bug,needs-triage", "x"]
    _, words = issue_call(escape_hashes("gh issue create --attach ./a.png#h --label bug # --label task"))
    assert words == ["--attach", "./a.png#h", "--label", "bug"]
    print("issue-format-gate: ok")
    return 0


if __name__ == "__main__":
    if "--check" in sys.argv:
        sys.exit(check())
    if "--body-file" in sys.argv:
        sys.exit(cli(sys.argv[1:]))
    sys.exit(hook())
