# Monta o trailer vertical (1080x1920, 30 fps) do Boteco Simulator: quadros em PIL, áudio no ffmpeg.
import os, glob, math, subprocess, random
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance

T = '/home/claude/trailer'
G = '/home/claude/repo/game/assets'
OUT = f'{T}/frames'
os.makedirs(OUT, exist_ok=True)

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

A = {n: seq(f'{T}/anim/{n}') for n in ['vassoura', 'junta', 'francesa', 'bira', 'truco', 'cobranca', 'largou', 'pensao'] if os.path.isdir(f'{T}/anim/{n}') and len(os.listdir(f'{T}/anim/{n}')) > 5}
C = {n: seq(f'{T}/cap/{n}') for n in ['title', 'bike', 'escolha', 'fuga', 'truco', 'fim', 'espa', 'cot', 'pen']}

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

