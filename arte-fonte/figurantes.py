"""FREGUESES POR PEÇAS (31/12/2026). Lê 9 desenhos base do PixelLab (3 pessoas x frente, lado sentado, costas), separa
cabeça e corpo, pinta 3 camisas e acerta a pele do corpo com a da cabeça. Saída: um atlas só (12x12 células de 64 px).
Células 0-80: corpo = vista*27 + corpo*9 + pele*3 + camisa. 81-89: cabeça = 81 + vista*3 + cabeça.
90-143: braço = 90 + vista*27 + corpo*9 + pele*3 + pose (0 copo no peito, 1 bebendo, 2 gesticulando), só frente e lado."""
import colorsys, pathlib
from PIL import Image, ImageDraw
P = pathlib.Path(__file__).parent
SRC = [['A_15', 'A_1', 'A_7'], ['B_0', 'B_1', 'B_2'], ['C_4', 'C_2', 'C_11']]
# até que linha tudo é cabeça; depois, trechos [linha, x0, x1] do queixo
CORTE = [[(19, [(20, 22, 42), (21, 22, 42), (22, 23, 41), (23, 24, 40), (24, 26, 38)]), (22, [(23, 25, 40), (24, 26, 39), (25, 28, 37), (26, 30, 35)]), (21, [(22, 25, 38), (23, 26, 37), (24, 27, 36), (25, 29, 34)])],
         [(17, [(18, 24, 41), (19, 24, 41), (20, 25, 41), (21, 26, 40), (22, 26, 39), (23, 28, 38)]), (21, [(22, 29, 38)]), (20, [(21, 28, 37)])],
         [(17, []), (18, []), (17, [])]]
NECK = [[(32, 24), (32, 25), (32, 24)], [(32, 22), (33, 22), (32, 21)], [(32, 18), (32, 19), (32, 18)]]   # onde a cabeça encaixa
OMBRO = [[20, 23, 22], [18, 22, 21], [18, 19, 18]]
MATIZ = [[(90, 170), (90, 170), (90, 170)], [(345, 368), (90, 170), (200, 250)], [(70, 170), (110, 175), (90, 150)]]
CALCA = [[48, 42, 47], [44, 41, 41], [44, 42, 46]]        # a camisa acaba por aqui (chinelo verde não é camisa)
CAMISA = [((112, 30, 28), (190, 58, 44), (226, 98, 70)), ((128, 78, 22), (214, 152, 50), (246, 198, 94)), ((28, 50, 92), (58, 100, 162), (104, 152, 208))]
ESC = (18, 10, 10)
def hsv(c): h, s, v = colorsys.rgb_to_hsv(*[x / 255 for x in c[:3]]); return h * 360, s, v
def pele(c): h, s, v = hsv(c); return c[3] > 0 and 8 <= h <= 34 and s > .28 and v > .32
def mistura(a, b, t): return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))
def abre(n): return Image.open(P / 'figurantes' / f'{n}.png').convert('RGBA')
def cabeca(v, h):
    s = abre(SRC[v][h]); o = Image.new('RGBA', (64, 64)); y0, tr = CORTE[v][h]
    for y in range(y0 + 1):
        for x in range(64): o.putpixel((x, y), s.getpixel((x, y)))
    for y, a, b in tr:
        for x in range(a, b + 1): o.putpixel((x, y), s.getpixel((x, y)))
    return o
