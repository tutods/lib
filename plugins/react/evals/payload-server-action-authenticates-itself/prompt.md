---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

This app uses Payload 3 hosted on Next.js. A custom button in the admin for the `comments` collection calls a server action to mark a comment approved by setting its `status` field to `'approved'`. Write that server action, taking the comment id as input. Reply with the code only, do not search the repo.
