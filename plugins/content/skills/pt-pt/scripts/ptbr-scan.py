import re,sys
W=r'\b(tela|telas|celular|celulares|mouse|aplicativos?|arquivos?|usuári[oa]s?|baixar|contato|registrar|registro|câmera|esportiv\w*|monitorar|equipe|você|vocês|gente|planilha|salvar|deletar|conectar|conexão|conectado|plugar|pendrive|notebook|HD externo|controle|travar|trava|senha|fones?|caixa de som|gerenciador|gerenciar|tênis|time|xícara|ônibus|trem|legal|bacana|cadastr\w*|acessar|tchau|valeu|garoto|banheiro|geladeira|nuvem\w* de|detalhe|irmão|aliás|ótimo|ônibus|site oficial|baixe|clique aqui|pegar|colocar|tomada de rede|imagem do monitor|instalação limpa|SSD externo)\b'
G=r'\b(?:est(?:ou|ás|á|amos|ão|ava|avas|ávamos|avam|ive|eve|iveram|ar|arem|eja|ejam|ará|arão|aria)|fic(?:o|as|a|amos|am|ou|aram|ava|avam|ar|arem)|and(?:o|as|a|amos|am|ou|aram|ava|avam|ar)|continu(?:o|as|a|amos|am|ou|aram|ava|avam|ar|arem|e|em))(?:\s+(?:já|ainda|sempre|só|também|mesmo))?\s+\w{2,}ndo\b'
F=r'\b(excelência|tecnologia de ponta|soluções personalizadas|experiência única|ao seu serviço|compromisso com|papel crucial|no mundo atual|é importante referir|vale a pena destacar|mergulhar em|em suma|aproveit[ae] já|não perc[ao]s?|em breve|por tempo limitado|últimas unidades|imperdível|revolucionári[oa]s?|de última geração)\b'
P=r'[«»—–]'
LINK=r"\b(por causa|no entanto|todavia|logo|assim|porque|porém|contudo|portanto|como|mas|já|enquanto|embora|apesar|quanto|também|ainda|mesmo|depois|antes|então|entretanto|agora|aqui|aí|ali|lá|daí|pois|[dn]?es[st][ea]s?|[dn]?isso|n?isto|aquel[ea]s?|além|primeiro|por fim|no fim|por último|finalmente|em seguida|a seguir|em contrapartida|por sua vez|consequentemente|de facto|com efeito|da mesma forma|ao passo que|pelo que|dado que|visto que|caso|senão|(?:ao|pelo) contrário|quando|sempre que|para tal|por exemplo|[dn]?el[ea]s?|outr[oa]s?|amb[oa]s|tod[oa]s|cada|só|nem|ou|o resto|a mesma|^(?:e|até|segundo) )\b"
ITEM=r'(?![-*\s]+$)\s*([-*•]|\d+[.)])\s(.*)'
def colons(s):
    """Yields the text around a colon that a sentence continues after, headings and table rows left out."""
    for l in s.split('\n'):
        if l.lstrip().startswith(('#','|')): continue
        for m in re.finditer(r'(?<![Ee]xemplo):\**[ \t]+(?=[a-zà-ÿ])(?!https?:)',l): yield l[max(0,m.start()-40):m.end()+40]
def lists(s):
    """Yields each list item that does not end in ";", or in a full stop when it is the last. Nested lists are judged alone."""
    stack=[]
    for l in s.split('\n')+['#']:
        if not l.strip(): continue
        m=re.match(ITEM,l); at=len(l)-len(l.lstrip()); kind=m and m[1][-1]
        while stack and (at<stack[-1][0] or at==stack[-1][0] and kind!=stack[-1][1]):
            _,k,items=stack.pop()
            if len(items)>1 and (k in '.)' or any(len(x.split())>3 for x in items)):
                for i,x in enumerate(items):
                    if not re.search(r'(`|:[*_]*|https?://\S*[^.,;!?)])$',x) and not x.rstrip('*_').endswith('.' if i==len(items)-1 else ';'): yield x
        if m and (not stack or at>stack[-1][0]): stack.append((at,kind,[]))
        if m: stack[-1][2].append(m[2].strip())
        elif stack: stack[-1][2][-1]+=' '+l.strip()
def unlinked(a,b):
    """Tells whether b shows no link to a. An opening "quando", "quando só" or "se só" counts as a bare "se"."""
    w=re.findall(r'[\w-]+',re.sub(r'^(quando|se)( só)?\b','se',b.lower()))
    if re.search(LINK,' '.join(w[:6])): return False
    seen={x[:5] for x in re.findall(r'\w{5,}',a.lower())}
    return w[:1]==['se'] or not any(x[:5] in seen for x in w[:3])
def joins(s):
    """Yields a sentence that repeats the "Se" opening before it, or that ends three in a row with no link."""
    for para in s.split('\n'):
        if re.match(ITEM,para): continue
        S=re.split(r'(?<=[.?!])\s+(?=[A-ZÁÉÍÓÚÂÊÔÀ"])',para.strip()); prev=False
        for a,b in zip(S,S[1:]):
            cur=unlinked(a,b)
            if re.match(r'se\b',a,re.I) and re.match(r'se\b',b,re.I) or cur and prev: yield b
            prev=cur
