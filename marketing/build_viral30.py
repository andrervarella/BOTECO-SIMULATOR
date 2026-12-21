# Comercial viral de ~30 s (vertical) com os personagens novos: Tico Desapego, Seu Dirceu e Cícero Diferenciado.
import build_curtos as B
from PIL import Image
B.NOME.update({'tico': 'TICO DESAPEGO', 'dirceu': 'SEU DIRCEU', 'cicero': 'CÍCERO DIFERENCIADO', 'adilson': 'ADILSON'})
CROP = {'vt_tico': ((150, 170, 630, 440), 17), 'vt_dirceu': ((280, 60, 760, 330), 17), 'vt_cicero': ((330, 170, 810, 440), 17)}
for n, (box, ini) in CROP.items():
    B.C2[n] = [im.crop(box).resize((960, 540), Image.LANCZOS) for im in B.seq(f'{B.T}/cap/{n}')[ini:]]
V9 = f'{B.T}/v9'; VOX = B.VOX
BLOCOS = [
    ('vt_tico', 'ELE TE VENDE DE TUDO', f'{V9}/hook.wav', 'tico', 'Aspirador importado. Funciona até fora da tomada!', 'malandro'),
    ('danca', 'LOGO', f'{V9}/marca.wav', None, 'Boteco Simulator! Puro suco do Brasil, o RPG brasileiro!', 'forro'),
    ('bike', 'ESSE É O ADILSON', f'{V9}/hist.wav', None, 'O Adilson perdeu tudo e voltou pro bairro.', 'flashback2'),
    ('vt_tico', 'A PECHINCHA', f'{VOX}/adilson/pg_dez.ogg', 'adilson', 'Pago dezão.', 'malandro'),
    ('vt_tico', None, f'{VOX}/adilson/pg_caro.ogg', 'adilson', 'Tá caro, hein! Tá caro, nossa!', 'malandro'),
    ('vt_dirceu', 'O TIOZÃO DA RUA', f'{VOX}/dirceu/p2.ogg', 'dirceu', 'ILUMINA AQUI, RAPAZ! Faz alguma coisa!', 'oficina'),
    ('vt_cicero', 'O ESPETO DIFERENCIADO', f'{V9}/espet.wav', None, '...e espetinho diferenciado!', 'forro_sanfona'),
    ('esp', None, f'{VOX}/cicero/cade.ogg', 'cicero', 'Eita, chama! Cadê o espetinho que tava aqui, papai?!', 'forro_sanfona'),
    ('danca', 'LOGO', f'{V9}/fim.wav', None, 'Marca aquele amigo que só paga dezão. Boteco Simulator!', 'bar'),
]
B.GAP_FALA, B.GAP_NARR = 0.2, 0.08
B.monta(f'{B.T}/viral30.mp4', BLOCOS)
