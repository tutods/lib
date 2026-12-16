---
name: claims-check
description: Checks the factual claims in an article, comparison, guide or product page against official sources before it is published. Use when writing, updating or reviewing copy that states prices, licence terms, limits, versions, dates, compatibility or security facts, or when asked to fact-check a text. Not for grammar or style.
license: MIT
---

# Claims check

Every fact a reader could act on gets a source or leaves the text. The repo's own editorial rules win over this skill.

## Process

1. **List the claims.** One row per checkable statement, headings, tables, captions and metadata included. Split a sentence that makes two claims. Opinions labelled as opinions are not claims.
2. **Check the riskiest first**, in this order:
   - absolutes: "free", "only", "never", "no account needed", "nothing to configure";
   - licence terms, prices and limits;
   - security and privacy;
   - versions, dates and compatibility.
3. **Open the source.** Use the page of whoever decides the fact: the vendor's terms or documentation, the standard, the law, the advisory. A search result, a forum, another article or your own memory only tells you where to look.
4. **Compare the wording.** The source has to support the claim as written. "Free for personal use" does not support "free". A page that is silent does not support a "no".
5. **Set a status** for each claim and fix the text to match.

| Status | Meaning | In the text |
|---|---|---|
| confirmed | The source says it | Keep it. Link the source when the reader may want to check |
| narrower | The source says less | Rewrite it to what the source says |
| contradicted | The source says something else | Correct it to the source, or cut it |
| conflicting | Official pages disagree with each other | Say so and give both, or cut it |
| unconfirmed | No official source found or opened | Cut it, or attribute it to whoever said it |
| tested | The author checked it first hand | Keep it with the conditions of the test. Never mark your own assumption as tested |

## Free products

"Free" hides most mistakes. Find in the terms, not on the pricing page:

- who may use it, and whether work, paid support or helping another person counts as commercial;
- which limits apply, such as duration, devices, storage or unattended use, and whether the vendor publishes them;
- what needs an account, and who needs it when two people are involved, such as the one sharing and the one connecting.

## Report

Return the table, then the edits:

| Claim | Source | Checked on | Status |
|---|---|---|---|

- Name the exact page, not the site.
- List what you could not open. Never report a claim as confirmed from a page you did not read.
- Without web access, mark every claim that the supplied material does not support as unconfirmed.

After any later rewrite of the text, compare it with this table again. A shorter sentence often drops the condition that made it true.