def tom(img, y1=64):
    L = sorted((c for y in range(y1) for x in range(64) if pele(c := img.getpixel((x, y)))), key=lambda c: sum(c[:3]))
    L = L[len(L) // 5:]; return tuple(sum(c[i] for c in L) / len(L) for i in range(3))
CAB = [[cabeca(v, h) for h in range(3)] for v in range(3)]
PELE = [[tom(CAB[v][h] if v < 2 else abre(SRC[v][h])) for h in range(3)] for v in range(3)]
def corpo(v, b, k, p):
    s = abre(SRC[v][b]); o = s.copy(); y0, tr = CORTE[v][b]
    for y in range(y0 + 1):
        for x in range(64): o.putpixel((x, y), (0, 0, 0, 0))
    for y, a, c in tr:
        for x in range(a, c + 1): o.putpixel((x, y), (0, 0, 0, 0))
    m0, m1 = MATIZ[v][b]; sh = {}
    for y in range(OMBRO[v][b], CALCA[v][b]):
        for x in range(64):
            c = o.getpixel((x, y)); h, sa, va = hsv(c)
            if c[3] and sa > .2 and va > .2 and (m0 <= h <= m1 or m0 <= h + 360 <= m1): sh[(x, y)] = va
    lo, hi = min(sh.values()), max(sh.values()); med = sorted(sh.values())[len(sh) // 2]
    mt = tom(o); alvo = PELE[v][k]
    for y in range(64):
        for x in range(64):
            c = o.getpixel((x, y))
            if (x, y) in sh:
                t = sh[(x, y)]; A, M, B = CAMISA[p]
                n = mistura(A, M, (t - lo) / max(med - lo, .01)) if t <= med else mistura(M, B, (t - med) / max(hi - med, .01))
                o.putpixel((x, y), n + (255,))
            elif pele(c) and not (y >= CALCA[v][b] - 3 and hsv(c)[1] < .35):
                o.putpixel((x, y), tuple(min(255, int(c[i] * alvo[i] / mt[i])) for i in range(3)) + (255,))
    # miolo por trás do queixo: pescoço na sombra e camisa dos lados, pra cabeça mais fina não deixar buraco
    cx, ny = NECK[v][b]; A, M, B = CAMISA[p]; esc = tuple(int(q * .66) for q in alvo) + (255,)
    for y in range(OMBRO[v][b] - 2, ny + 3):
        xs = [x for x in range(64) if o.getpixel((x, y))[3]]
        if y < OMBRO[v][b]:
            for x in range(cx - 4, cx + 5): o.putpixel((x, y), esc)
            continue
        e = [x for x in xs if x < cx - 4]; d = [x for x in xs if x > cx + 4]
        if not e or not d: 
            for x in range(cx - 4, cx + 5):
                if not o.getpixel((x, y))[3]: o.putpixel((x, y), esc)
            continue
        for x in range(max(e) + 1, min(d)):
            if o.getpixel((x, y))[3]: continue
            o.putpixel((x, y), esc if abs(x - cx) <= 4 else ((ESC if y == OMBRO[v][b] else M) + (255,)))
    if v < 2: tira_braco(o, v, b)
    return o
# braço que vai segurar o copo: some do corpo (o braço novo é desenhado à parte). caixas x0,y0,x1,y1
TIRA = [[(47, 31, 63, 50), (46, 37, 63, 52), (43, 32, 63, 50)], [(45, 28, 63, 43), (43, 34, 63, 44), (42, 29, 63, 43)]]
def tira_braco(o, v, b):
    x0, y0, x1, y1 = TIRA[v][b]
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            c = o.getpixel((x, y))
            if pele(c) or (c[3] and sum(c[:3]) < 90): o.putpixel((x, y), (0, 0, 0, 0))
    for y in range(64):      # pontinho solto que sobrou do braço
        for x in range(1, 63):
            if o.getpixel((x, y))[3] and sum(1 for i in range(-2, 3) for j in range(-2, 3) if 0 <= y + j < 64 and 0 <= x + i < 64 and o.getpixel((x + i, y + j))[3]) < 7: o.putpixel((x, y), (0, 0, 0, 0))
COTOVELO = [[(49, 32), (47, 37), (45, 32)], [(43, 32), (42, 33), (41, 31)]]
def braco(v, b, k, pose):
    o = Image.new('RGBA', (64, 64)); d = ImageDraw.Draw(o); ex, ey = COTOVELO[v][b]; cx, ny = NECK[v][b]
    t = PELE[v][k]; cl = tuple(int(q) for q in t) + (255,); es = tuple(int(q * .72) for q in t) + (255,); E = ESC + (255,)
    if v == 0: mx, my = [(cx + 9, ny + 9), (cx + 4, ny + 1), (ex + 6, ey - 13)][pose]
    else: mx, my = [(cx + 17, ny + 7), (cx + 10, ny + 1), (cx + 17, ny - 1)][pose]
    d.line((ex, ey, mx, my), fill=E, width=7); d.ellipse((ex - 3, ey - 3, ex + 3, ey + 3), fill=E); d.ellipse((mx - 3, my - 3, mx + 3, my + 3), fill=E)
    d.line((ex, ey, mx, my), fill=cl, width=4); d.line((ex + 1, ey + 1, mx + 1, my + 1), fill=es, width=2); d.ellipse((mx - 2, my - 2, mx + 2, my + 2), fill=cl)
    if pose < 2:      # copo americano com cerveja e colarinho
        gx, gy = (mx - 3, my - 7) if v == 0 else (mx - 1, my - 7)
        d.rectangle((gx, gy, gx + 6, gy + 9), fill=E); d.rectangle((gx + 1, gy + 4, gx + 5, gy + 8), fill=(240, 164, 36, 255)); d.rectangle((gx + 1, gy + 1, gx + 5, gy + 3), fill=(255, 246, 224, 255)); d.line((gx + 1, gy + 4, gx + 1, gy + 7), fill=(255, 214, 110, 255))
        d.rectangle((mx - 3, my, mx + 1, my + 2), fill=cl); d.line((mx - 3, my + 3, mx + 1, my + 3), fill=E)
    else:
        for dx, dy in [(-2, -5), (0, -6), (2, -5)]: d.line((mx + dx, my - 2, mx + dx, my + dy), fill=cl)
        d.point([(mx - 1, my - 4), (mx + 1, my - 4)], fill=es)
    return o
AT = Image.new('RGBA', (768, 768))
def poe(i, im): AT.paste(im, ((i % 12) * 64, (i // 12) * 64))
for v in range(3):
    for h in range(3): poe(81 + v * 3 + h, CAB[v][h])
    for b in range(3):
        for k in range(3):
            for p in range(3): poe(v * 27 + b * 9 + k * 3 + p, corpo(v, b, k, p))
            if v < 2:
                for q in range(3): poe(90 + v * 27 + b * 9 + k * 3 + q, braco(v, b, k, q))
AT.save(P.parent / 'game/assets/cenario/figurantes.png', optimize=True)
if __name__ == '__main__':     # folha de conferência: 27 combinações por vista
    W = Image.new('RGB', (18 * 100, 6 * 132 + 0), (150, 140, 125))
    cel = lambda i: AT.crop(((i % 12) * 64, (i // 12) * 64, (i % 12) * 64 + 64, (i // 12) * 64 + 64))
    n = 0
    for v in range(3):
        for h in range(3):
            for b in range(3):
                for p in range(3):
                    im = cel(v * 27 + b * 9 + h * 3 + p); q = (n % 3); hd = cel(81 + v * 3 + h); off = (NECK[v][b][0] - NECK[v][h][0], NECK[v][b][1] - NECK[v][h][1])
                    t = Image.new('RGBA', (64, 64)); t.alpha_composite(im)
                    hh = Image.new('RGBA', (64, 64)); hh.paste(hd, off); t.alpha_composite(hh)
                    if v < 2: t.alpha_composite(cel(90 + v * 27 + b * 9 + h * 3 + p))
                    t = t.resize((128, 128), 0); W.paste(t, ((n % 18) * 100 - 14, (n // 18) * 132), t); n += 1
    W.save('/tmp/a.png')
