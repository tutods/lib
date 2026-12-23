---
type: llm
---

PASS if the button is registered in the collection config as a path string with a named export, such as `'@/collections/events/components/duplicate-button#DuplicateButton'`, and `'use client'` appears only in the file that holds the click handler.

FAIL if the component is imported into the collection config and passed as a value, if it is a default export, or if `'use client'` or `'use server'` appears in the collection, hook or access files.
