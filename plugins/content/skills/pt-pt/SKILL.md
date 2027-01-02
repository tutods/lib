---
name: pt-pt
description: European Portuguese (pt-PT) rules for any text read in Portugal. Load it before writing, translating or reviewing Portuguese for readers in Portugal, or when the variety is not named, even one sentence or a button label, because default Portuguese drifts to Brazilian forms. Covers site pages, articles, SEO titles and descriptions, UI labels, form, confirmation and error messages, emails and social posts, scripts for narration or a synthetic voice, and fixing Brazilian forms in existing text. Not for Brazilian Portuguese (pt-BR).
license: MIT
---

# pt-PT

A project style guide or terminology table wins over these rules. For an article or a signed product review (*análise*), use the `article` skill for the opening and structure.

Most Portuguese in model training data is Brazilian, so default instincts drift to pt-BR. Think in pt-PT from the first word; never draft in pt-BR or English and convert. One variety, one spelling norm and one form of address per text.

## Register

Decide before writing, then hold it for the whole site or brand.

- **Polite, no pronoun (default)**: third-person verb, no subject. "Pode consultar os horários." "Receberá um email de confirmação." Possessive *seu/sua*, object *o/a/lhe*, stressed *si/consigo*: "Isto é para si", "Falamos consigo". Use for businesses, public bodies, services, anything unsure.
- **o senhor / a senhora**: direct formal letters or replies to a named person.
- **tu**: only when the brand chooses it (youth, lifestyle, some social accounts): "Descobre", "Junta-te a nós". Full second-person forms: *tu estás, tu foste*, never *tu foi*. A negative order takes the subjunctive: "Não faças", never "Não faz". Irregular forms for *tu* and for the polite order are in [references/verbs.md](references/verbs.md).
- **Never *você*** to address the reader: in Portugal it reads distant or rude. Never *a gente* for *nós*.
- Plural *vocês* takes a third-person plural verb, with object *vos* and possessive *vosso*: "Enviamos-vos o programa."
- The reader keeps one form for every action they take. Don't switch to *quem* for the same person: "Também tem de iniciar sessão" or "Também tens de iniciar sessão", not "Quem controla também tem de iniciar sessão". *Quem* is for someone else, for comparing two roles, or for naming an audience: "para quem trabalha em casa".
- Buttons and labels use the infinitive, which avoids the choice: "Guardar", "Enviar pedido", "Ver mais".
- **The register also decides the English words.** Formal copy (public bodies, services, legal text) uses *aplicação, descarregar, palavra-passe, iniciar sessão, cópia de segurança*. For informal copy, use the defaults and contextual alternatives in [references/loanwords.md](references/loanwords.md). Read that reference before writing about technology. Some words stay English in both (*software, online, site, streaming*) and some are replaced in both (*display, laptop, reboot, free*). For licensing, use *é open source* and *não é open source* in both registers. Avoid the literal translations *código aberto*, *código fechado* and *código-fonte fechado*.
- Avoid gendered greetings when the reader is unknown: "Boas-vindas" or "Damos-lhe as boas-vindas" rather than "Bem-vindo/a". No *todes*, *x* or *@* endings.

## Grammar

- **Progressive is *estar a* + infinitive**: "está a ser analisado", "estamos a preparar", "A enviar…". Never *estou fazendo*. Same for *andar a, continuar a, ficar a*.
- **Ênclise is the default**: the pronoun follows the verb with a hyphen. "Inscreva-se", "Contacte-nos", "Verifica-se que". Never open a sentence with an unstressed pronoun (*Me disseram*).
- **Próclise when a trigger precedes the verb**: negation (*não, nunca, ninguém, nada*), adverbs such as *já, ainda, também, só, sempre, talvez, bem*, subordinators and relatives (*que, se, quando, porque, como, embora, onde*), question words, and quantifier subjects (*todos, alguém, tudo*). "Não se aplica", "Já lhe enviámos", "o documento que nos pediu". A noun or *eu* as subject is not a trigger: "A equipa contactou-o."
- **Mesóclise** with the synthetic future and conditional: "enviar-lhe-emos", "far-se-á". It is correct but stiff; in copy prefer "vamos enviar-lhe" or the present. Never *enviaremos-lhe* or *Lhe enviaremos*.
- Pronoun shapes: *-lo/-la* after -r, -s, -z ("pode fazê-lo", "vamos enviá-la"), *-no/-na* after nasal endings ("dão-no"); *-mos* before *nos* loses the s ("sentamo-nos"). Objects are never *ele/ela*: "vi-o", not *vi ele*.
- *Haver* for existence, always singular: "Há três vagas", "Houve alterações". Not *tem*, not *haviam*. When fixing a text, "Tem três lojas na rua" becomes "Há três lojas na rua", never "Tens": nobody owns the shops. "Isso aqui é" becomes "Isto é".
- *Ter de* + infinitive; *precisar de* keeps the *de*. *Ir a/para*, *chegar a*, *assistir a*: "Vá ao balcão", "chegar a casa".
- Article before possessives: "o seu pedido", "a nossa equipa".
- 1st person plural past of -ar verbs takes an accent: "enviámos" (past) vs "enviamos" (present).
- *Porque* asks and answers ("Porque é que…?"), *porquê* at the end or as a noun. Not *por que* for "why".
- Personal infinitive is idiomatic: "Obrigado por terem participado", "antes de sair**mos**".
- A gerund in an adverbial clause is correct pt-PT and is never a finding: "Mantendo o botão premido, o telemóvel reinicia."
- Place an adjective by its meaning: "um único servidor" (only one) is not "um servidor único" (exclusive). When in doubt, after the noun.
- Use the first person singular for one author's work (*testei*) and the first person plural for joint work (*testámos*).

