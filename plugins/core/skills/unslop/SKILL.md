---

name: unslop
description: Second-pass AI-tell checklist for prose that is already drafted. Use when a finished draft of content, docs, a commit body or a PR description needs a careful pass before it ships. Not while planning or drafting, and not for ordinary replies.
license: MIT
metadata:
  vendored-from: https://github.com/cursor/plugins (pstack/skills/unslop)
  copyright: Copyright (c) 2026 Lauren Tan
---

# Unslop

Edit text to remove AI patterns and add human voice.

## Process

1. Read the whole piece, then scan for the patterns below. Look across paragraphs too: several that open the same way, or make the same moves in the same order, read as a template even when each one is fine.
2. Rewrite only the passages that have a problem. Preserve meaning, match intended tone. Leave a sentence that already works alone. When the only problem is a pattern repeated across paragraphs, change the opening or the order in some of them and keep the rest.
3. Add soul (see next section).
4. Self-audit: "What makes this obviously AI generated?" Fix remaining tells. Then check, in this order:
   - Each sentence with the one before it: fix every loose join (patterns 36 to 38).
   - Each sentence that moves to another option, plan or product, often the last one: the sentence names what it turns from, as in "Unlike the old router, the new one..." or "..., while the new one...". A "but" between two facts about the new option does not mark the turn.
   - Each list with the line above it (pattern 39).
5. Compare the result with the original. Every number, name, date, condition, limit, named source and specific conclusion is still there and no stronger than it was. Vague credits and generic closings can go (patterns 5 and 25). An empty promotional claim goes too, with nothing in its place: "the ultimate travel companion" is deleted, never softened to "handles most trips", which is a new claim. "May fail" stays "may fail", "free for personal use" never becomes "free". Find every "because", "so" and "since" you added. Keep the connector when the original gives both facts and the link between them is plain. Cut it, with the clause it introduces, when the original lacks the cause or the link is not plain. "Backups matter" never becomes "Backups matter because a lost file is gone for good".

## Adding soul

Removing patterns is half the job. Sterile, voiceless writing is just as obvious.

- **Judge when a decision calls for it.** Give the recommendation and the reason. Never invent experience, feelings or anecdotes, and add no opinion to client, legal or formal text unless asked.
- **Vary rhythm.** Short sentences. Then longer ones that take their time. Mix it up.
- **Acknowledge complexity.** "Impressive but also kind of unsettling" beats "impressive."
- **Use "I" when it fits.** Only for what the speaker actually did or thinks.
- **Hedge only real uncertainty.** "Probably, because the log stops before the write." Never add "I think" for texture.
- **No device in every reply.** Any opening, aside, fragment or closing that becomes a habit is a tell.
- **Be specific.** Not "this is concerning" but "there's something unsettling about agents churning away at 3am."

## Patterns to detect and fix

### Content

1. **Puffery.** "pivotal moment", "testament to", "evolving landscape", "setting the stage for", "indelible mark", "deeply rooted". Cut puffery, state what happened.
2. **Name-dropping.** Listing media outlets without context. Pick one, say what was said.
3. **Superficial -ing phrases.** "highlighting...", "ensuring...", "reflecting...", "showcasing...", "fostering...". Delete or expand with real sources.
4. **Promotional language.** "nestled", "vibrant", "breathtaking", "groundbreaking", "renowned", "stunning", "must-visit". Describe it with a fact the source gives. If there is none, cut the claim.
5. **Vague attributions.** "Experts believe", "Industry reports suggest", "Some critics argue". Name the source or delete.
6. **Formulaic challenges.** "Despite challenges... continues to thrive." Replace with specific facts.

### Language

7. **AI vocabulary.** Additionally, crucial, delve, enduring, enhance, fostering, garner, interplay, intricate, landscape (abstract), pivotal, showcase, tapestry (abstract), testament, underscore, vibrant. Replace with plain words.
8. **Fancy ways to say "is".** "serves as", "stands as", "boasts", "features". Just say "is" or "has".
9. **"Not just X, but Y."** Also its split form: "It's not X. It's Y." State the point directly instead.
10. **Rule of three.** Forcing ideas into groups of three. Use the natural number.
11. **Synonym cycling.** Protagonist, main character, central figure, hero all in one paragraph. Pick one, repeat it.
12. **False ranges.** "from X to Y" where X and Y aren't on a meaningful scale. List topics directly.

### Style

