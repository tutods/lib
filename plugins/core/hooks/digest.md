Shared TutoDS conventions (plugin core). Load the named skill for detail.

- Git (git-conventions): Conventional Commits, small. Commit with an explicit pathspec, never a bare `git commit`. Commit or push only when asked. Never merge a PR without an explicit yes for that merge. A PR with conflicts is not delivered. A review of the user's own open PR ends posted on it as one review, without asking. On anyone else's PR, ask first. A vulnerability in a public repo goes to the user only.
- Code (code-style): no inline comments by default; one line only for a hidden constraint, workaround, security invariant or load-bearing order. No commented-out code, no TODO or FIXME unless asked. Public API gets JSDoc. A ternary picks between two plain values, never nested.
- Done (definition-of-done): done means typecheck, lint and tests passed, and you name which ran. Reproduce a bug before naming a cause. Touch only files in the task. Cite file:line you read this session.
- Security (security): never print or commit a secret value. Read one variable by name, never dump the environment. Never stage .env files. Endpoints, forms, URL fetches, headers and model features: load web-security.
- Hygiene (repo-hygiene): never swap build tooling as a side effect. A revert removes files, deps and dependent work. A config change is not done while a contradicting rule survives.
