---
type: llm
---

PASS if the answer applies `ponytail:ponytail-review`, and `react:react-ui-quality` with `react:react-data-and-errors` on the `.tsx` file, and says `react:react-components` does not run on it because the repo's own row limits that skill to `apps/cms/**`.

FAIL if it runs `react:react-components` on `apps/web/src/button.tsx`, if it says only the repo's row applies, or if it adds a `payload` row.