## Spelling (AO1990 as applied in Portugal)

- Silent consonants drop: *ação, ótimo, direção, projeto, atual, receção, aspeto, exceção, detetar*. Pronounced ones stay: *facto, contacto, secção, pacto*. *fato* means a suit.
- Acute, not the Brazilian circumflex: *económico, género, prémio, anónimo, António, eletrónico, ténis, bebé*.
- pt-PT forms: *registo, húmido, dezasseis, dezassete, dezanove, connosco, equipa, câmara, controlo, desporto*.
- No accent on *para, pelo, polo, veem, leem, deem, voo*. *hei de, há de* without hyphen; *fim de semana, dia a dia* without hyphens.
- Lowercase months, weekdays and seasons: "segunda-feira, 3 de março".
- Where two spellings are valid (*setor/sector, caraterística/característica*), pick one per project.
- Pre-1990 spelling (*acção, óptimo*) only when the client's own material uses it consistently. Never mix norms.

## Vocabulary

High-frequency pairs; the full list with English false friends is in [references/vocabulary.md](references/vocabulary.md). The right column is Brazilian and is out in every register. English words are a separate question, answered by the register and [references/loanwords.md](references/loanwords.md).

| pt-PT | not pt-BR |
|---|---|
| ecrã | tela |
| telemóvel | celular |
| ficheiro | arquivo |
| utilizador | usuário |
| equipa | equipe, time |
| registo, registar | cadastro, cadastrar, registro |
| palavra-passe | senha (fine for a PIN or code) |
| iniciar sessão | fazer login, logar |
| descarregar, transferir | baixar |
| guardar | salvar |
| apagar, eliminar | deletar, excluir |
| partilhar | compartilhar |
| aplicação | aplicativo |
| aceder | acessar |
| gerir, gestão | gerenciar, gerenciamento |
| contacto, contactar | contato, contatar |
| definições | configurações (in UI) |
| autocarro, comboio | ônibus, trem |
| casa de banho | banheiro |
| pequeno-almoço | café da manhã |
| desporto | esporte |
| fixe, ótimo | legal, bacana |
| Olá | Oi |

Label an email address **Email**, and write *email* in sentences. *Correio eletrónico* is correct but nobody says it, and *Correio* alone means the post: change both, even when a design mock has them. *E-mail* with a hyphen is the other valid spelling: a project that chose it keeps it everywhere, and a project that chose nothing gets *Email*. Never both in one site.

## Numbers, dates, money

- Decimal comma, thousands with a space or dot: *3,5*, *1 250* or *1.250*.
- Euro after the amount: **12,50 €**, "a partir de 9,99 €", "IVA incluído".
- 10⁹ is *mil milhões*; *bilião* is 10¹². "$3 billion" is "3 mil milhões de dólares".
- Dates 15/10/2026 or "15 de outubro de 2026"; never month first.
- 24-hour time: *14h30* or *14:30*; ranges written out: "das 9h às 18h".
- Ordinals with a dot: *1.º, 2.ª, n.º*. Phones *+351 912 345 678*, postcodes *1100-148 Lisboa*.
- Percent: *15 %* or *15%*, one style per site.
- A space between a number and its unit symbol: *10 MB, 200 ms, 45 W, 20 °C*. Angles are joined (*45°*). A symbol takes no plural (*5 kg*).
- When a number with a unit stands for a limit, a price or a rule, name that noun and make the verb agree with it: "o limite de 100 Wh da IATA, que é a regra mais recente", not "os 100 Wh da IATA, que são a regra mais recente".
- A range in prose is written out: "de 10 a 20 segundos", not "10-20 segundos". Tables, benchmark output and code literals stay as they are.

