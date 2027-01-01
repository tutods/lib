import re,sys
W=r'\b(tela|telas|celular|celulares|mouse|aplicativos?|arquivos?|usuári[oa]s?|baixar|contato|registrar|registro|câmera|esportiv\w*|monitorar|equipe|você|vocês|gente|planilha|salvar|deletar|conectar|conexão|conectado|plugar|pendrive|notebook|HD externo|controle|travar|trava|senha|fones?|caixa de som|gerenciador|gerenciar|tênis|time|xícara|ônibus|trem|legal|bacana|cadastr\w*|acessar|tchau|valeu|garoto|banheiro|geladeira|nuvem\w* de|detalhe|irmão|aliás|ótimo|ônibus|site oficial|baixe|clique aqui|pegar|colocar|tomada de rede|imagem do monitor|instalação limpa|SSD externo)\b'
G=r'\b(?:est(?:ou|ás|á|amos|ão|ava|avas|ávamos|avam|ive|eve|iveram|ar|arem|eja|ejam|ará|arão|aria)|fic(?:o|as|a|amos|am|ou|aram|ava|avam|ar|arem)|and(?:o|as|a|amos|am|ou|aram|ava|avam|ar)|continu(?:o|as|a|amos|am|ou|aram|ava|avam|ar|arem|e|em))(?:\s+(?:já|ainda|sempre|só|também|mesmo))?\s+\w{2,}ndo\b'
F=r'\b(excelência|tecnologia de ponta|soluções personalizadas|experiência única|ao seu serviço|compromisso com|papel crucial|no mundo atual|é importante referir|vale a pena destacar|mergulhar em|em suma|aproveit[ae] já|não perc[ao]s?|em breve|por tempo limitado|últimas unidades|imperdível|revolucionári[oa]s?|de última geração)\b'
P=r'[«»—–]'
LINK=r"\b(por isso|por causa|assim|porque|porém|contudo|portanto|como|mas|já|enquanto|embora|apesar|quanto|também|ainda|mesmo|depois|antes|então|entretanto|até|agora|aqui|aí|ali|lá|n?est[ea]s?|n?ess[ea]s?|d?est[ea]s?|d?ess[ea]s?|n?isso|n?isto|disso|aquel[ea]s?|além|primeiro|segundo|por fim|no fim|caso|senão|ao contrário|quando|sempre que|para isso|para tal|por exemplo|[dn]?el[ea]s?|outr[oa]s?|amb[oa]s|tod[oa]s|cada|só|nem|e|ou|o resto|a mesma)\b"
def unlinked(a,b):
    w=re.findall(r'[\w-]+',b.lower())
    if re.search(LINK,' '.join(w[:6])): return False
    seen={x[:5] for x in re.findall(r'\w{5,}',a.lower())}
    return w[:1]==['se'] or not any(x[:5] in seen for x in w[:3] if len(x)>4)
def joins(s):
    """Yields a sentence that repeats the "Se" opening before it, or that ends three in a row with no link."""
    for para in s.split('\n'):
        S=[x for x in re.split(r'(?<=[.?!])\s+(?=[A-ZÁÉÍÓÚÂÊÔÀ"])',para.strip()) if x]; prev=False
        for a,b in zip(S,S[1:]):
            cur=unlinked(a,b)
            if re.match(r'se\b',a,re.I) and re.match(r'se\b',b,re.I) or cur and prev: yield b
            prev=cur
if sys.argv[1:]==['--check']:
    assert list(joins('Usa a rede de 5 GHz. Se estiveres longe, muda para a de 2,4 GHz. Se só vires um nome, é o router que escolhe.'))==['Se só vires um nome, é o router que escolhe.']
    assert list(joins('O plano é gratuito. Uma cópia demora dez minutos. Podes pedir uma revisão.'))==['Podes pedir uma revisão.']
    assert not list(joins('Usa a rede de 5 GHz ao pé do router. Para poderes escolher, ele tem de mostrar as duas. Quando só aparece um nome, é ele que decide.'))
    assert not list(joins('O plano é gratuito.\nUma cópia demora dez minutos.\nPodes pedir uma revisão.'))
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
    for b in joins(s): print(f,'JOIN |',b[:120])
