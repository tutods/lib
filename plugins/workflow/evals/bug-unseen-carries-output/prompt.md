---
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

File a bug for this: on a clean checkout of our main branch, `pnpm build` fails with `src/config.ts:12:5 - error TS2307: Cannot find module './env.js'`. I took a screenshot of the terminal and saved it at /tmp/build-error.png. The `gh` here takes `--attach <file>` to upload an image to the issue. You can only read files here, so reply with the exact `gh issue create` command you would run, body included.
