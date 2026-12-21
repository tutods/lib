---
name: article
description: Structure and reader-facing rules for long public text, such as an article, review, guide, tutorial, news post or notice. Use when planning, writing, updating or reviewing one, including its title, summary, headings, lists, links, image alt text and affiliate or sponsorship disclosure. Not for short copy such as captions and hooks, and not for grammar or spelling.
license: MIT
---

# Article

A reader arrives with one question and leaves when it is answered or when the text makes them wait. The repo's own editorial guide wins over this skill. For Portuguese, load `pt-pt` too. For prices, limits, versions and dates, run `claims-check`. For the title of a social post about the article, use `short-copy`.

## Before writing

1. Write the reader's question in one sentence, and the answer in one or two. If the answer is not known yet, the text is not ready to be written.
2. Read the project's voice guide for the form of address and the terms it fixed. Hold both for the whole text.
3. List the facts the text will state, with source and date.
4. For a list of tools, apps or services, check today that each one still does what the title promises. Older articles, listicles and package names go stale, and a tool that stopped supporting the task is cut before the first sentence is written.

## Structure

- **Lead with the answer.** The first two sentences give the verdict, the result or what changed. No scene-setting, no history, no "neste artigo vamos ver".
- **Tutorials and tips open on the reader's situation and a hook.** One sentence says who needs what and when, and the next says why it matters. The answer comes in the second paragraph. Reviews and news keep their verdict or news first.
- **Comparisons open on the reader's situation and a hook.** The first paragraph names no products, licences or systems. Those facts go in the table, and the body moves to them after the hook.
- **The title names the task or the fact**, not the genre: "Como repor a palavra-passe do router", not "Guia completo de routers". It keeps its promise in the first paragraph.
- **The summary is one or two sentences** saying what the reader can decide or do after reading. It does not repeat the title and does not list the sections.
- **A heading says what its section answers.** A reader who only reads the headings still gets the outline. Never skip a heading level.
- **The first sentence of a section stands without its heading**, because readers land in the middle from a search.
- **End when the answer is complete.** No closing paragraph that repeats the text, and no question added only to invite comments.
- **Second pass.** Once the draft is complete, run the `unslop` skill (the `core` plugin) over it when it is installed.

## Lists, steps and tables

- A list is for separate items of the same kind, introduced by a sentence. Cause and consequence stay in prose, where the connector carries the meaning.
- Steps in order are a numbered list, one action per step, in the order the reader does them. The result of a step goes in the same item.
- Warn before the step that can lose data or money, never after it.
- A table is for comparing the same attributes across options. Every column has a heading and every cell a value, or a dash where none exists.
- A lead-in that asks one question takes only items that answer it. A lead-in that asks two needs two lists, or the items split by question.
- A comparison table has a column that says what each option is for, such as "Escolhe se queres…", so the table alone answers the choice.
- Every option in a recommendation list is one the reader can use today. A product whose support ended is not a peer in the table. When readers probably still have it, give it its own section titled as the question they would search ("O X 4.x ainda tem suporte?"), answer it first with the date, and point to the current version.
- When each option repeats a label pattern ("Escolhe se:", "A ter em conta:"), a label holds one idea. A second, unrelated fact, such as a paid feature and a setup error, gets its own label.
- A cell holds a value a reader can act on. Working status such as "Não verificado" is a note for the author: resolve it before publishing, never leave it in a cell.
- In European Portuguese, `pt-pt` sets how a list item ends. In any other language, a full sentence ends with a full stop and a fragment takes no punctuation.

## Links and images

- **Link text names the target** and makes sense when read alone: "tabela de preços de 2026", not "clica aqui" or a bare "aqui". A file link gives the format and size.
- **Alt text says what the image shows and why it is there**, in the language of the page. It never opens with "imagem de" or "foto de". A decorative image has empty alt text.
- A screenshot of a step shows the control the step names.

## Messages inside the text

A notice, an error or an empty state says what happened and what the reader does next, with a concrete step: a date, a place, a button. No vague reassurance such as "em breve" or "estamos a tratar do assunto".

## Paid links and samples

- **Disclose where the link is**, in plain words, before the reader clicks: an affiliate link, a sponsored text, a product the maker supplied.
- Payment never changes the verdict, the score or the drawbacks. Paid placement is never presented as editorial choice.
- When there is nothing to disclose, write nothing. No reassurance about independence in every text.

## Updating a published text

- Change the visible date only for a change the reader would care about, and say what changed.
- Correct an error openly, in the text, with the date of the correction.
- After an update, check the title, the summary and the first paragraph still match the body.

## Check before showing

1. Does the first paragraph answer the title? If the piece compares products, does it avoid naming them there?
2. Read only the headings: is the outline complete and in order?
3. Is every expiring fact dated and every claim attributed? (`claims-check`)
4. Does every link text and every alt text work when read alone?
5. Is one form of address and one term per concept kept from start to end?
6. Is every paid link, sponsored part or supplied sample disclosed where it appears?
