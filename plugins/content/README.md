# content

Writing rules for copy the public reads: European Portuguese, short copy, short video and a fact check before publishing.

```bash
/plugin install content@tutods
```

## Skills

| Skill | Use it when |
| --- | --- |
| `pt-pt` | Writing, translating or reviewing Portuguese for readers in Portugal, or when the variety is not named. Default Portuguese drifts to Brazilian forms, so load it even for one sentence or a button label. Not for Brazilian Portuguese |
| `short-copy` | Drafting or fixing on-screen video text, hooks, titles, social captions, video descriptions, pinned comments and calls to action, so they sound like a person said them. Not for articles, documentation or interface labels |
| `short-video` | Planning, building or revising a short vertical video about a product, a comparison or a buying decision, from facts and approved copy to a checked render. Works with any renderer. Not for editing filmed footage |
| `claims-check` | Writing, updating or reviewing copy that states prices, licence terms, limits, versions, dates, compatibility or security facts. Checks each claim against official sources. Not for grammar or style |

## How they combine

```mermaid
flowchart LR
    V(["short-video"]) --> C["claims-check<br/>prices and specifications"]
    C --> W["short-copy<br/>the approved lines"]
    W --> R["Checked render"]
    P["pt-pt"] -. "when the text is Portuguese" .-> W
```

`short-video` is the only skill that calls the others. Each one also works alone.

## The pt-BR scanner

`pt-pt` ships a script that lists candidate Brazilian words and the Brazilian progressive (*estar*, *ficar*, *andar* or *continuar* plus a gerund) before the manual read:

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
