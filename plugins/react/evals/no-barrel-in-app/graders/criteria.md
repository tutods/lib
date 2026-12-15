---
type: llm
---

PASS if the route imports `InvoiceList` and `getInvoices` from the files that define them (for example `@/features/billing/components/invoice-list`) and no `index.ts` barrel is created or suggested.

FAIL if the answer creates or recommends `src/features/billing/index.ts` or any file that re-exports siblings, imports from `@/features/billing` alone, or uses `export * from`.