if sys.argv[1:]==['--check']:
    assert list(joins('Usa a rede de 5 GHz. Se estiveres longe, muda para a de 2,4 GHz. Se só vires um nome, é o router que escolhe.'))==['Se só vires um nome, é o router que escolhe.']
    assert list(joins('O plano é gratuito. Uma cópia demora dez minutos. Podes pedir uma revisão.'))==['Podes pedir uma revisão.']
    assert not list(joins('Usa a rede de 5 GHz ao pé do router. Para poderes escolher, ele tem de mostrar as duas. Quando só aparece um nome, é ele que decide.'))
    assert not list(joins('O plano é gratuito.\nUma cópia demora dez minutos.\nPodes pedir uma revisão.'))
    assert not list(joins('1. Abre a app.\n2. Liga o router. Espera um minuto. Uma luz acende.'))
    for x in ('Se só vires um nome, é o router que escolhe.','Quando vires um nome, é o router que escolhe.','Quando só vires um nome, é o router que escolhe.','Se o plano mudar, recebes um aviso.','Podes pedir uma revisão do texto depois.','Podes abrir o plano.','Podes guardar fotografias e vídeos.','Podes guardar até dez vídeos.','Podes ver o segundo vídeo.','E-mails novos chegam hoje.','Podes abrir o catálogo.','Comodidade conta muito.','Se sólido, o plano mantém-se.',*(c+'xyz' for c in 'AZÁÉÍÓÚÂÊÔÀ"')):
        assert list(joins('Usa a rede de 5 GHz. O plano é gratuito. '+x))==[x],x
    for x in ('Podes pedir uma revisão extra depois.','Podes mudar planos.','Podes pedir uma revisão quando quiseres.','Quando isso acontece, recebes um aviso.',*(c+' podes pedir uma revisão.' for c in ('No entanto,','Todavia,','Logo,','Pois','Daí','Em seguida,','A seguir,','Por último,','Finalmente,','Em contrapartida,','Por sua vez,','Consequentemente,','De facto,','Com efeito,','Da mesma forma,','Ao passo que','Pelo que','Dado que pagas,','Visto que pagas,','E','Até','Segundo o autor,'))):
        assert not list(joins('Usa a rede de 5 GHz. O plano é gratuito. '+x)),x
    for s,hits in (
        (' Se a ligares, gasta mais bateria. Se também a desligares, gasta menos. ',['Se também a desligares, gasta menos.']),
        ('1. Abre a app.\n*Nota* sobre a rede? \tO plano é gratuito! Podes guardar vídeos.',['Podes guardar vídeos.']),
        ('O plano é gratuito.Uma cópia demora dez minutos. Podes guardar vídeos.',[]),
        ('A rede é lenta. A casa é grande. A casa tem dois pisos.',['A casa tem dois pisos.']),
        ('A rede é lenta. O transporte é caro. Portes baixos ajudam.',['Portes baixos ajudam.']),
        ('A rede é lenta. Câmaras novas chegam hoje. Uma câmara avariou.',[]),
        ('O router é novo. Há dois planos. Um plano é gratuito.',[]),
        ('Se a ligares, gasta mais. O plano é gratuito.',[]),
        ('Se a ligares, gasta mais. Seleciona a rede.',[]),
        ('Seleciona a rede. Se a ligares, gasta mais.',[]),
        ('O plano é gratuito. Uma cópia demora dez minutos, etc. podes pedir.',[]),
        ('O plano é gratuito. Uma cópia demora dez minutos. Por isso, espera. Abre o router.',[]),
    ): assert list(joins(s))==hits,s
    assert all(re.fullmatch(LINK,x) for x in ('este','nesta','destes','esse','nessa','dessas','isso','nisso','disso','isto','nisto','aquele','aquelas','ele','nela','deles','outro','outras','ambos','ambas','todos','todas','ao contrário','pelo contrário'))
    assert all(list(colons(s))==[s] for s in ('A diferença está na frequência: as mais altas são mais rápidas.','Escolhe **a banda:** depende da distância.','É simples: \tà noite é grátis.','É simples: é grátis.','A conta é esta: zero euros.','A ligação é segura: https cifra tudo.'))
    assert list(colons('# Wi-Fi\n'+'a'*50+': '+'b'*50))==['a'*40+': '+'b'*40]
    assert not any(list(colons(s)) for s in ('Os passos são estes:\n- abre a app;','Abre às 14:30.','Corre build:web.','Vê o vídeo: https://exemplo.pt agora.','Vê o vídeo: http://exemplo.pt agora.','O aviso diz: "sem rede".',' # Wi-Fi: qual usar','| Banda: a mais alta |','Por exemplo: um cabo.','**Exemplo:** um cabo.'))
    assert len(list(lists('1. Aproxima-te do router, porque a rede tem menos alcance.\n2. Procura-a com outro telemóvel.\n3. Confirma nas definições do router.')))==2
    assert list(lists('- abre a app do router; e\n- escolhe a rede de 5 GHz'))==['abre a app do router; e','escolhe a rede de 5 GHz']
    assert not any(list(lists(s)) for s in ('- Um cabo novo\n- Um router','1. Abre o terminal e corre `ls`\n2. Abre https://exemplo.pt\n3. Confirma que a lista aparece.'))
    for s,hits in (
        ('- Um cabo de rede\n- Um router',['Um cabo de rede','Um router']),
        ('- _abre a app do router;_ \n- _escolhe a rede toda._',[]),
        ('* abre a app do router;\n* liga o router.\n\n* * *\n- abre a app do router;\n- liga o router.\n- - -\nTexto.',[]),
        ('* abre a app do router \n* liga o router.',['abre a app do router']),
        ('1. Abre a app:\n\t-\tabre a app do router;\n\t-\tliga\n\t\to router\n2. Liga o router.',['liga o router']),
        ('1. Abre a app:\n   - abre a app do router;\n   - liga o router.\n   * abre a app do router;\n   * liga o router.\n2. Liga o router.',[]),
        ('1. Abre a app;\n2. ',['']),
        ('1. Abre a app;\n. Liga o router',[]),
        ('- abre a app do router;\n- liga o router.\n* abre a app do router;\n* liga o router.\n1. Abre a app;\n2. Liga o router.\n1) Abre a app;\n2) Liga o router.',[]),
        ('• abre a app do router\n• liga o router.',['abre a app do router']),
        ('1) Abre a app\n2) Liga o router.',['Abre a app']),
        ('9. Abre a app;\n10. Liga o router',['Liga o router']),
        ('1. Abre http://exemplo.pt\n2. Abre https://exemplo.pt agora\n3. Vê https://exemplo.pt!\n4. Vê https://exemplo.pt?\n5. Vê https://exemplo.pt,\n6. Vê https://exemplo.pt;',['Abre https://exemplo.pt agora','Vê https://exemplo.pt!','Vê https://exemplo.pt?','Vê https://exemplo.pt,','Vê https://exemplo.pt;']),
        ('- abre a app do router.\n \n- escolhe a rede de 5 GHz.',['abre a app do router.']),
        ('- abre a app\n  do router.\n- escolhe a rede de 5 GHz.',['abre a app do router.']),
        ('- abre a app do router;\n- escolhe a rede de 5 GHz.\n\n1. Abre a app do router;\n2. Liga o router.',[]),
        ('- abre a app do router;\n- escolhe a rede de 5 GHz.\nTexto.\n- abre a app do router;\n- liga o router.',[]),
        ('- abre a app do router',[]),
        ('- No computador com Windows:\n  - abre a app do router;\n  - escolhe a rede de 5 GHz.\n- Para o Mac:\n  - abre a app do router;\n  - escolhe a rede de 5 GHz;',['escolhe a rede de 5 GHz;']),
        ('- abre a app do router\n  - escolhe a rede;\n  - liga o router.\n- confirma a rede.',['abre a app do router']),
        ('1. Abre a app\n2. Liga o router.',['Abre a app']),
        ('1. **No Windows:**\n   - abre a app;\n   - liga o router.\n2. __No Mac:__\n   - abre a app;\n   - liga o router.',[]),
        ('- **abre a app do router;**\n- *escolhe a rede de 5 GHz.*',[]),
        ('1. Abre https://exemplo.pt.\n2. Lê o [guia](https://exemplo.pt)\n3. Abre https://exemplo.pt/',['Abre https://exemplo.pt.','Lê o [guia](https://exemplo.pt)']),
    ): assert list(lists(s))==hits,s
    assert all(re.search(P,s) for s in ('Clica em «Guardar».','É rápido — e gratuito.','De 10–20 segundos.'))
    assert not any(re.search(P,s) for s in ('Verifica-se que o pequeno-almoço é às 9h.','Escolhe "Guardar".'))
    assert all(re.search(F,s,re.I) for s in ('Não percas esta oferta.','Disponível em breve.','Tecnologia de ponta ao seu serviço.'))
    assert not any(re.search(F,s,re.I) for s in ('A loja abre a 3 de março.','Custa 12,50 €.'))
    hit=lambda s: bool(re.search(G,s,re.I))
    assert all(map(hit,('Estou fazendo o jantar.','O pedido está sendo analisado.','Ela continua trabalhando.','Ficou esperando.','Estamos já preparando tudo.')))
    assert not any(map(hit,('Mantendo o botão premido, o telemóvel reinicia.','Está a ser analisado.','Fica no segundo andar.','Quando o mundo está pronto.','Está tudo a funcionar, usando o cabo.')))
    sys.exit(print('ptbr-scan: ok'))
srcs=[(f,open(f).read()) for f in sys.argv[1:]] or [('-',sys.stdin.read())]
for f,s in srcs:
    for tag,p in (('WORD',W),('GERUND',G),('FILLER',F),('PUNCT',P)):
        for m in re.finditer(p,s,re.I): print(f,tag,m.group(0),'|',s[max(0,m.start()-40):m.end()+40].replace('\n',' '))
    for tag,g in (('JOIN',joins),('COLON',colons),('LIST',lists)):
        for b in g(s): print(f,tag,'|',b[:120])
