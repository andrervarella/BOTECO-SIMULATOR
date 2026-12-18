# Trailer v2 (vertical 1080x1920): narração do Bira por falas, vozes dos personagens, gameplay e cenas animadas.
import os, glob, subprocess, random, math
from trailer_common import *
from PIL import Image, ImageDraw

OUT2 = f'{T}/frames2'
os.makedirs(OUT2, exist_ok=True)
for f in glob.glob(f'{OUT2}/*.jpg'): os.remove(f)
VOX = '/home/claude/repo/game/assets/audio/vox'
SFX = '/home/claude/repo/game/assets/audio/sfx'

def dur(p):
    return float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', p], capture_output=True, text=True).stdout)

# trilha de áudio: (arquivo, início) e segmentos visuais (nome, início, fim)
audio = []; segs = []; sfx = []
t = 0.0
def line(i, name, pre=None, gap=0.18):
    global t
    t0 = t
    if pre:
        audio.append((pre, t)); t += dur(pre) + 0.08
    p = f'{T}/n3f/l{i:02d}.wav'
    audio.append((p, t)); t += dur(p)
    segs.append((name, t0, t + gap)); t += gap

line(1, 'hook')
line(2, 'videogame')
line(3, 'largou')
line(4, 'oficina')
line(5, 'truco', pre=f'{VOX}/firmino/truco.ogg')
line(6, 'bebado')
line(7, 'caramelo')
line(8, 'fofoca', pre=f'{VOX}/cotinha/maior.ogg')
line(9, 'pensao')
line(10, 'conquista')
line(11, 'fim', gap=1.6)
TOTAL = t
S = {n: (a, b) for n, a, b in segs}
sfx = [('meme_boom', 0.0), ('meme_apito', S['largou'][0] + 1.2), ('meme_scratch', S['oficina'][1] - 1.0),
       ('soco_mesa', S['truco'][0] + 0.9), ('meme_bonk', S['bebado'][0] + 1.4), ('meme_boing', S['caramelo'][0] + 1.6),
       ('ooh', S['fofoca'][1] - 1.2), ('meme_trombone', S['pensao'][0] + 0.6), ('meme_tada', S['conquista'][0] + 1.4),
       ('meme_boom', S['fim'][0])]
print('total', round(TOTAL, 2), [(n, round(a, 2)) for n, a, b in segs])

# conquista no estilo do jogo (placa de madeira + borda dourada)
FR = Image.open('/home/claude/repo/game/assets/ui/frames/panel_gold.png').convert('RGBA')
def nine(w, h, m=12, scale=4):
    src = FR; W0, H0 = src.size
    out = Image.new('RGBA', (w, h))
    sm = m * scale
    big = src.resize((W0 * scale, H0 * scale), Image.NEAREST)
    BW, BH = big.size
    for (sx0, sx1, dx0, dx1) in [(0, sm, 0, sm), (sm, BW - sm, sm, w - sm), (BW - sm, BW, w - sm, w)]:
        for (sy0, sy1, dy0, dy1) in [(0, sm, 0, sm), (sm, BH - sm, sm, h - sm), (BH - sm, BH, h - sm, h)]:
            piece = big.crop((sx0, sy0, sx1, sy1)).resize((max(1, dx1 - dx0), max(1, dy1 - dy0)), Image.NEAREST)
            out.paste(piece, (dx0, dy0))
    return out
ach = nine(940, 300)
d = ImageDraw.Draw(ach)
d.text((60, 40), 'CONQUISTA DESBLOQUEADA!', font=BANG_S, fill=(255, 206, 64), stroke_width=4, stroke_fill=(30, 14, 8))
d.text((60, 120), 'Ganhou do carioca no caô', font=BANG_S, fill=(255, 255, 255), stroke_width=4, stroke_fill=(30, 14, 8))
d.text((60, 200), '+10 MALANDRAGEM   +15 CORAGEM', font=BANG_S, fill=(126, 214, 98), stroke_width=4, stroke_fill=(30, 14, 8))
cot = Image.open('/home/claude/repo/game/assets/portraits/cotinha.png').convert('RGBA').resize((420, 420), Image.LANCZOS)
nel = Image.open('/home/claude/repo/game/assets/portraits/nelsinho.png').convert('RGBA').resize((300, 300), Image.LANCZOS)

