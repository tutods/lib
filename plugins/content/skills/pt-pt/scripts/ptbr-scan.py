import re,sys
W=r'\b(tela|telas|celular|celulares|mouse|aplicativos?|arquivos?|usuári[oa]s?|baixar|contato|registrar|registro|câmera|esportiv\w*|monitorar|equipe|você|vocês|gente|planilha|salvar|deletar|conectar|conexão|conectado|plugar|pendrive|notebook|HD externo|controle|travar|trava|senha|fones?|caixa de som|gerenciador|gerenciar|tênis|time|xícara|ônibus|trem|legal|bacana|cadastr\w*|acessar|tchau|valeu|garoto|banheiro|geladeira|nuvem\w* de|detalhe|irmão|aliás|ótimo|ônibus|site oficial|baixe|clique aqui|pegar|colocar|tomada de rede|imagem do monitor|instalação limpa|SSD externo)\b'
G=r'\b(?:est(?:ou|ás|á|amos|ão|ava|avas|ávamos|avam|ive|eve|iveram|ar|arem|eja|ejam|ará|arão|aria)|fic(?:o|as|a|amos|am|ou|aram|ava|avam|ar|arem)|and(?:o|as|a|amos|am|ou|aram|ava|avam|ar)|continu(?:o|as|a|amos|am|ou|aram|ava|avam|ar|arem|e|em))(?:\s+(?:já|ainda|sempre|só|também|mesmo))?\s+\w{2,}ndo\b'
F=r'\b(excelência|tecnologia de ponta|soluções personalizadas|experiência única|ao seu serviço|compromisso com|papel crucial|no mundo atual|é importante referir|vale a pena destacar|mergulhar em|em suma|aproveit[ae] já|não perc[ao]s?|em breve|por tempo limitado|últimas unidades|imperdível|revolucionári[oa]s?|de última geração)\b'
P=r'[«»—–]'
LINK=r"\b(por causa|no entanto|todavia|logo|assim|porque|porém|contudo|portanto|como|mas|já|enquanto|embora|apesar|quanto|também|ainda|mesmo|depois|antes|então|entretanto|até|agora|aqui|aí|ali|lá|n?est[ea]s?|n?ess[ea]s?|d?est[ea]s?|d?ess[ea]s?|n?isso|n?isto|disso|aquel[ea]s?|além|primeiro|segundo|por fim|no fim|caso|senão|(?:ao|pelo) contrário|quando|sempre que|para tal|por exemplo|[dn]?el[ea]s?|outr[oa]s?|amb[oa]s|tod[oa]s|cada|só|nem|e|ou|o resto|a mesma)\b"
ITEM=r'\s*(?:[-*•]|\d+[.)])\s+(.*)'
def colons(s):
    """Yields the text around a colon that a sentence continues after, headings and table rows left out."""
    for l in s.split('\n'):
        if l.lstrip().startswith(('#','|')): continue
        for m in re.finditer(r'(?<!exemplo):\**[ \t]+(?=[a-zà-ÿ])(?!https?:)',l): yield l[max(0,m.start()-40):m.end()+40]
def lists(s):
    """Yields each list item that does not end in ";", or in a full stop when it is the last. Nested lists are judged alone."""
    stack=[]
    for l in s.split('\n')+['#']:
        if not l.strip(): continue
        m=re.match(ITEM,l); at=len(l)-len(l.lstrip()); num=m and l.lstrip()[0].isdigit()
        while stack and (at<stack[-1][0] or at==stack[-1][0] and num!=stack[-1][1]):
            _,n,items=stack.pop()
            if len(items)>1 and (n or any(len(x.split())>3 for x in items)):
                for i,x in enumerate(items):
                    if not re.search(r'(`|:|https?://\S*[^\s.,;:!?)])$',x) and not x.rstrip('*_').endswith('.' if i==len(items)-1 else ';'): yield x
        if m and (not stack or at>stack[-1][0]): stack.append((at,num,[]))
        if m: stack[-1][2].append(m[1].strip())
        elif stack: stack[-1][2][-1]+=' '+l.strip()
def unlinked(a,b):
    """Tells whether b shows no link to a. An opening "quando" or "se só" counts as a bare "se"."""
    w=re.findall(r'[\w-]+',re.sub(r'^(quando|se só)\b','se',b.lower()))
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
    for x in ('Se só vires um nome, é o router que escolhe.','Quando vires um nome, é o router que escolhe.','Se o plano mudar, recebes um aviso.','Podes pedir uma revisão do texto depois.','Podes abrir o plano.'):
        assert list(joins('Usa a rede de 5 GHz. O plano é gratuito. '+x))==[x],x
    for x in ('Podes pedir uma revisão extra depois.','Podes mudar planos.','No entanto, podes pedir uma revisão.','Todavia, podes pedir uma revisão.','Pelo contrário, podes pedir uma revisão.','Logo, podes pedir uma revisão.','Por isso, podes pedir uma revisão.','Quando isso acontece, recebes um aviso.'):
        assert not list(joins('Usa a rede de 5 GHz. O plano é gratuito. '+x)),x
    assert list(joins('Se a ligares, gasta mais bateria. Se também a desligares, gasta menos.'))==['Se também a desligares, gasta menos.']
    assert all(list(colons(s)) for s in ('A diferença está na frequência: as mais altas são mais rápidas.','Escolhe **a banda:** depende da distância.'))
    assert not any(list(colons(s)) for s in ('Os passos são estes:\n- abre a app;','Abre às 14:30.','Vê o vídeo: https://exemplo.pt agora.','O aviso diz: "sem rede".','# Wi-Fi: qual usar','| Banda: a mais alta |','Por exemplo: um cabo.'))
    assert len(list(lists('1. Aproxima-te do router, porque a rede tem menos alcance.\n2. Procura-a com outro telemóvel.\n3. Confirma nas definições do router.')))==2
    assert list(lists('- abre a app do router; e\n- escolhe a rede de 5 GHz'))==['abre a app do router; e','escolhe a rede de 5 GHz']
    assert not any(list(lists(s)) for s in ('- abre a app do router;\n\n- escolhe a rede de 5 GHz.','- Um cabo\n- Um router','1. Abre o terminal e corre `ls`\n2. Abre https://exemplo.pt\n3. Confirma que a lista aparece.','- abre a app\n  do router;\n- escolhe a rede de 5 GHz.\nTexto.'))
    for s,hits in (
        ('- abre a app do router.\n\n- escolhe a rede de 5 GHz.',['abre a app do router.']),
        ('- abre a app\n  do router.\n- escolhe a rede de 5 GHz.',['abre a app do router.']),
        ('- abre a app do router;\n- escolhe a rede de 5 GHz.\n\n1. Abre a app do router;\n2. Liga o router.',[]),
        ('- abre a app do router;\n- escolhe a rede de 5 GHz.\nTexto.\n- abre a app do router;\n- liga o router.',[]),
        ('- abre a app do router',[]),
        ('- No computador com Windows:\n  - abre a app do router;\n  - escolhe a rede de 5 GHz.\n- Para o Mac:\n  - abre a app do router;\n  - escolhe a rede de 5 GHz;',['escolhe a rede de 5 GHz;']),
        ('- abre a app do router\n  - escolhe a rede;\n  - liga o router.\n- confirma a rede.',['abre a app do router']),
        ('1. Abre a app\n2. Liga o router.',['Abre a app']),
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
