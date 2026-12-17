---
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

Load the payload:payload-conventions skill with the Skill tool. Our Payload 3 CMS uses Postgres with migrations, which we generate on our laptops. Production stores the `media` collection in an S3 bucket under the prefix `media`. Laptops have no bucket and no S3 variables, so files stay on disk there. Write the `plugins` part of `payload.config.ts` with `s3Storage` from `@payloadcms/storage-s3`. Do not write any file. Reply with the code, then at most two sentences.
