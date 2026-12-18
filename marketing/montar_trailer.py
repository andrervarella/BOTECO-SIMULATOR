# Monta o trailer vertical (1080x1920, 30 fps) do Boteco Simulator: quadros em PIL, áudio no ffmpeg.
import os, glob, math, subprocess, random
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance

T = '/home/claude/trailer'
G = '/home/claude/repo/game/assets'
OUT = f'{T}/frames'
os.makedirs(OUT, exist_ok=True)
for f in glob.glob(f'{OUT}/*.jpg'): os.remove(f)
W, H, FPS = 1080, 1920, 30
BANG = ImageFont.truetype('/home/claude/dl/Bangers-Regular.ttf', 120)
BANG_S = ImageFont.truetype('/home/claude/dl/Bangers-Regular.ttf', 76)
CW, CH = 1080, 608           # janela da cena (16:9) no meio da tela
CY = 640

keyart = Image.open(f'{G}/ui/title_keyart.png').convert('RGB')
logo = Image.open(f'{G}/ui/logo.png').convert('RGBA')
slogan = Image.open(f'{G}/ui/slogan.png').convert('RGBA')

def seq(folder):
    return [Image.open(p).convert('RGB') for p in sorted(glob.glob(f'{folder}/*'))]

def pix(im):  # pixel art: amplia sem borrar
    return im.resize((CW, CH), Image.NEAREST if im.width <= 300 else Image.LANCZOS)

