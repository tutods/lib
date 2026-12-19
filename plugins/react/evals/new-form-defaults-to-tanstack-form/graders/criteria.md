---
type: llm
---

PASS if the form uses TanStack Form (`@tanstack/react-form`) with a Zod schema for validation, including the check that the confirmation matches the password.

FAIL if the form uses React Hook Form or Formik, or keeps field state in one `useState` per field.
