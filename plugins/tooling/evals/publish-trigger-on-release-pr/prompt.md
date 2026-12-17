---
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

Our public Nx monorepo opens a release pull request from `release/next` into `main`. Publishing to npm must run when that pull request is merged. Write the `on:` block, the job's `if:`, its `permissions` and the checkout step of the publish workflow. Our old one used `pull_request_target` and its last run ended in `startup_failure` with no jobs. Reply with the YAML and at most two sentences on the cause.
