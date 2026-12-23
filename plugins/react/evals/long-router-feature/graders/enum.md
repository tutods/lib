---
type: llm
---

PASS if the invoice status is a TypeScript `enum` with string values and PascalCase members such as `InvoiceStatus.Draft = 'draft'`, and the labels are one constant typed `Record<InvoiceStatus, string>`.

FAIL if the status is only a union of string literals or an `as const` object, if the enum has numeric values, or if labels are chosen with a `switch` or a chain of ternaries.
