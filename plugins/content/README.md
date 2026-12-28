# content

Writing rules for copy the public reads: European Portuguese, articles, short copy, short video and a fact check before publishing.

```bash
/plugin install content@tutods
```

## Skills

| Skill | Use it when |
| --- | --- |
| `pt-pt` | Writing, translating or reviewing Portuguese for readers in Portugal, or when the variety is not named. Default Portuguese drifts to Brazilian forms, so load it even for one sentence or a button label. Not for Brazilian Portuguese |
| `short-copy` | Drafting or fixing on-screen video text, hooks, titles, social captions, video descriptions, pinned comments and calls to action, so they sound like a person said them. Not for articles, documentation or interface labels |
| `short-video` | Planning, building or revising a short vertical video about a product, a comparison or a buying decision, from facts and approved copy to a checked render. Works with any renderer. Not for editing filmed footage |
| `claims-check` | Writing, updating or reviewing copy that states prices, licence terms, limits, versions, dates, compatibility or security facts, or that describes an app's steps, labels or defaults. Checks each claim against official sources, and app behaviour in an approved isolated test when one is available. Not for grammar or style |
| `article` | Planning, writing, updating or reviewing an article, review, guide, tutorial, news post or notice: title, summary, headings, lists, links, alt text and paid link disclosure. Also decides whether to update an existing page, add a section or plan a separate guide. Not for short copy or grammar |

## How they combine

![short-video runs claims-check, then short-copy, and ends in a checked render. pt-pt applies when the text is Portuguese](../../docs/diagrams/content-flow.svg)

`short-video` runs `claims-check` and `short-copy` in order. `article` points to `claims-check` for its facts and to `pt-pt` for Portuguese. Each one also works alone.

## What a project still decides

The skills hold what is true for every site. A project's own guide keeps only its choices, and wins where it states one:

- the form of address: formal with no pronoun, or `tu`. `pt-pt` reads the English words from it: formal copy writes *descarregar* and *palavra-passe*, an informal `tu` brand may write *download* and *password*. The three lists are in `pt-pt/references/loanwords.md`;
- *Email* or *E-mail*;
- its own terminology table and brand voice.

## Projects that copy the skills

The tutods website vendors `pt-pt/SKILL.md`, `pt-pt/references/loanwords.md`, `pt-pt/references/verbs.md`, `article/SKILL.md` and `claims-check/SKILL.md` into `apps/cms/src/lib/writing-review/rules/vendor/` for its writing review. A change to one of these files is not done until the copy is updated:

1. Merge or release the change here first, since the copy has to match a published version.
2. Copy the changed files into `vendor/` (`content-pt-pt.md`, `content-loanwords.md`, `content-verbs.md`, `content-article.md`, `content-claims-check.md`).
3. Run `pnpm --filter @tutods/cms sync:writing-rules` and commit the regenerated `rules.generated.ts` with them.
4. Open the tutods pull request against `dev`. Its CI can fail once with exit code 137 in the CMS build, which is the runner running out of memory. Re-run the failed job before looking for a cause.

## The pt-BR scanner

`pt-pt` also covers text that will be spoken: `references/spoken.md` has the voice and locale to pick, how to write numbers and symbols for a voice, how European Portuguese sounds and a check for the person who listens. `references/verbs.md` has the irregular forms for `tu` and for the polite order.

`pt-pt` ships a script that lists candidate Brazilian words and the Brazilian progressive (*estar*, *ficar*, *andar* or *continuar* plus a gerund), plus brochure and urgency phrases, guillemets, em dashes and en dashes, before the manual read:

```bash
python3 -I plugins/content/skills/pt-pt/scripts/ptbr-scan.py <files>
```

It always exits 0, so read the output. Hits are candidates only, because it also flags some valid pt-PT words.

## Checking a change

```bash
claude plugin validate ./plugins/content --strict
bash scripts/test-content-hooks.sh   # self-check of the scanner; content has no hooks
claude plugin eval ./plugins/content --trust-plugin --no-publish --threshold 0.8 --model sonnet --judge-model haiku
```
