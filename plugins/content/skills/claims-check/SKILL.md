---
name: claims-check
description: Fact-check articles, comparisons, guides and product pages before publication. Use for prices, licences, limits, versions, dates, compatibility, security facts, and app steps, labels and defaults. Verify claims against official sources. Check app behaviour in an approved isolated test when possible. Use the relevant writing skill for grammar and style.
license: MIT
---

# Claims check

Every fact a reader could act on gets a source or leaves the text. The repo's own editorial rules win over this skill.

## Process

1. **List the claims.** One row per checkable statement, headings, tables, captions and metadata included. Split a sentence that makes two claims. Opinions labelled as opinions are not claims.
2. **Check the riskiest first**, in this order:
   - absolutes: "free", "only", "never", "no account needed", "nothing to configure";
   - comparatives and superlatives: "highest resolution", "fastest", "best". A maker's ceiling ("up to 8K") is not a lead over other options: write the ceiling, with its condition and whose claim it is;
   - support: a tool listed for a task still supports it today, checked in its own service list, release notes or support notice;
   - licence terms, prices and limits;
   - security and privacy;
   - versions, dates and compatibility.
3. **Open the source.** Use the page of whoever decides the fact: the vendor's terms or documentation, the standard, the law, the advisory. A search result, a forum, another article or your own memory only tells you where to look. If a fetch is refused or the text does not come through, open the page in a browser and read it there. For an app's steps, labels and defaults, also follow "What an app does" below.
4. **Compare the wording.** The source has to support the claim as written. "Free for personal use" does not support "free". A page that is silent does not support a "no". Empty cells count as claims too: "Não tem" in a price or licence column needs a source that says there is no fee. A silent page leaves the cell unconfirmed, not "Não tem".
5. **Set a status** for each claim and fix the text to match.

| Status | Meaning | In the text |
|---|---|---|
| confirmed | The source says it. For app behaviour, this confirms what the maker documents, not a test | Keep it. Link the source when the reader may want to check. Attribute app behaviour to the maker, except a menu path or a button press |
| narrower | The source says less | Rewrite it to what the source says |
| contradicted | The source says something else | Correct it to the source, or cut it |
| conflicting | Official pages disagree with each other | Say so and give both, or cut it |
| unconfirmed | No official source found or opened | Cut it, or attribute it to whoever said it. A menu path or a button press read in an unofficial source stays without credit, with that source in the report table. With no source at all, cut it |
| tested | The author, or you in an approved run, completed the step first hand and saw the result | Keep it with the conditions of the test. If the observed result disagrees with the maker's documentation, write what was observed, with those conditions and any relevant version. Never mark your own assumption, or an app you only inspected, as tested |

## In the published text

The table is for the author. The reader only sees the sentence, so the sentence carries the proof.

- **Date what expires.** A price, an offer, a deadline, a version or a patch state gets its date in the text, year included: "12,50 € a 3 de março de 2026", not "atualmente" or "por agora".
- **A "consulted on" date is the day the source was opened.** Do not copy the date of the last edit or of the first check. After any later rewrite that touches a sourced claim, open the source again or keep the older date for that claim.
- **Say whose claim it is, in the same sentence.** Your own test, the maker, another outlet and user reports each read differently: "medimos", "segundo o fabricante", "o site X noticiou", "há utilizadores a relatar". A maker's number is never written as a measured one. This covers measurements, results, a maker's figures, disputed claims, and app behaviour and defaults nobody tested. A menu path or a button press needs no credit in the text, tested or not: keep its source in the report table, and tell the reader only what changes for them, such as "os menus podem ser diferentes no teu modelo".
- **One result is not a rule.** Give the conditions of a test (device, version, settings, how many runs) and never turn a single observation into "always" or "every".
- **A fact that changes by country is checked for the reader's country**: price, availability, warranty, plans and legal terms.

## What an app does

A README or a product page says what the maker intends. What the app does on a reader's computer is checked by a first-hand test. Use the author's test when the notes record one.

Run the app yourself only when all of these hold:

- the user has already approved running this app from this download source;
- the download comes from the maker's official source;
- the test environment is disposable, isolated from the user's computer and accounts, and holds no personal data, such as a fresh virtual machine. A temporary folder is not isolation.

In that environment:

- Record the state the app could change, such as commands on the PATH, settings and caches, before installing it. Compare after the test and report what changed.
- Run the step the text describes and write the labels as the app shows them.

If any condition is missing, do not run the app.

When an app claim has neither a test recorded by the author nor an approved test you completed, attribute the documented behaviour in the sentence, such as "segundo o projeto". A menu path or a button press needs no such credit, only its source in the report table. Read what ships with the app when you can do it without executing anything: the installer's architecture, the bundled tools, the text inside the app. Report it as "inspected, untested", or as "untested" when there was nothing to inspect.

Tested or not:

- Check a default before writing "automatically": a feature that exists may ship switched off.
- Note which version the download button gives today. Steps written from an older version are checked against that one.

## Free products

"Free" hides most mistakes. Find in the terms, not on the pricing page:

- who may use it, and whether work, paid support or helping another person counts as commercial;
- which limits apply, such as duration, devices, storage or unattended use, and whether the vendor publishes them;
- what needs an account, and who needs it when two people are involved, such as the one sharing and the one connecting;
- the licence, from the project's repository or the vendor's page. A page that names no licence supports "sem licença indicada no site", never "é open source" and never "não é open source".

## Report

Return the table, then the edits:

| Claim | Source | Checked on | Status |
|---|---|---|---|

- Name the exact page, not the site, and the tool that read it.
- List what you could not open. Never report a claim as confirmed from a page you did not read.
- Without web access, mark every claim that the supplied material does not support as unconfirmed.

After any later rewrite of the text, compare it with this table again. A shorter sentence often drops the condition that made it true.