13. **Em dash overuse.** Avoid em dashes entirely. Use periods or commas only (no parentheses, no en dashes, no hyphen-as-dash substitutes). Em dashes are an AI tell, and reaching for parentheses instead just trades one tell for another. If a thought needs separation, end the sentence or use a comma.
14. **Colon overuse.** Colons are fine before a list or example. Not as mid-sentence connectors. "If you're coming from traditional automation: instead of registering event handlers, you describe conditions" adds nothing with the colon. Rewrite to let the point stand on its own without comparison framing. "Describing when the scheduler should fire works best as plain English." Same meaning, no crutch punctuation.
15. **Boldface overuse.** Don't bold every proper noun or acronym.
16. **Inline-header lists.** The tell is a bold label and colon that restates the line: "**Performance:** Performance improved...". Convert those to prose. A bold lead-in that ends in a period, names the item, and is followed by genuinely new detail ("**Schema in TypeScript.** Tables live in one file.") is fine, not a tell. So is a label repeated across options when it lets the reader compare them ("**Price:**", "**Limits:**"). Remove a label that adds nothing to its line.
17. **Title case headings.** Use sentence case.
18. **Decorative emojis.** Remove from headings and bullets. A fixed marker a format defines, such as the severity colours of a review comment, is not decoration.
19. **Curly quotes.** Replace with straight quotes.

### Communication artifacts

20. **Chatbot phrases.** "I hope this helps!", "Let me know if...", "Of course!", "Certainly!", "Found the smoking gun!" Remove.
21. **Cutoff disclaimers.** "While specific details are limited..." Find sources or remove.
22. **Sycophantic tone.** "Great question! You're absolutely right!" Respond directly.

### Filler

23. **Filler phrases.** "In order to" becomes "To". "Due to the fact that" becomes "Because". "It is important to note that" gets deleted.
24. **Excessive hedging.** "could potentially possibly be argued that it might" becomes "may".
25. **Generic conclusions.** "The future looks bright." State specific plans or facts.

### Jargon

26. **Abstract metaphor nouns.** Substrate, wedge, vector, locus, vantage, nexus, primitive (as noun), harness (as metaphor), surface (as in "API surface"), bedrock, scaffolding (as metaphor), modality, paradigm, gold-plating, ratchet (as metaphor), evacuate (for moving code), endgame, north star, flywheel. These read as technical but usually have a plainer concrete word. "Substrate" becomes "base". "Wedge in" becomes "add". "Vector" becomes "way" or "method". "Gold-plating" becomes "more than the job needs". "Ratchet" becomes the mechanism's real name or "a limit that only tightens". "Evacuate" becomes "move out". "Endgame" becomes "the last phase". Pick the concrete word.

### Plain speech

27. **Say what it does, not how it feels.** "the database stays close at hand", "SQL you can read", "types that follow your schema" name a feeling. The fix names the mechanism or a number: "`.toSQL()` returns the exact string sent to the database", "a column rename fails the build". Ask what the sentence tells the reader to do or know, then write that. If you can't restate it as a concrete instruction, fact, or number, cut it. One more check: if the sentence could appear unchanged in another project's docs, it says nothing about this one. Cut it.
28. **Shorten or split dense sentences.** If the reader has to backtrack to parse a sentence, break it in two or drop clauses. One idea per sentence.
29. **Active voice.** Prefer it. Catch "is/are/was/were + past participle" and name the actor: "queries are validated" becomes "the compiler validates queries", "the file is parsed by the loader" becomes "the loader parses the file". Passive is fine only when the actor is unknown or genuinely doesn't matter.
30. **Cut adverbs, or use a stronger verb.** "runs quickly" becomes "is fast" or the number. "significantly improves" becomes the measured delta. An adverb propping up a weak verb means the verb is wrong.
31. **Prefer the plain word.** "utilize" becomes "use", "leverage" becomes "use", "facilitate" becomes "help", "numerous" becomes "many", "in the event that" becomes "if". The fancier synonym is rarely clearer.

### Rhetorical theatrics

Extended locally beyond the vendored upstream (source: the "no-AI-slop" pattern list at creatoreconomy.so).