_cache = {}
def scene(im, key):
    if key in _cache: return _cache[key]
    fg = pix(im)
    bg = im.resize((W * im.height // im.height, H), Image.LANCZOS) if False else im.resize((int(H * im.width / im.height), H), Image.LANCZOS)
    x = (bg.width - W) // 2
    bg = bg.crop((x, 0, x + W, H)).filter(ImageFilter.GaussianBlur(28))
    bg = ImageEnhance.Brightness(bg).enhance(0.45)
    _cache[key] = (fg, bg)
    return _cache[key]

def caption(text, color=(255, 206, 64), font=BANG, tilt=-3):
    d0 = ImageDraw.Draw(Image.new('RGBA', (10, 10)))
    bb = d0.textbbox((0, 0), text, font=font, stroke_width=10)
    w, h = bb[2] - bb[0] + 40, bb[3] - bb[1] + 40
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.text((26 - bb[0], 28 - bb[1]), text, font=font, fill=(170, 28, 22), stroke_width=12, stroke_fill=(170, 28, 22))
    d.text((20 - bb[0], 20 - bb[1]), text, font=font, fill=color, stroke_width=10, stroke_fill=(30, 14, 8))
    im = im.rotate(tilt, resample=Image.BICUBIC, expand=True)
    if im.width > W - 40:
        k = (W - 40) / im.width; im = im.resize((int(im.width * k), int(im.height * k)), Image.LANCZOS)
    return im

def scaled(im, k):
    return im.resize((max(1, int(im.width * k)), max(1, int(im.height * k))), Image.LANCZOS)

def pop(t, t0, dur=0.25):  # escala de "pulo" ao entrar
    x = (t - t0) / dur
    if x < 0: return 0.0
    if x >= 1: return 1.0
    return 1.0 + 0.25 * math.sin(x * math.pi) * (1 - x) + (x - 1) * 0 if x > 0.5 else 0.4 + 1.4 * x

caps_cache = {}
def cap(text, **kw):
    k = (text, tuple(sorted(kw.items())))
    if k not in caps_cache: caps_cache[k] = caption(text, **kw)
    return caps_cache[k]

A = {n: seq(f'{T}/anim/{n}') for n in ['vassoura', 'junta', 'francesa', 'bira', 'truco', 'cobranca'] if os.path.isdir(f'{T}/anim/{n}') and len(os.listdir(f'{T}/anim/{n}')) > 5}
C = {n: seq(f'{T}/cap/{n}') for n in ['title', 'bike', 'escolha', 'fuga', 'truco', 'fim']}

def anim_frame(name, t, t0, fps=9, pingpong=True):
    fr = A[name]; n = len(fr)
    i = int((t - t0) * fps)
    if pingpong:
        p = i % (2 * n - 2); i = p if p < n else 2 * n - 2 - p
    else:
        i = min(i, n - 1)
    return fr[i], f'{name}{i}'

def cap_frame(name, t, t0, fps=4):
    fr = C[name]; i = min(int((t - t0) * fps), len(fr) - 1)
    return fr[i], f'c{name}{i}'

# linha do tempo (segundos, casada com as pausas da narração)
SEG = [
    (0.00, 4.40, 'hook'),
    (4.40, 7.80, 'fita'),
    (7.80, 10.40, 'vidareal'),
    (10.40, 12.95, 'oficina'),
    (12.95, 15.20, 'truco'),
    (15.20, 18.85, 'fiado'),
    (18.85, 22.65, 'fuga'),
    (22.65, 31.00, 'fim'),
]
TOTAL = 31.0

def frame(t):
    seg = next(s for s in SEG if s[0] <= t < s[1])
    t0, t1, name = seg
    canvas = Image.new('RGB', (W, H), (28, 21, 18))
    shake = (0, 0)
    src = None; top = None; bottom = None; tilt_scene = 0
    if name == 'hook':
        z = 1.0 + 0.08 * (t - t0) / (t1 - t0)
        src, key = keyart, 'key'
        fg, bg = scene(src, key)
        canvas.paste(bg, (0, 0))
        f2 = scaled(fg, z); canvas.paste(f2, ((W - f2.width) // 2, CY + (CH - f2.height) // 2))
        if t - t0 < 0.35: shake = (random.randint(-14, 14), random.randint(-10, 10))
        lk = min(1.0, (t - t0) / 0.3) * (1.0 + 0.06 * math.sin((t - t0) * 6))
        lg = scaled(logo, 2.1 * lk)
        canvas.paste(lg, ((W - lg.width) // 2 + shake[0], 120 + shake[1]), lg)
        if t - t0 > 1.6:
            sk = min(1.0, (t - t0 - 1.6) / 0.25)
            sl = scaled(slogan, 1.35 * sk)
            canvas.paste(sl, ((W - sl.width) // 2, CY + CH + 90), sl)
        return canvas
    if name == 'fita':
        im, key = cap_frame('title', t, t0)
        im = ImageEnhance.Color(im).enhance(0.3)
        fg, bg = scene(im, key + 'old')
        fg = fg.copy(); d = ImageDraw.Draw(fg)
        for y in range(0, CH, 6): d.line([(0, y), (CW, y)], fill=(0, 0, 0), width=2)   # TV de tubo
        top = cap('VOCÊ SOPRAVA A FITA?', color=(255, 255, 255))
        if t > 6.95: bottom = cap('...CRESCEU!', font=BANG_S, tilt=4)
    elif name == 'vidareal':
        im, key = cap_frame('bike', t, t0)
        fg, bg = scene(im, key)
        top = cap('AGORA O JOGO É A VIDA REAL!')
    elif name == 'oficina':
        im, key = anim_frame('junta', t, t0)
        fg, bg = scene(im, key)
        top = cap('6 MESES NA OFICINA!')
        bottom = cap('"É A JUNTA DO CABEÇOTE"', font=BANG_S, color=(255, 255, 255), tilt=3)
    elif name == 'truco':
        if 'truco' in A: im, key = anim_frame('truco', t, t0, fps=10)
        else: im, key = cap_frame('truco', t, t0)
        fg, bg = scene(im, key)
        top = cap('TRUCO, LADRÃO!', color=(255, 255, 255))
        bottom = cap('VALENDO A SAIDEIRA', font=BANG_S, tilt=3)
    elif name == 'fiado':
        if 'cobranca' in A: im, key = anim_frame('cobranca', t, t0)
        else: im, key = cap_frame('escolha', t, t0)
        fg, bg = scene(im, key)
        top = cap('PENDURA AÍ, SEU OSVALDO!', color=(255, 255, 255))
        if t > 16.9: bottom = cap('FIADO SÓ AMANHÃ!', tilt=4)
    elif name == 'fuga':
        if t < 20.7: im, key = anim_frame('francesa', t, t0, fps=10)
        else: im, key = anim_frame('vassoura', t, 20.7, fps=11)
        fg, bg = scene(im, key)
        top = cap('SAIU SEM PAGAR?', color=(255, 255, 255))
        if t > 20.7:
            bottom = cap('CUIDADO COM A VASSOURA!', tilt=4)
            if t - 20.7 < 0.3: shake = (random.randint(-12, 12), random.randint(-8, 8))
    elif name == 'fim':
        fg, bg = scene(keyart, 'key')
        canvas.paste(bg, (0, 0))
        z = 1.0 + 0.05 * (t - t0) / (t1 - t0)
        f2 = scaled(fg, z); canvas.paste(f2, ((W - f2.width) // 2, CY + (CH - f2.height) // 2))
        lk = min(1.0, (t - t0) / 0.3) * (1.0 + 0.05 * math.sin((t - t0) * 5))
        lg = scaled(logo, 2.1 * lk)
        canvas.paste(lg, ((W - lg.width) // 2, 120), lg)
        sl = scaled(slogan, 1.35)
        canvas.paste(sl, ((W - sl.width) // 2, CY + CH + 70), sl)
        if t > 25.0:
            c2 = cap('A PRÓXIMA RODADA É POR MINHA CONTA!', font=BANG_S, color=(255, 255, 255), tilt=-2)
            canvas.paste(c2, ((W - c2.width) // 2, CY + CH + 330), c2)
        if t > 27.6:
            c3 = cap('...MENTIRA, É FIADO.', font=BANG_S, tilt=5)
            canvas.paste(c3, ((W - c3.width) // 2, CY + CH + 450), c3)
        return canvas
    canvas.paste(bg, (0, 0))
    # moldura de madeira em volta da cena
    d = ImageDraw.Draw(canvas)
    d.rectangle([shake[0] - 10, CY - 10 + shake[1], W + 10 + shake[0], CY + CH + 10 + shake[1]], fill=(236, 214, 176))
    canvas.paste(fg, (shake[0], CY + shake[1]))
    if top is not None:
        k = min(1.0, (t - t0) / 0.18)
        tp = scaled(top, 0.6 + 0.4 * k) if k < 1 else top
        canvas.paste(tp, ((W - tp.width) // 2, 330 - tp.height // 2), tp)
    if bottom is not None:
        canvas.paste(bottom, ((W - bottom.width) // 2, CY + CH + 110), bottom)
    # selo pequeno do logo no canto
    sm = scaled(logo, 0.6)
    canvas.paste(sm, (W - sm.width - 30, H - sm.height - 60), sm)
    return canvas

random.seed(7)
n = int(TOTAL * FPS)
for i in range(n):
    frame(i / FPS).save(f'{OUT}/{i:05d}.jpg', quality=88)
print('frames', n, 'anim', sorted(A))
