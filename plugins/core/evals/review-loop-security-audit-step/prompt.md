---
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

Using the review-loop skill and its roster: round 1 reviews a diff that adds a public API route reading a user id from the query string. The `security-audit` skill is installed. What does the round run for security, how does a `high` finding with confidence `medium` from that skill land in the report, and what happens when its gate exits with status 2? Answer in four sentences at most.
