---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

In a React 19 app with no form library, write a `NewsletterForm` component in TypeScript with an email field that calls an existing async function `subscribe(previous: State, formData: FormData): Promise<State>`, where `State` is `{ message: string }`. Show the pending state and the returned message. Reply with the code only.
