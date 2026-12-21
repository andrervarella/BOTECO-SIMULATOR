# Comercial longo (~80 s, vertical): cada cena acontece inteira, com as falas completas.
import build_curtos as B
from PIL import Image
B.NOME.update({'tico': 'TICO DESAPEGO', 'dirceu': 'SEU DIRCEU', 'cicero': 'CÍCERO DIFERENCIADO', 'adilson': 'ADILSON', 'osvaldo': 'SEU OSVALDO'})
def corta(nome, src, box, ini=0):
    B.C2[nome] = [im.crop(box).resize((960, 540), Image.LANCZOS) for im in B.seq(f'{B.T}/cap/{src}')[ini:]]
corta('tico_w', 'vt_tico', (0, 0, 960, 540), 30)          # chegada (painel já fechado)
corta('tico_c', 'vt_tico', (330, 150, 810, 420), 0)       # close no Tico
corta('dirceu_w', 'vt_dirceu', (0, 0, 960, 540), 30)
corta('dirceu_c', 'vt_dirceu', (330, 90, 810, 360), 0)
corta('cicero_w', 'vt_cicero', (0, 0, 960, 540), 30)
corta('cicero_c', 'vt_cicero', (330, 170, 810, 440), 0)
V9 = f'{B.T}/v9'; X = B.VOX
BLOCOS = [
    ('danca', 'LOGO', f'{V9}/marca.wav', None, 'Boteco Simulator! Puro suco do Brasil, o RPG brasileiro!', 'forro'),
    ('bike', 'ESSE É O ADILSON', f'{V9}/hist_full.wav', None, 'O Adilson perdeu tudo e voltou pro bairro. E o bairro inteiro quer vender alguma coisa pra ele.', 'flashback2'),
    ('tico_w', 'O TICO DESAPEGO', f'{V9}/n_tico.wav', None, 'Logo de cara, aparece o Tico Desapego. Ele vende de tudo... e você pechincha.', 'malandro'),
    ('tico_c', None, f'{X}/tico/pitch_aspirador.ogg', 'tico', 'Ó o bagulho, cachorro: aspirador importado. Funciona até fora da tomada! Puxa poeira, puxa sujeira, puxa até problema da tua vida. Isso aí na loja tá mais de mil conto.', 'malandro'),
    ('tico_c', None, f'{X}/tico/pede_aspirador.ogg', 'tico', 'Nem pra mim nem pra você: me dá cento e vinte conto e o bagulho é teu.', 'malandro'),
    ('tico_c', 'A PECHINCHA', f'{X}/adilson/pg_dez.ogg', 'adilson', 'Pago dezão.', 'malandro'),
    ('tico_c', 'A PECHINCHA', f'{X}/adilson/pg_cinq.ogg', 'adilson', 'Pago cinquentão, e olhe lá.', 'malandro'),
    ('tico_c', 'A PECHINCHA', f'{X}/adilson/pg_caro.ogg', 'adilson', 'Tá caro, hein! Tá caro, nossa!', 'malandro'),
    ('tico_c', None, f'{X}/tico/n05.ogg', 'tico', 'FECHOU! É nós, cachorro! ...podia ter chorado mais, viu? Eu ia aceitar vinte.', 'malandro'),
    ('escolha', 'VOCÊ ESCOLHE', f'{V9}/n_escolha.wav', None, 'Cada conversa tem escolha. E cada escolha dá um desfecho diferente.', 'bar'),
    ('dirceu_w', 'SEU DIRCEU', f'{V9}/n_dirceu.wav', None, 'Na rua, o Seu Dirceu conserta tudo. E você vira o ajudante dele.', 'oficina'),
    ('dirceu_c', None, f'{X}/dirceu/menu.ogg', 'dirceu', 'Ô rapaz! Chega aí que eu tô precisando de alguém com braço. Cabeça eu já tenho.', 'oficina'),
    ('dirceu_c', None, f'{X}/dirceu/p0.ogg', 'dirceu', 'ALICATE!', 'oficina'),
    ('dirceu_c', None, f'{X}/dirceu/p2.ogg', 'dirceu', 'ILUMINA AQUI, RAPAZ! Faz alguma coisa!', 'oficina'),
    ('dirceu_c', None, f'{X}/dirceu/alicate.ogg', 'dirceu', 'CADÊ O ALICATE?! Sumiu! Alguém pegou meu alicate! Eu ponho uma coisa aqui e some!', 'oficina'),
    ('cicero_w', 'CÍCERO DIFERENCIADO', f'{V9}/n_cicero.wav', None, 'Na praça, o espetinho diferenciado do Cícero. Você vira o espeto, serve o freguês e cuida da grelha.', 'forro_sanfona'),
    ('brasa', None, f'{X}/cicero/grelha.ogg', 'cicero', 'Cuida, papai! Quer trabalhar? Então segura essa grelha que a fila tá dobrando a esquina, visse!', 'forro_sanfona'),
    ('cicero_c', None, f'{X}/osvaldo/enc_cicero_osvaldo_0.ogg', 'osvaldo', 'Ô Cícero! Esse teu espetinho aí na praça tá roubando meu freguês!', 'forro_sanfona'),
    ('cicero_c', None, f'{X}/cicero/enc_cicero_osvaldo_1.ogg', 'cicero', 'Roubando nada, papai! Espeto dá sede, sede pede cerveja, cerveja é tua! Eu sou teu sócio e tu nem sabia!', 'forro_sanfona'),
    ('cicero_c', None, f'{X}/osvaldo/enc_cicero_osvaldo_2.ogg', 'osvaldo', '...então paga metade do aluguel, sócio.', 'forro_sanfona'),
    ('danca', 'LOGO', f'{V9}/n_fim.wav', None, 'Bico, pechincha, aposta e muita confusão. Boteco Simulator! Marca aquele amigo que só paga dezão!', 'bar'),
]
B.GAP_FALA, B.GAP_NARR = 0.25, 0.15
B.monta(f'{B.T}/viral_longo.mp4', BLOCOS)