def framing(canvas, fg, bg, top, bottom, t0, t, shake=(0, 0)):
    canvas.paste(bg, (0, 0))
    d = ImageDraw.Draw(canvas)
    d.rectangle([shake[0] - 10, CY - 10 + shake[1], W + 10 + shake[0], CY + CH + 10 + shake[1]], fill=(236, 214, 176))
    canvas.paste(fg, (shake[0], CY + shake[1]))
    if top is not None:
        k = min(1.0, (t - t0) / 0.18)
        tp = scaled(top, 0.6 + 0.4 * k) if k < 1 else top
        canvas.paste(tp, ((W - tp.width) // 2, 330 - tp.height // 2), tp)
    if bottom is not None:
        canvas.paste(bottom, ((W - bottom.width) // 2, CY + CH + 110), bottom)
    sm = scaled(logo, 0.6)
    canvas.paste(sm, (W - sm.width - 30, H - sm.height - 60), sm)

def frame2(t):
    name, t0, t1 = next(s for s in segs if s[1] <= t < s[2]) if t < TOTAL else segs[-1]
    canvas = Image.new('RGB', (W, H), (28, 21, 18))
    u = (t - t0) / max(0.01, (t1 - t0))
    shake = (random.randint(-12, 12), random.randint(-8, 8)) if (t - t0) < 0.25 and name in ['hook', 'largou', 'bebado', 'pensao', 'conquista'] else (0, 0)
    if name in ('hook', 'fim'):
        fg, bg = scene(keyart, 'key'); canvas.paste(bg, (0, 0))
        z = 1.0 + 0.07 * u
        f2 = scaled(fg, z); canvas.paste(f2, ((W - f2.width) // 2, CY + (CH - f2.height) // 2))
        lk = min(1.0, (t - t0) / 0.3) * (1.0 + 0.06 * math.sin((t - t0) * 6))
        lg = scaled(logo, 2.1 * lk)
        canvas.paste(lg, ((W - lg.width) // 2 + shake[0], 120 + shake[1]), lg)
        if name == 'hook' and t - t0 > 1.4 or name == 'fim':
            sl = scaled(slogan, 1.35); canvas.paste(sl, ((W - sl.width) // 2, CY + CH + 80), sl)
        if name == 'fim':
            if u > 0.35:
                c2 = cap('A PRÓXIMA RODADA É POR MINHA CONTA!', font=BANG_S, color=(255, 255, 255), tilt=-2)
                canvas.paste(c2, ((W - c2.width) // 2, CY + CH + 330), c2)
            if u > 0.62:
                c3 = cap('...MENTIRA, É FIADO.', font=BANG_S, tilt=5)
                canvas.paste(c3, ((W - c3.width) // 2, CY + CH + 450), c3)
        return canvas
    top = bottom = None
    if name == 'videogame':
        if u < 0.55:
            im, key = cap_frame('title', t, t0)
            im = ImageEnhance.Color(im).enhance(0.25)
            fg, bg = scene(im, key + 'old'); fg = fg.copy(); dd = ImageDraw.Draw(fg)
            for y in range(0, CH, 6): dd.line([(0, y), (CW, y)], fill=(0, 0, 0), width=2)
            top = cap('VOCÊ JOGAVA VIDEOGAME?', color=(255, 255, 255))
            if u > 0.33: bottom = cap('...CRESCEU!', font=BANG_S, tilt=4)
        else:
            im, key = cap_frame('bike', t, t0 + (t1 - t0) * 0.55)
            fg, bg = scene(im, key)
            top = cap('AGORA O JOGO É A VIDA REAL!')
    elif name == 'largou':
        im, key = anim_frame('largou', t, t0, fps=9); fg, bg = scene(im, key)
        top = cap('A MULHER TE LARGOU...', color=(255, 255, 255))
        if u > 0.45: bottom = cap('...E FICOU SÓ A BICICLETA!', font=BANG_S, tilt=3)
    elif name == 'oficina':
        im, key = anim_frame('junta', t, t0); fg, bg = scene(im, key)
        top = cap('O MECÂNICO NÃO ENTREGA O CARRO!', color=(255, 255, 255))
        if u > 0.5: bottom = cap('"SEMANA QUE VEM, CHEFE"', font=BANG_S, tilt=3)
    elif name == 'truco':
        im, key = anim_frame('truco', t, t0, fps=10); fg, bg = scene(im, key)
        top = cap('TRUCO, MININO!', color=(255, 255, 255))
        bottom = cap('VALENDO A SAIDEIRA', font=BANG_S, tilt=3)
    elif name == 'bebado':
        im, key = anim_frame('vassoura', t, t0, fps=11); fg, bg = scene(im, key)
        top = cap('BOTA O BÊBADO CHATO PRA FORA!', color=(255, 255, 255))
        bottom = cap('NA VASSOURADA', font=BANG_S, tilt=4)
    elif name == 'caramelo':
        im, key = cap_frame('espa', t, t0 - 1.0, fps=5); fg, bg = scene(im, key)
        top = cap('SOLTA O CARAMELO!', color=(255, 255, 255))
        bottom = cap('ROUBE OS ESPETINHOS DO SEVERINO', font=BANG_S, tilt=3)
    elif name == 'fofoca':
        im, key = cap_frame('cot', t, t0); fg, bg = scene(im, key)
        top = cap('CÊ NÃO SABE DA MAIOR!', color=(255, 255, 255))
        framing(canvas, fg, bg, top, None, t0, t, shake)
        canvas.paste(cot, (W - cot.width - 20, CY + CH - 60), cot)
        c2 = cap('FOFOCA DO BAIRRO', font=BANG_S, tilt=-3)
        canvas.paste(c2, (60, CY + CH + 150), c2)
        return canvas
    elif name == 'pensao':
        if u < 0.6: im, key = anim_frame('pensao', t, t0, fps=9)
        else: im, key = cap_frame('pen', t, t0)
        fg, bg = scene(im, key)
        top = cap('SARGENTO DA PENSÃO NO BAR?', color=(255, 255, 255))
        if u > 0.45: bottom = cap('O BAR INTEIRO TE ESCONDE!', tilt=4)
    elif name == 'conquista':
        im, key = cap_frame('escolha', t, t0); fg, bg = scene(im, key)
        top = cap('CADA MALANDRAGEM VALE PONTO!')
        framing(canvas, fg, bg, top, None, t0, t, shake)
        canvas.paste(nel, (40, CY + CH - 130), nel)
        if t - t0 > 1.3:
            k = min(1.0, (t - t0 - 1.3) / 0.2)
            a2 = scaled(ach, 0.5 + 0.5 * k) if k < 1 else ach
            canvas.paste(a2, ((W - a2.width) // 2, CY + CH + 210), a2)
        return canvas
    framing(canvas, fg, bg, top, bottom, t0, t, shake)
    return canvas

random.seed(11)
n = int(TOTAL * FPS)
for i in range(n):
    frame2(i / FPS).save(f'{OUT2}/{i:05d}.jpg', quality=88)

# áudio
inputs = []; flt = []; mix = []
for k, (p, st) in enumerate(audio):
    inputs += ['-i', p]; ms = int(st * 1000)
    flt.append(f'[{k}:a]aresample=44100,aformat=channel_layouts=stereo,adelay={ms}|{ms},volume=1.5[v{k}]'); mix.append(f'[v{k}]')
base = len(audio)
inputs += ['-i', '/home/claude/assets_raw/music3/forro.mp3']
flt.append(f'[{base}:a]aloop=loop=1:size=2e9,atrim=0:{TOTAL:.2f},volume=0.22,afade=t=out:st={TOTAL - 2.5:.2f}:d=2.5[mus]')
for j, (nm, st) in enumerate(sfx):
    inputs += ['-i', f'{SFX}/{nm}.ogg']; ms = int(st * 1000)
    flt.append(f'[{base + 1 + j}:a]aresample=44100,aformat=channel_layouts=stereo,adelay={ms}|{ms},volume=0.75[s{j}]'); mix.append(f'[s{j}]')
voz = ''.join(mix[:len(audio)])
flt.append(f'{voz}amix=inputs={len(audio)}:normalize=0[voz]')
flt.append('[voz]asplit=2[vz1][vz2]')
flt.append('[mus][vz1]sidechaincompress=threshold=0.04:ratio=6:attack=20:release=350[md]')
flt.append('[md][vz2]' + ''.join(mix[len(audio):]) + f'amix=inputs={2 + len(sfx)}:normalize=0,alimiter=limit=0.95[a]')
cmd = ['ffmpeg', '-v', 'error', '-y', '-framerate', str(FPS), '-i', f'{OUT2}/%05d.jpg'] + inputs + \
      ['-filter_complex', ';'.join(f.replace(f'[{k}:a]', f'[{k + 1}:a]') if False else f for f in flt)]
# o vídeo é a entrada 0: desloca os índices de áudio em +1
flt2 = []
import re
for f in flt:
    flt2.append(re.sub(r'\[(\d+):a\]', lambda m: f'[{int(m.group(1)) + 1}:a]', f))
cmd = ['ffmpeg', '-v', 'error', '-y', '-framerate', str(FPS), '-i', f'{OUT2}/%05d.jpg'] + inputs + \
      ['-filter_complex', ';'.join(flt2), '-map', '0:v', '-map', '[a]', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20',
       '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '160k', '-t', f'{TOTAL:.2f}', '-movflags', '+faststart', f'{T}/trailer2.mp4']
r = subprocess.run(cmd, capture_output=True, text=True)
print('ffmpeg', r.returncode, r.stderr[-800:])
