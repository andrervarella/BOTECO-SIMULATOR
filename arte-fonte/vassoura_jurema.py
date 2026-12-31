"""Vassoura da Dona Jurema (31/12/2026): vinha com cerda nas DUAS pontas. O retrato manda: cerda em cima, cabo liso embaixo."""
import pathlib, sys
from PIL import Image
P = pathlib.Path(__file__).parent; F = P / 'jurema_original.png'
s = Image.open(F).convert('RGBA'); tp = []
def molde(r, ox):
    global tp; T = s.crop((ox, r * 64 + 44, ox + 15, r * 64 + 62)); tp = [(x, y, T.getpixel((x, y))) for y in range(18) for x in range(15) if T.getpixel((x, y))[3]]
def acha(f):
    best = None
    for oy in range(34, 48):
        for ox in range(0, 50):
            e = 0
            for x, y, c in tp:
                q = f.getpixel((ox + x, oy + y)) if ox + x < 64 and oy + y < 64 else (0, 0, 0, 0); e += (abs(q[0] - c[0]) + abs(q[1] - c[1]) + abs(q[2] - c[2])) if q[3] else 400
            if best is None or e < best[0]: best = (e, ox, oy)
    return best
def cabo(f, ox, oy, apaga=True):
    if apaga:
        for x, y, c in tp:
            if ox + x < 64 and oy + y < 64: f.putpixel((ox + x, oy + y), (0, 0, 0, 0))
    px = [f.getpixel((ox + 5 + i, oy - 2)) for i in range(5)]
    for y in range(oy, min(oy + 17, 63)):
        for i in range(5): f.putpixel((ox + 5 + i, y), px[i])
    for i in range(1, 4): f.putpixel((ox + 5 + i, min(oy + 17, 63)), (20, 10, 8, 255))
if __name__ == '__main__':
    for r, bx in ((0, 3), (2, 45)):
        molde(r, bx)
        for i in range(9):
            f = s.crop((i * 64, r * 64, i * 64 + 64, r * 64 + 64)); e, ox, oy = acha(f); print(r, i, e, ox, oy); cabo(f, ox, oy); s.paste(f, (i * 64, r * 64))
    # de lado: ela sem vassoura (PixelLab) e a vassoura no ombro, por trás, pra não tapar o rosto
    f0 = s.crop((0, 0, 64, 64)); v = Image.new('RGBA', (15, 58)); v.paste(f0.crop((3, 3, 18, 24)), (0, 0))
    for y in range(21, 58): v.paste(f0.crop((8, 45, 13, 46)), (5, y))
    for x in range(5, 10): v.putpixel((x, 57), (20, 10, 8, 255))
    g = Image.new('RGBA', (120, 120)); g.paste(v, (52, 31)); g = g.rotate(42, Image.NEAREST, center=(60, 60))
    for i in range(9):
        a = Image.open(P / f'jurema_sem/{i}.png').convert('RGBA'); f = Image.new('RGBA', (64, 64))
        f.alpha_composite(g.crop((60 - 31, 60 - 28, 60 - 31 + 64, 60 - 28 + 64))); f.alpha_composite(a)
        s.paste(f, (i * 64, 64)); s.paste(f.transpose(Image.FLIP_LEFT_RIGHT), (i * 64, 192))
    s.save(sys.argv[1] if len(sys.argv) > 1 else '/tmp/ju/s.png')
