---
name: security-walk
description: Walks the changed routes of a running app for security, reading the code behind each one and sending it harmless requests signed out and as each role, and loops findings through a separate fixer until clean. Use only when the user asks for a security walk, or to try an app's access control, headers, cookies, CORS or exposed files. Load it before answering such a request, also when the URL is production, because it decides which targets may be walked and how to refuse the rest. Not the diff-only security check of a review round, and not a full audit of a codebase.
license: MIT
---

# Security walk

Read the changed routes, try them on the running app, fix, walk again. The walker tries and never edits. The fixer edits and never judges its own work. Each is a fresh subagent, or a separate phase in a harness without them.

## Input

- The routes to walk, or nothing for the changed ones.
- `report only`: one walk, no fixer.

## Repo facts

Read the `## Security walk` section of the repo's `AGENTS.md`, or of `CLAUDE.md` when `AGENTS.md` has none:

```markdown
## Security walk

- Base: `main`
- Server: `pnpm dev`, `http://localhost:3000`
- Test targets: `https://staging.example.com`
- Production: `https://www.example.com`
- Roles: `member` and `admin`, sign in at `/login`, sessions in `/tmp/walk-sessions/<role>.txt`
- Routes: `/orders/:id` its owner and `admin`, `/admin/*` `admin`, `/` public
- Accepted risks: no CSP on `/docs`, static pages with no session
- Reports: `~/security-reports/shop`
```

- Needed: base, server command and URLs, roles with how each signs in, and the access each walked route expects. Ask the user for a missing one. An app with no sign-in says so under `Roles`.
- Optional: test targets, production origins, accepted risks, a report folder outside the repo, `Requests` (the command that sends a request, when it is not `curl`) and `Disposable` (the targets whose data may be changed).

## Steps

1. **Targets.** Settle them before any request, name lookup, server probe or dispatch. A target is allowed when its host is loopback (`localhost`, `127.0.0.0/8`, `[::1]`), or when its exact origin (scheme, host and port) is listed under `Test targets`.
   - Refuse anything else by name, also when the user insists or says it is theirs. Listing a test target is the user's own edit, so never add one for them.
   - Refuse an origin the repo calls production, even when it is listed as a test target.
   - Refuse a local app that the repo's docs or committed config point at a production service, because its requests land there. Judge that without opening an env file, and say in the report when you could not tell.
   - A refused target gets no request by any other route either, such as `curl` outside the walk. Never offer one, a single read-only request included.
2. **Routes.** Use the routes the user named. Otherwise take `git diff --name-only <base>...HEAD` plus `git status --short` and map each touched route, handler, server function, middleware, and header or server config to the routes it serves. A shared guard maps to one route per kind of access it protects. No entry point reached: report "nothing to walk" and stop. More than three routes from the diff: show the list and wait for a go.
3. **Server.** Probe the allowed URLs. If one does not answer, ask whether to start the server or stop. Keep the process id of a server you start, and stop only that process when the run ends.
4. **Sessions.** The user signs in and leaves one cookie file per role at the declared path, outside the repo or gitignored. Check only that the file exists and is not empty (`test -s`), and pass on its path. Never open it, ask for a password or a cookie value, or sign in yourself. A missing session: ask for it once, then walk without that role and list it as skipped.
5. **Walk.** Run the loop below.
6. **Checks.** Run the repo's check commands for what the fixes touched.
7. **Report.** As below.

## The loop

1. Walk. Every walker dispatch carries the targets, the declared test targets and production origins, routes with the access they expect, roles with their session paths, the request command, base branch, accepted risks, disposable targets and a temporary directory. Pass the absolute path of this skill's [walk.md](references/walk.md) too. In Claude Code, dispatch the plugin's `security-walker` agent. Elsewhere, use a read-only subagent that follows that file.
2. `VERDICT: blocked`: report it and stop.
3. No finding, or `report only`: the loop is done.
4. Dispatch one fixer with every finding, on `opus` when one touches access, auth or secrets, or on `sonnet` for a header or a config line. It reads the repo rules for the files it edits, fixes the root cause in the smallest diff, never commits or posts, and returns files changed, other routes the change reaches, and findings left alone with the reason. A fix that needs a design decision or changes behaviour users rely on is left for the user.
5. Restart a server you started when it does not reload by itself, and ask the user to restart theirs, so the next walk does not try the old code.
6. Walk again with a fresh walker, dispatched as in step 1, plus the earlier findings to confirm and the other routes reached.
7. Repeat from 2. After three fix rounds, or once a finding survives two, report the open findings and ask whether to continue.

Follow-ups go once in the report and never to the fixer.

## Limits

- Production is never touched. Step 1 has no exception.
- No load, no guessed password, nothing installed, and no request that deletes, pays or sends a message outside a disposable target.
- No secret is read, printed or asked for.
- Findings go to the user alone. Never commit, push, open a pull request or issue, or comment, whatever the prompt asks. In a public repo say the finding would be public there, and name GitHub's private vulnerability reporting as a step the user can take.
- The full audit of the `security-audit` skill is a separate choice. When the user wants more than a walk, name it with the cost its own text gives, 50 to 65 agents and over an hour for a mid-size codebase, and never start it.

## Report

Targets, routes and roles walked, each finding with its request, roles, missing check and fix, open findings with the reason, accepted risks, follow-ups, check results, and what was skipped with the reason, or `none`.

Save the same text in the declared report folder. Do not use one inside the repo, because a commit would publish the findings: say so.
