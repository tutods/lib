---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

Write a NestJS provider method with Prisma that marks an order as shipped. It must only succeed when the order is currently `PAID`; two requests can arrive at the same time. Reply with the code only.
