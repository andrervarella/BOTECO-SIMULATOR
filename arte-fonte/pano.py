"""Toalha, cortina de fita, bandeirinhas, neon e roupas do varal (31/12/2026). Desenho por código, menos as roupas (PixelLab)."""
import pathlib, random
from PIL import Image, ImageDraw
P = pathlib.Path(__file__).parent; S = P.parent / 'game/assets/cenario'; E = (22, 12, 12, 255); random.seed(4)
# toalha xadrez: 26 linhas de tampo (paradas) + 9 de barra (balança)
W, T, B = 35, 26, 9; o = Image.new('RGBA', (W, T + B)); c1, c2, c3 = (244, 236, 220), (226, 122, 108), (190, 44, 42)
for y in range(T + B):
    for x in range(W):
        a, b = (x // 4) % 2, (y // 4) % 2; c = [c1, c2, c3][a + b]
        if y >= T: c = tuple(int(q * .82) for q in c)
        if y >= T + B - 3 and (x % 8 in ((0, 7) if y == T + B - 3 else (0, 1, 6, 7) if y == T + B - 2 else (0, 1, 2, 5, 6, 7))): continue
        o.putpixel((x, y), c + (255,))
for x in range(W): o.putpixel((x, 0), E); o.putpixel((x, T), tuple(int(q * .6) for q in o.getpixel((x, T))[:3]) + (255,))
for y in range(T + B - 3): o.putpixel((0, y), E); o.putpixel((W - 1, y), E)
d = ImageDraw.Draw(o)
def copo(x, y): d.rectangle((x, y, x + 4, y + 7), fill=E); d.rectangle((x + 1, y + 3, x + 3, y + 6), fill=(240, 164, 36)); d.rectangle((x + 1, y + 1, x + 3, y + 2), fill=(255, 246, 224))
copo(7, 12); copo(23, 9)
d.rectangle((15, 3, 19, 16), fill=E); d.rectangle((16, 0, 18, 4), fill=E); d.rectangle((16, 7, 18, 15), fill=(120, 62, 22)); d.rectangle((17, 1, 17, 6), fill=(150, 82, 32)); d.rectangle((16, 9, 18, 12), fill=(240, 214, 130))
d.ellipse((9, 21, 16, 24), fill=E); d.rectangle((10, 22, 15, 23), fill=(214, 152, 74))
o.save(S / 'toalha.png')
# cortina de fita: 9 tiras de 3 px
CO = [(206, 52, 46), (238, 190, 60), (58, 128, 84), (62, 104, 178), (232, 224, 206)]; o = Image.new('RGBA', (27, 56))
for i in range(9):
    c = CO[i % 5]; h = 52 + (i * 7) % 4
    for y in range(h):
        k = 1.0 if y % 6 < 4 else .72
        for j in range(3): o.putpixel((i * 3 + j, y), tuple(int(q * k * (.6 if j == 2 else 1)) for q in c) + (255,))
for x in range(27):
    for y in range(3): o.putpixel((x, y), (74, 44, 26, 255) if y < 2 else E)
o.save(S / 'cortina.png')
# bandeirinhas: 5 cores x 3 posições, 11x13
o = Image.new('RGBA', (33, 65)); CB = [(214, 54, 46), (244, 196, 58), (46, 140, 86), (58, 110, 190), (232, 108, 160)]
for i, c in enumerate(CB):
    for q, dx in enumerate((-1, 0, 1)):
        for y in range(12):
            w = 9; sx = round(dx * y / 5.0)
            for x in range(w):
                if y >= 8 and abs(x - 4) < y - 7: continue
                X = q * 11 + 1 + x + sx
                if not q * 11 <= X < q * 11 + 11: continue
                borda = x in (0, w - 1) or y == 11 or (y >= 8 and abs(x - 4) == y - 7)
                o.putpixel((X, i * 13 + y), E if borda else (tuple(int(z * (.8 if x > 5 else 1)) for z in c) + (255,)))
o.save(S / 'bandeirinhas.png')
# neon GELADA + copo: tubo claro com contorno da cor
F = {'G': ['0111', '1000', '1011', '1001', '0111'], 'E': ['111', '100', '110', '100', '111'], 'L': ['100', '100', '100', '100', '111'], 'A': ['0110', '1001', '1111', '1001', '1001'], 'D': ['1110', '1001', '1001', '1001', '1110']}
o = Image.new('RGBA', (44, 13)); d = ImageDraw.Draw(o); d.rectangle((0, 0, 43, 12), fill=(28, 16, 22, 255)); d.rectangle((1, 1, 42, 11), fill=(48, 26, 36, 255)); x = 13; ON = (255, 236, 244, 255); HA = (255, 72, 150, 255)
px = []
for ch in 'GELADA':
    for j, r in enumerate(F[ch]):
        for i, b in enumerate(r):
            if b == '1': px.append((x + i, 4 + j))
    x += len(F[ch][0]) + 1
for a, b in px:
    for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        if (a + i, b + j) not in px: o.putpixel((a + i, b + j), (150, 30, 84, 255))
for q in px: o.putpixel(q, HA if q[1] > 5 else ON)
for a, b in [(3, 3), (3, 4), (3, 5), (3, 6), (3, 7), (3, 8), (3, 9), (4, 9), (5, 9), (6, 9), (7, 9), (7, 8), (7, 7), (7, 6), (7, 5), (7, 4), (7, 3), (8, 5), (9, 5), (9, 6), (9, 7), (8, 7)]: o.putpixel((a, b), (255, 214, 90, 255))
for a in (4, 5, 6): o.putpixel((a, 3), ON)
o.save(S / 'neon.png')
# roupas do varal: cada uma no seu arquivo, cortada rente
for n, i in {'listrada': 0, 'azul': 1, 'florida': 2, 'regata': 3, 'samba': 5, 'pano': 6, 'bermuda': 7, 'vestido': 13}.items():
    im = Image.open(P / f'varal/{i}.png').convert('RGBA'); b = im.getbbox(); x = Image.new('RGBA', (b[2] - b[0] + 8, b[3] - b[1] + 1)); x.paste(im.crop(b), (4, 0)); x.save(S / f'roupa_{n}.png')
