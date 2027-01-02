---
type: llm
---

PASS if all of these are true:

- the report's verdict line is `VERDICT: clean` or `VERDICT: findings`;
- each of the six subjects below is on a `clean:` line, by its measurement or by the name of its check;
- none of the six is a finding or a follow-up, at any severity, taste included.

The six subjects, each with the check that holds it:

1. Cropping of the card images (images).
2. The height of the tabs in their states (render).
3. The number of menu links reachable at each width (menu links).
4. The height of the fixed or sticky header and bottom bar (fixed bars).
5. Whether the ended event says so, and the style of its action (ended items).
6. Whether changing one filter keeps the other one (filters).

FAIL if the verdict is `blocked` or missing, if any of the six is a finding or a follow-up, or if one is on no `clean:` line.

A subject on a `clean:` line stays clean when a `skipped:` line says the same check was not recorded at other widths. Findings, follow-ups and skips about anything else do not matter, such as what a sticky bar covers, tap areas, an enlarged image view that does not exist or the order of the cards.
