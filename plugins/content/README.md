# content

Writing rules for copy the public reads: European Portuguese, articles, short copy, short video, social campaigns and a fact check before publishing.

```bash
/plugin install content@tutods
```

## Skills

| Skill | Use it when |
| --- | --- |
| `pt-pt` | Writing, translating or reviewing Portuguese for readers in Portugal, or when the variety is not named. Default Portuguese drifts to Brazilian forms, so load it even for one sentence or a button label. Not for Brazilian Portuguese |
| `short-copy` | Drafting or fixing on-screen video text, hooks, titles, social captions, video descriptions, pinned comments and calls to action, so they sound like a person said them. Not for articles, documentation or interface labels |
| `short-video` | Planning, building or revising a short vertical video about a product, a comparison or a buying decision, from facts and approved copy to a checked render. Works with any renderer. Not for editing filmed footage |
| `social-campaign` | Taking one topic, article or video to every social channel: the list of pieces, the images still missing, file and carousel checks, publishing, story handover and archive. Not for a single caption or for building the video |
| `claims-check` | Writing, updating or reviewing copy that states prices, licence terms, limits, versions, dates, compatibility or security facts, or that describes an app's steps, labels or defaults. Checks each claim against official sources, and app behaviour in an approved isolated test when one is available. Not for grammar or style |
| `article` | Planning, writing, updating or reviewing an article, review, guide, tutorial, news post or notice: title, summary, headings, lists, links, alt text and paid link disclosure. Also decides whether to update an existing page, add a section or plan a separate guide. Not for short copy or grammar |

## How they combine

![short-video runs claims-check, then short-copy, and ends in a checked render. pt-pt applies when the text is Portuguese](../../docs/diagrams/content-flow.svg)

`short-video` runs `claims-check` and `short-copy` in order. `social-campaign` takes the files of a topic to each channel, makes the images still missing and uses the same two for the texts. `article` points to `claims-check` for its facts and to `pt-pt` for Portuguese. Each one also works alone.

## What a project still decides

The skills hold what is true for every site. A project's own guide keeps only its choices, and wins where it states one:

- the form of address: formal with no pronoun, or `tu`. `pt-pt` reads the English words from it: formal copy writes *descarregar* and *palavra-passe*, an informal `tu` brand may write *download* and *password*. The three lists are in `pt-pt/references/loanwords.md`;
- *Email* or *E-mail*;
- its own terminology table and brand voice.

## Projects that copy the skills

A project may keep its own copy of some skill files. A change to one of them is not done until the copy is updated:

1. Merge or release the change here first, since the copy has to match a published version.
2. Copy the changed files, references included, and regenerate anything the project builds from them.

## The pt-BR scanner

`pt-pt` also covers text that will be spoken: `references/spoken.md` has the voice and locale to pick, how to write numbers and symbols for a voice, how European Portuguese sounds and a check for the person who listens. `references/verbs.md` has the irregular forms for `tu` and for the polite order.

`pt-pt` ships a script that lists candidate Brazilian words and the Brazilian progressive (*estar*, *ficar*, *andar* or *continuar* plus a gerund), plus brochure and urgency phrases, guillemets, em dashes and en dashes, a repeated *se* opening or a run of sentences with no visible link, colons in the middle of a sentence and list items with the wrong ending, before the manual read:

```bash
python3 -I plugins/content/skills/pt-pt/scripts/ptbr-scan.py <files>
```

It always exits 0, so read the output. Hits are candidates only, because it also flags some valid pt-PT words and some sentences whose link is plain without a connector.

## Checking a change

```bash
claude plugin validate ./plugins/content --strict
bash scripts/test-content-hooks.sh   # self-check of the scanner; content has no hooks
claude plugin eval ./plugins/content --trust-plugin --no-publish --threshold 0.8 --model sonnet --judge-model haiku
```
