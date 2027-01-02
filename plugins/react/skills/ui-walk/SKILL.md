---

name: ui-walk
description: Walks changed UI in a real browser, desktop first and then mobile and tablet, and loops findings through a separate fixer until clean. Use after a user interface change, before calling it done, when asked to walk or visually check a page, or to capture its screens before a change. Requires a browser automation tool that can set the viewport, take screenshots and read console and network activity.
license: MIT
---

# UI walk

Walk the changed routes, fix, walk again. The walker looks and never edits. The fixer edits and never judges its own work. Each is a fresh subagent where the harness has them, and snapshots stay with the walker. Without subagents, do the walk and the fixes as separate phases and re-walk after every fix.

This run never commits, pushes or opens a pull request.

## Repo facts

Read them from the repo's `AGENTS.md` or `CLAUDE.md`, from a `## UI walk` section when it has one:

- browser tool
- base branch
- dev server command and base URLs
- how to switch themes, if the app has more than one
- check commands (type check, lint, tests)
- how to sign in, if routes need it
- rule files the walk grades against, optional
- widths for the touch-target check, optional
- extra instructions for the fixer brief, optional
- where to save walk rounds when no pull request is open, optional

Ask the user for a missing fact that is not marked optional. Without a suitable browser tool, report that and stop.

## Steps

1. **Routes.** Use the routes the user named. Otherwise take `git diff --name-only <base>...HEAD` plus `git status --short` and map each touched UI file to the routes that render it. A shared component maps to one route per kind of page that renders it. No UI file touched: report "nothing to walk" and stop. More than three routes: show the list and wait for a go. Then find the navigation breakpoint in the repo's rules or layout. None found: say so in the report.
2. **Server.** Probe the base URLs. If one does not answer, ask whether to start the dev server or stop. Stop any server you started when the run ends.
3. **Desktop pass.** Run the loop at width 1440, in each theme.
4. **Narrow pass.** Run the loop at 320 in each theme, and in the default theme at 768, 1024, and, when not already walked, the navigation breakpoint, 1px below it and each repo touch-target width. A route's shot width and theme, where its screenshot is taken, are the caller's, else 1440 in the default theme: one not walked by then is walked here too. Each re-walk after a fix also covers 1440 and the shot width and theme.
5. **Checks.** Run the repo's check commands for what the fixes touched.
6. **Taste.** Ask the user about each `taste` finding: fix it, or dismiss it with a reason. A fix gets one more fixer, a walk dispatched as in loop step 1 at the finding's width, 1440 and the shot width and theme, and the checks again.
7. **Report.** Routes, widths and themes walked, each finding with its fix and files, open findings with the reason, dismissed items, follow-ups, skipped states, check results, and, when nothing but follow-ups and dismissed items is left, the latest `shot:` line per route from a walk run since the last fix. Otherwise, and for a route with no such line, say why it has no after shot.

## Capture only

A caller that wants the screens before a change asks for a capture only, on the routes it names. Run step 2, then one walker dispatch as in loop step 1, marked capture only, with no base branch, loop, checks or fixes. Report its `blocked:`, `shot:` and `skipped:` lines.

## The loop

1. Walk. Every walker dispatch carries the base URLs, routes, widths with themes, base branch, theme switch, the repo's rule files and touch-target widths when it gives them, a screenshot directory, the caller's or else a temporary one, and the caller's shot width and theme when it names them. Mark the first dispatch of the desktop pass `once`, and a later walk only when it brings a finding from walk.md's **Once checks** to confirm. Either one carries `menu widths`, every width steps 3 and 4 walk. A restart after `blocked` keeps the mark. Pass the absolute path of this skill's [walk.md](references/walk.md) too. In Claude Code, dispatch the plugin's `ui-walker` agent. Elsewhere, use a read-only subagent that follows that file.
2. `VERDICT: blocked`: report it and stop. For a sign-in block, the user signs in and the pass restarts.
3. No finding besides `taste`: the pass is done.
4. Dispatch one fixer on `sonnet`, or on `opus` when a finding spans several files or touches access, auth or secrets, with every finding except `taste`, plus the repo's fixer instructions, when it gives any. It reads the repo rules for the files it edits, fixes the root cause in the smallest diff, and returns files changed, other screens the change reaches, and findings left alone with the reason. A fix that needs a design decision or changes behaviour users rely on is left for the user.
5. Walk again with a fresh walker, dispatched as in step 1 with the same routes, widths and themes, plus the earlier findings to confirm and the other screens reached.
6. Repeat from 2. After three fix rounds, or once a finding survives two, report the open findings and ask whether to continue.

Follow-ups are defects the change did not cause. List each once in the report and never send them to the fixer.

A clean walk leaves one shot per route walked, not one per pass: the after shot, as [walk.md](references/walk.md) says.

Post to a pull request only if the repo's instructions or the caller say so, and then as one comment that is rewritten after every walk round, never one comment per round. With no pull request open and a save location from the repo, save each round there as a file holding the text the comment would carry.