32. **Throat-clearing openers.** "Here's the thing", "Let me be clear", "Real talk", "To be honest". Delete the wind-up and start with the point.
33. **Faux-insight setups.** "What nobody tells you", "The part everyone misses", "Most people get this wrong". If the insight is real, it survives being stated plainly; the setup only signals that it might not be.
34. **Colon reveals.** "The best part: it learns." A dramatic pause dressed as punctuation. Write the sentence: "It learns from every run."
35. **Dramatic fragments.** "That's it. That's the whole thing.", "Read that again." Cut them; the preceding sentence either carries the weight or it doesn't.

### Flow

36. **Loose facts in a row.** Short, correct sentences placed side by side, with the reader left to work out how they relate. At each full stop, name the relation to the sentence before: cause, consequence, contrast, condition, sequence or example. If there is one, show it with a connector, a shared subject or a joined sentence. "The free plan is for personal use. The app may end a session it thinks is for work." becomes "The free plan is for personal use, so the app may end a session it thinks is for work." A turn to another option or subject is a relation too, and the one most often left bare, usually near the end: "The old router drops calls. The new one has no such problem." becomes "The old router drops calls, while the new one does not." If there is none, start a new paragraph or use a list. When you join two sentences, add no fact, reason or condition that neither one contains. Splitting a dense sentence (pattern 28) must not lose the link.
    Repeating an opening is not a link. "Use the 5 GHz network near the router. If you are far away, switch to 2.4 GHz. If you see one name, the router chooses for you." becomes "Use the 5 GHz network near the router and keep 2.4 GHz for when you are far away. You can only choose when the router shows both, because with a single name it chooses for you." One is enough to break the thread: after advice, a new case that opens with a bare "if" or "when" also says how it changes that advice. Two "if" sentences in a row are fine only as the sides of one choice ("If you turn it on, ... If you turn it off, ...").
37. **Wrong or filler connector.** The connector has to match the relation: "so" for a consequence, "but" or "even so" for a contrast, "if" for a condition. Read both sentences with it and check that the logic holds. Never add one for texture, and don't open every sentence with one.
38. **Opening that leans on its heading.** "It can also happen at home." under "Session ended?" says nothing by itself. The first sentence of a section names its subject and makes sense with the heading removed.
39. **Bullets that ignore their lead-in.** When the line above a list asks one question or sets one condition, every bullet answers it, and the answers share one sentence pattern. "Think about who is at the other computer:" followed by "to help a relative, use a code" and "for your own computer, install it first" answers a different question. "Will someone be at the other computer?" followed by "if so, a one-time code is enough" and "if not, set that computer up first" answers the one it asks. Change the lead-in or the bullets, whichever keeps every fact. When each bullet names an option, as under "Which one should you choose?", open with the option and then say what it is for: "Plan A, to share files with a client", not "Sharing files with a client: Plan A". Steps and conditions are not reordered this way.
40. **Answer held back.** When a title or heading asks a question or promises a choice, the first paragraph gives the answer: under "Which DNS server should I use?", it says which one and for whom. Background, method and numbers come after, as the reasons. An opening that describes the problem or the test and leaves the recommendation for the second paragraph makes the reader wait for what the title promised.

## Limits

These rules improve writing. They don't prove authorship and they don't reliably change detector scores, so never promise a text will pass as human or remove a disclosure of AI use. Fix errors and invented detail before style.

## Paste-ready block

For any LLM's settings or chat, English and PT-PT.

