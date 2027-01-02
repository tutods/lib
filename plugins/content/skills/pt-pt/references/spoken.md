# Spoken pt-PT

Read this before writing a script that a person or a synthetic voice will say: narration, voiceover, podcast, video. The written rules of the skill still apply. This file adds what only the ear catches.

## Before generating audio

- Pick a voice labelled Portuguese (Portugal) and send the locale `pt-PT` on every request. A voice labelled only "Portuguese", or a multilingual voice with no locale, usually speaks Brazilian.
- When a model drafts the script, name the variety in that prompt too: Portugal, the form of address, *estar a* + infinitive. Repeat it on every request, since a later one drifts back.
- Generate one sentence first and have a person listen before generating the rest.
- Transcribing the audio back to text catches a misread number, a skipped word or a Brazilian form such as *dezesseis*. It does not judge the accent, and a tool that returns only a transcript has not heard the audio.
- A model that takes audio as input can help, with two conditions. Send the clip together with a reference clip of each variety and ask which one it matches, and never tell it which variety to expect. Asked about one clip alone, or told "this should be European Portuguese", such a model has agreed and described sounds that were not there. Its answer is a filter before the person listens, not a replacement.
- A synthetic voice often reads a question or an exclamation as a flat statement. Generate that line on its own and have a person listen to the melody: a yes or no question rises at the end, and a short exclamation such as "Já não!" starts high and falls. When punctuation does not change it, reword the line or adjust its pitch before building the video on it.
- When one word sounds wrong, print the phonemes the engine uses for it if the engine can, correct that word and generate the whole line again. A word pasted in from another take has a different pace.
- State when the audio is unverified. Ask the producer to listen before publication using “Listening check” below, and name the detail that needs checking.

## Write for the ear

- One idea per sentence, and the subject near its verb. A listener cannot go back.
- No brackets, footnotes, slashes or tables. A list becomes sentences: "Há três opções. A primeira…".
- Write out what the voice would have to guess:

| On the page | In the script |
|---|---|
| 1 499,90 € | mil quatrocentos e noventa e nove euros e noventa |
| 21:30, 21h30 | nove e meia da noite, or vinte e uma e trinta |
| 16 GB, 5 kg | dezasseis gigas, cinco quilos |
| 3.º, 2.ª | terceiro, segunda |
| 12/03 | doze de março |
| 50 % | cinquenta por cento |
| n.º, p. ex., etc. | número, por exemplo, e assim por diante |
| exemplo.pt/guia | exemplo ponto pê tê, barra guia |

- Numbers are *dezasseis, dezassete, dezanove*, never *dezesseis, dezessete, dezenove*. *Um* and *dois* agree with the noun: "duas horas", "vinte e uma pessoas".
- Brand names, acronyms and English words: decide how each is said and write it that way once in a note for the voice, or in the engine's pronunciation dictionary if it has one. Spell an acronym with spaces when it is said letter by letter.
- Keep the same form of address as the written text. A voice that says *tu* uses the full second person: [verbs.md](verbs.md).
- Read the script aloud at speaking pace before sending it. A sentence you run out of breath on is too long.

## How pt-PT sounds

These are the features a listener uses to tell Portugal from Brazil.

- **Unstressed vowels shrink.** Final *-e* is almost silent and final *-o* sounds like *u*: *disse, tipo, leite*. Unstressed *a* is closed, as in the last vowel of *casa*. The rhythm falls on the stressed syllables and squeezes the rest.
- **s and z at the end of a syllable sound like "sh"**: *inglês, isto, dez, três*. Before a voiced consonant they sound like the *s* in "measure": *desligar, mesmo*. Before a vowel in the next word they sound like *z*: *os amigos, dez euros*.
- **t and d stay plain** before *e* and *i*: *noite, dia, de, tarde*. A "tchi" or "dji" sound is Brazilian.
- **l at the end of a syllable stays an l**: *Portugal, sol, alto*. A *u* sound there is Brazilian.
- **r** at the start of a word and *rr* are guttural: *rua, carro*. A single *r* inside or at the end of a word is a quick tap: *caro, falar*. A final *r* is pronounced, never dropped.
- **Nasal endings**: final *m* or *n* nasalises the vowel and is not pronounced as a consonant: *bom, sim, bem*. *-ão, -ãe, -õe* are nasal diphthongs: *não, mãe, põe*. Final *-am* and *-em* are also diphthongs: *falam, homem*.
- *lh* as in *filho*, *nh* as in *vinho*, *ch* as "sh": *chuva*. *h* is silent.
- *ou* is one closed sound: *sou, vou*. *ei* tends to *ai* with a closed *a*: *leite, sei*.

## Words the voice can get wrong

The spelling does not always say which sound is meant. Check these by ear in every script.

- **Accent changes the vowel and the meaning**: *avó* (grandmother, open) and *avô* (grandfather, closed); *pode* (can) and *pôde* (could); *falamos* (we speak) and *falámos* (we spoke); *esta* (this) and *está* (is); *país* and *pais*.
- **Same spelling, two sounds**: *sede* (thirst, closed) and *sede* (headquarters, open); *gosto* (taste, closed) and *gosto* (I like, open); *forma* (shape, open) and *forma* (mould, closed); *olho* (closed) and *olhos* (open); *ovo* and *ovos*; *famoso* (closed) and *famosa, famosos* (open). When the sentence does not make the reading obvious, reword it.
- **x has five sounds**: "sh" in *caixa, xarope, enxame*; *z* in *exame, existe*; *s* in *máximo, próximo*; *ks* in *táxi, fixo*; "sh" at the end of a syllable in *texto, excelente*.
- **qu and gu**: silent *u* in *queijo, guerra*; pronounced *u* in *quando, frequente, cinquenta, linguiça, aguentar*.
- **Stress**: words ending in *a, e, o* stress the second-to-last syllable; words ending in a consonant, *i* or *u* stress the last; an accent mark overrides both. A wrong stress is the most common fault of a non-native voice on names and loanwords.

## Listening check

Give this list to the person who listens. One "yes" means the audio goes back.

1. Does any *te, ti, de, di* sound like "tchi" or "dji"?
2. Are final vowels held long and open, so every syllable has the same weight?
3. Does a final *s* sound like *s* and not "sh"?
4. Does a final *l* sound like *u*?
5. Is a final *r* dropped or breathed?
6. Did the voice say *você*, a gerund progressive or a Brazilian word?
7. Was a number, price, unit, date or web address read wrongly?
8. Was a brand name or an English word said in a way nobody in Portugal says it?
9. Did a word from "Words the voice can get wrong" come out with the other vowel?
10. Does a question sound like a statement, or an exclamation sound flat?

## Sources

Pronunciation rules were checked against european-portuguese.info (consonants, vowels, minimal pairs), the Practice Portuguese guides to European Portuguese consonants and vowels, and Portuguese Lab's European Portuguese pronunciation page. They are learner references, not a phonetics authority, and accents vary inside Portugal. The notes on the melody of questions and exclamations come from listening to synthetic voices, not from those references. A native listener decides.
