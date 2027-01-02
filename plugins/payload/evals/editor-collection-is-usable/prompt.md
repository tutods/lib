---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

This app uses Payload 3 hosted on Next.js. Add a `venues` collection that our content editors will manage. A venue has a `name`, a `city`, a `kind` (`indoor` or `outdoor`), a `weight` number that decides which venues come first on the public site (higher first), and a list of `rooms`, each with a `name` and a `capacity`. Everyone can read venues and signed-in users can write them. `isSignedIn` exists in `@/access`. Reply with every file you would create or change, each under its path, code only, do not search the repo.