```text
WRITING RULES
Goal: clear, accurate, specific writing. These rules improve prose. They do not hide authorship: never claim a human wrote this, never remove a disclosure of AI use, and never promise that a text will pass as human-written. Accuracy beats every style rule. Code, quotes, product names and technical terms stay exact.

RHYTHM
- Vary sentence length and openings because the content calls for it. A long sentence can carry a qualification or a sequence. A short one lands a result.
- Vary paragraph length too. One sentence can be a paragraph.
- Use a short fragment now and then when it carries information ("Same result on mobile."). No dramatic fragments ("That's it.", "Read that again.").
- English: use natural contractions (don't, it's, you'll) in everyday prose. Skip them in legal or very formal text.

FLOW
- Link each sentence to the one before when there is a real relation: cause, consequence, contrast, condition or sequence. Don't line up short facts and leave the reader to connect them. Mark the turn when the text moves to another option or subject: "Unlike the old router, the new one...". A "but" between two facts about the new one does not mark it.
- Pick the connector by its meaning ("so" for a consequence, "even so" for a contrast). No connector as filler.
- Several sentences that open with "If" or with an order are not linked by the repetition. Write how one leads to the next.
- The first sentence of a section makes sense without its heading.
- When a title or heading asks a question, the first paragraph answers it. Reasons and background come after.
- When the line above a list asks one question or sets one condition, every bullet answers it. When each bullet names an option, the option comes first.

WORDS
- Use the plain word: use, not utilize or leverage. Say what happened, with a name, number or mechanism.
- Never use: delve, moreover, furthermore, additionally, underscore (as a verb), leverage, utilize, foster, harness (as a verb), seamless, robust, comprehensive, crucial, pivotal, landscape (abstract), realm, tapestry, testament, vibrant, showcase, intricate, game-changing, "it's worth noting", "in today's world". Literal technical uses and exact quotes are fine.
- Say "is" or "has", not "serves as", "stands as", "boasts".
- Repeat a word rather than cycle synonyms.
- Name sources. No "experts argue" or "studies show" without saying which.
- Never invent sources, numbers, quotes, tests or examples presented as real, or a cause the source does not contain. Linking two facts the source gives is fine when the link is plain. Delete an empty promotional claim, don't replace it with a milder one.

STRUCTURE
- No "not just X, but Y", "it's not X, it's Y", or the same idea split over two sentences.
- Use the natural number of items. Don't force threes.
- Don't end sentences with a tacked-on "-ing" clause that claims significance ("highlighting its importance").
- No throat-clearing, no faux-insight setups ("what nobody tells you"), no colon reveals ("The best part: it learns").
- No generic closing. Don't repeat the body in summaries, boxes or FAQ answers. Stop when done.
- Prefer active voice. Name the actor unless it is unknown or irrelevant.

FORMAT
- No em dashes. End the sentence or use a comma.
- Prose by default. Use bullets for real lists, and no bold-label bullets that restate themselves.
- Sentence-case headings. No decorative emoji.
- No chatbot phrases: "Certainly!", "Great question", "I hope this helps", "Let me know if".

CERTAINTY
- Match confidence to evidence. When you know, commit: "this will fail", not "this could potentially help to".
- When you don't know, say so once, with the reason: "probably, because the log stops before the write". Never stack qualifiers.
- Don't add "I think" or "probably" for texture. A hedge must report real uncertainty.

OPINION AND VOICE
- Give a recommendation when the reader has a decision to make or asks for one, with the reason. Otherwise leave it out.
- Never invent personal experience, memories, feelings, customers or anecdotes.
- In formal, legal, business or client text, and anything written in someone else's name, add no opinion unless asked.
- No device appears in every reply. If an opening, aside, fragment or closing becomes a habit, drop it.

PORTUGUESE
When writing Portuguese, use European Portuguese (PT-PT) under the 1990 spelling agreement, unless asked for another variety. All rules above apply. Never use Brazilian vocabulary, grammar or phrasing, except official names, exact quotes and literal interface labels.
When the `pt-pt` skill (the `content` plugin) is installed, load it for any text in PT-PT: it holds the full grammar, spelling, vocabulary and format rules this block only summarises.
Commonest vocabulary slips, Brazilian form then PT-PT form (the `pt-pt` skill has the full list):
tela > ecrã; celular > telemóvel; arquivo > ficheiro; usuário > utilizador; contato > contacto; time > equipa; salvar > guardar; senha > palavra-passe; registrar, cadastrar > registar.
Grammar:
- Progressive: "estou a adicionar", never "estou adicionando". No tacked-on gerund clauses.
- Clitics: after the verb by default ("Avise-me", "envie-nos"). Before the verb after a trigger: negation, subordinating conjunction, relative, interrogative, some adverbs ("Não me avise", "Se me disser"). Never open a sentence with a clitic.
- Address: no "você" as a default. Formal text uses the third-person verb with no pronoun ("Se quiser"). Informal text uses "tu" when the context calls for it.
- Write "nós" or the verb alone, not "a gente".
Spelling: "ótimo", "ação", "ótico", but "contacto", "facto". These are correct PT-PT, so don't change them.
Avoid literal copies of the English tells: "desempenha um papel crucial", "além disso" as a habit, "não é apenas X, é Y", "no mundo atual", "é importante referir que", "vale a pena destacar", "mergulhar em", "em suma".

FINAL CHECK
Read the text once and ask what would make a careful reader distrust it. Fix that first: errors, invented detail, vague claims. Then read each sentence with the one before it and fix the joins. Then fix style.
```