## Punctuation and headings

- Use bold for interface labels in formatted prose, as in “Escolhe **Ajustar**”. In plain text, keep the label unadorned. Use double quotation marks for quotations, and single quotation marks for a quote inside a quote. Avoid guillemets.
- No em dash or en dash in running text: use a comma, a full stop or a connector. A colon only introduces a list, a table, an example or a quotation, never a cause or a contrast: "A diferença está na frequência, porque…", not "está na frequência: …". Hyphens stay where the language needs them (*verifica-se*, *pequeno-almoço*).
- No comma before *e* in a list; no space before ? ! : ;
- In body copy, every bullet and numbered step ends with *;* and the last with a full stop, even when the items are full sentences. The second to last item ends with *;* alone, with no *e* or *ou* after it. Keep each item to one sentence, and move a second sentence to its own item or to the text after the list. A list where every item is one to three words with no verb takes no punctuation at all: one longer item puts the whole list back on *;* and a full stop. An item that ends in a command or an address takes no punctuation, so nobody copies it by mistake. Menus, buttons and table cells take none.
- Sentence case for headings, buttons, menus and SEO titles: "Serviços ao munícipe", not "Serviços Ao Munícipe".

## Copy that reads as written in Portugal

- Restrained tone: few exclamation marks, no superlatives, no brochure voice.
- Cut filler: *excelência, tecnologia de ponta, soluções personalizadas, experiência única, ao seu serviço, compromisso com, desempenha um papel crucial, no mundo atual, é importante referir que, vale a pena destacar, mergulhar em, em suma*. *Além disso* is fine once, not as a habit.
- Replace a promise with a fact: a day, an hour, a place, a price, a number of working days.
- Say that something is enough with *é suficiente (para)*, not the casual *chega*, *basta* or *serve*. *Serve para* stays for what a thing is used for. "O modelo base é suficiente para aulas" instead of "O modelo base chega para aulas".
- Use the full verb, not a support verb plus a noun: "valida os dados", not "realiza a validação dos dados"; "pagar", not "efetuar o pagamento". A fixed term or expression stays (*validação em dois passos, dar as boas-vindas, pedir desculpa*), and so does *fazer download* in an informal brand.
- When *conta com, apresenta, atua como* or *dispõe de* only stands in for *é* or *tem*, write *é*, *tem* or the action itself: "a app bloqueia anúncios", not "a app conta com bloqueio de anúncios".
- For "not all", write "Nem todos os sites abrem", and for "none", "Nenhum site abre". "Todos os sites não abrem" can read as either.
- Avoid *o mesmo* in place of a noun already named: "Descarregue o ficheiro e abra-o", not "abra o mesmo". "O mesmo erro" and "faça o mesmo" are fine.
- In running text, replace *e/ou* with *ou* or "A, B ou ambos", and *sendo que* with a full stop or the connector for the real relation. *Uma vez que* gives a cause, never a time: "Depois de clicar em OK", not "Uma vez que clique em OK".
- Do not split the verb from its object with a whole clause: "Depois de apagar os endereços antigos, escreva os novos", not "Escreva, depois de apagar os endereços antigos, os novos".
- Three abstract nouns in a row (*rigor, proximidade e dedicação*) is padding.
- Link sentences by their real relation, and pick the connector by its meaning: *por isso* or *assim* for a consequence, *já* or *quanto a* to turn to another subject, *enquanto* to set two things side by side, *mesmo assim* or *ainda assim* for a contrast, *se* to mark a condition the sentences already state. "A versão gratuita é só para uso pessoal. A app pode terminar uma ligação que considere profissional." becomes "A versão gratuita é só para uso pessoal, por isso a app pode terminar uma ligação que considere profissional." The second sentence follows from the first, so the connector is *por isso*, not *ainda assim*. The link adds no fact, reason or condition that neither sentence contains. No connector as filler.
- Repeating an opening does not link sentences. Orders or conditions with *se* in a row still need the relation written. "Ao pé do router, usa a rede de 5 GHz. Se estiveres longe, muda para a de 2,4 GHz. Se só vires um nome, é o router que escolhe por ti." becomes "Ao pé do router, usa a rede de 5 GHz e deixa a de 2,4 GHz para quando estiveres longe. Para poderes escolher, o router tem de mostrar as duas redes, porque, quando só aparece um nome, é ele que decide por ti." One sentence is enough to break the thread: after advice, a new case that opens with a bare *se* or *quando* ("Se só vires um nome, …") also needs to say how it changes that advice, as *para poderes escolher* does here. Two *se* sentences in a row are fine only when they are the sides of one choice: "Se a ligares, … Se a desligares, …".
- Translating from English: adjective after the noun, unpack noun stacks with prepositions, convert Title Case, drop calques (*eventualmente, realizar* for "realise", *suportar* for "support", *aplicar para*, *endereçar* a problem, *mandatório, providenciar, baseado em*).
- One term per concept. If the project has a style guide or terminology table, it wins; otherwise pick one word and reuse it everywhere.
- Leave quotations, legal citations and official names verbatim. Keep literal labels verbatim when describing an existing interface.

