import re,sys
W=r'\b(tela|telas|celular|celulares|mouse|aplicativos?|arquivos?|usuári[oa]s?|baixar|contato|registrar|registro|câmera|esportiv\w*|monitorar|equipe|você|vocês|gente|planilha|salvar|deletar|conectar|conexão|conectado|plugar|pendrive|notebook|HD externo|controle|travar|trava|senha|fones?|caixa de som|gerenciador|gerenciar|tênis|time|xícara|ônibus|trem|legal|bacana|cadastr\w*|acessar|tchau|valeu|garoto|banheiro|geladeira|nuvem\w* de|detalhe|irmão|aliás|ótimo|ônibus|site oficial|baixe|clique aqui|pegar|colocar|tomada de rede|imagem do monitor|instalação limpa|SSD externo)\b'
G=r'\b(?:est(?:ou|ás|á|amos|ão|ava|avas|ávamos|avam|ive|eve|iveram|ar|arem|eja|ejam|ará|arão|aria)|fic(?:o|as|a|amos|am|ou|aram|ava|avam|ar|arem)|and(?:o|as|a|amos|am|ou|aram|ava|avam|ar)|continu(?:o|as|a|amos|am|ou|aram|ava|avam|ar|arem|e|em))(?:\s+(?:já|ainda|sempre|só|também|mesmo))?\s+\w{2,}ndo\b'
F=r'\b(excelência|tecnologia de ponta|soluções personalizadas|experiência única|ao seu serviço|compromisso com|papel crucial|no mundo atual|é importante referir|vale a pena destacar|mergulhar em|em suma|aproveit[ae] já|não perc[ao]s?|em breve|por tempo limitado|últimas unidades|imperdível|revolucionári[oa]s?|de última geração)\b'
P=r'[«»—–]'
if sys.argv[1:]==['--check']:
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
    for m in re.finditer(W,s,re.I): print(f,'WORD',m.group(0),'|',s[max(0,m.start()-40):m.end()+40].replace('\n',' '))
    for m in re.finditer(G,s,re.I): print(f,'GERUND',m.group(0),'|',s[max(0,m.start()-40):m.end()+40].replace('\n',' '))
    for m in re.finditer(F,s,re.I): print(f,'FILLER',m.group(0),'|',s[max(0,m.start()-40):m.end()+40].replace('\n',' '))
    for m in re.finditer(P,s): print(f,'PUNCT',m.group(0),'|',s[max(0,m.start()-40):m.end()+40].replace('\n',' '))