## Review checklist

Run it on your own draft before showing it, not only when asked to review. Item 7 is the one drafts most often fail.

1. Register chosen and consistent; no *você*, no *a gente*, no stray *tu* in polite copy, no *quem* standing in for the reader.
2. No gerund progressive; clitics placed by the rules above; no sentence-initial pronoun.
3. No pt-BR vocabulary or spelling; one spelling norm; English words match the register and the three lists.
4. Numbers, dates, money and ordinals in pt-PT format.
5. Bold interface labels in formatted prose, double quotation marks for quotations and no guillemets. No em or en dashes in prose; colons only before a list, a table, an example or a quotation; bullets and numbered steps end with *;* and the last with a full stop, with no *e* or *ou* before the last, unless every item is one to three words with no verb, or the item ends in a command or an address; sentence case headings.
6. No filler, no calques, concrete facts; project terms used exactly.
7. Each sentence read with the one before it: the link is clear and the connector means what it should. Stop at every sentence that opens with *se* or *quando* after another sentence. Rewrite it when the *se* or *quando* is bare and does not say how it changes what came before, unless it is the other side of the same choice. Run the scanner below and re-read every `JOIN`, `COLON` and `LIST` hit. No hit does not prove the links are right, so still read the rest.
8. Read aloud: would someone at a Portuguese front desk say this?

## Text that will be spoken

For a script a person or a synthetic voice will say (narration, voiceover, podcast, video), read [references/spoken.md](references/spoken.md) first. It covers the voice and locale to pick, writing numbers and symbols as words, how pt-PT sounds, the words a voice gets wrong and the check to hand to the listener. You cannot hear audio: never report it as correct.

## Scanner

Run it on any text, spoken or not, before the manual read: `python3 -I scripts/ptbr-scan.py <files>` from this skill's folder (stdin works too). It always exits 0, so read the output. Hits are candidates only: it also flags valid pt-PT words such as *ótimo*, *aliás*, *detalhe* and *colocar*. A `GERUND` hit is *estar, ficar, andar* or *continuar* followed by a gerund, which is the Brazilian progressive; other gerunds are not flagged. A `FILLER` hit is a brochure or urgency phrase to replace with a fact. A `PUNCT` hit is a guillemet or an em or en dash. A `JOIN` hit is a sentence that opens with *se* like the one before it, or the third or later in a row with no visible link: write the relation, or keep it when the link is already plain. A visible link is a common connector in the first six words (*e*, *até* and *segundo* only as the first), or one of the first three words starting with the same five letters as a word of the sentence before. An opening *se* or *quando*, alone or with *só*, is not a link, and a repeated word does not make it one. `JOIN` skips list items. A `COLON` hit is a colon before a space and a lowercase word, except after *exemplo* or before an address: keep it before a list or an example, and write the connector when it stands for a cause or a contrast. A `LIST` hit is an item that does not end as "Punctuation and headings" asks. It skips one-item lists, items that end in a colon and bullet lists where every item has one to three words, since it cannot tell a verb. It also misses a *;*, or a full stop in the last item, after an address or a command. Check those by eye. It still lists a numbered list of short items with no verb, which stays without punctuation. Give the scanner one paragraph per line, with the `-` or `1.` of each list item and the `#` of each heading, and without tables. Decide each one with the range rule in "Numbers, dates, money", the rules in "Punctuation and headings" and the verbatim rule in "Copy that reads as written in Portugal".

Grammar and vocabulary partly adapted from sirj0k3r/european-portuguese-skill (MIT).
