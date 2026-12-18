# Trailer v3 (vertical 1080x1920): narrador só na abertura e no fim; no meio, os personagens falando por cima das cenas.
import os, glob, subprocess, random, math, re
from trailer_common import *
from PIL import Image, ImageDraw, ImageFont

OUT3 = f'{T}/frames3'
os.makedirs(OUT3, exist_ok=True)
for f in glob.glob(f'{OUT3}/*.jpg'): os.remove(f)
V = f'{T}/v3'
SFX = '/home/claude/repo/game/assets/audio/sfx'
P = '/home/claude/repo/game/assets/portraits'
LIL = ImageFont.truetype('/home/claude/repo/game/assets/fonts/LilitaOne-Regular.ttf', 54)
LIL_N = ImageFont.truetype('/home/claude/repo/game/assets/fonts/LilitaOne-Regular.ttf', 44)

def dur(p):
    return float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', p], capture_output=True, text=True).stdout)

NOME = {'adilson': 'ADILSON', 'tonhao': 'TONHÃO', 'firmino': 'SEU FIRMINO', 'cotinha': 'DONA COTINHA', 'genivaldo': 'GENIVALDO',
        'nelsinho': 'NELSINHO CAÔ', 'severino': 'SEU SEVERINO', 'gumercindo': 'GUMERCINDO', 'osvaldo': 'SEU OSVALDO'}

# Cada bloco: cena, título de cima e falas (arquivo, quem, legenda). Falas tocam em sequência.
BLOCOS = [
    ('hook', None, [('bira1', None, None)]),
    ('vidareal', 'AGORA O JOGO É A VIDA REAL!', [('bira2', None, None)]),
    ('largou', 'A MULHER TE LARGOU', [('adi1', 'adilson', 'Ela levou a casa, a televisão e o cachorro... me deixou a bicicleta.')]),
    ('oficina0', 'O MECÂNICO DO BAIRRO', [('adi2', 'adilson', 'Tonhão! Seis meses! Cadê meu carro?!')]),
    ('oficina', 'O MECÂNICO DO BAIRRO', [
                                        ('ton1', 'tonhao', 'Tá quase pronto, meu rei... só falta a peça chegar.'),
                                        ('ton2', 'tonhao', 'Semana que vem. Sem falta, meu rei.')]),
    ('truco', 'TRUCO VALENDO A SAIDEIRA', [('fir1', 'firmino', 'TRUCO, minino! Vale a saideira!'),
                                           ('adi3', 'adilson', 'SEIS!'),
                                           ('fir2', 'firmino', 'Uai... senta aí e aprende, sô.')]),
    ('caramelo', 'O CARAMELO ATACA', [('sev1', 'severino', 'Oxente! Cadê o espetinho que tava aqui, visse?!')]),
    ('bebado', 'O BÊBADO DO BAR', [('gen1', 'genivaldo', 'Ô Osvaldo... cê me ama?'), ('osv1', 'osvaldo', 'Vai pra rua, que eu tô com a vassoura!')]),
    ('fofoca', 'A FOFOQUEIRA DA RUA', [('cot1', 'cotinha', 'Psiu! Cê não sabe da maior...'),
                                       ('cot2', 'cotinha', 'O Adilson tá devendo a pensão!')]),
    ('pensao', 'O SARGENTO DA PENSÃO!', [('adi4', 'adilson', 'Me esconde! O sargento tá vindo com o mandado da pensão!'),
                                        ('fir3', 'firmino', 'Entra no meio da roda de truco, sô, que eu tampo ocê com o boné.'),
                                        ]),
    ('fofoca2', 'A FOFOQUEIRA DA RUA', [('cot3', 'cotinha', 'Ó, eu não falei nada, hein?')]),
    ('conquista', 'PASSE A PERNA NO CARIOCA', [('nel1', 'nelsinho', 'Qual foi, mermão? Tô com um rolo bom aqui, ó...'),
                                               ('nel2', 'nelsinho', 'Tu me passou a perna, rapaz?!')]),
    ('novela', None, [('gum1', 'gumercindo', 'Bah, tchê! Isso aqui é melhor que novela!')]),
    ('fim', None, [('l11', None, None)]),
]

def arq(k):
    return f'{T}/n3f/l11.wav' if k == 'l11' else f'{V}/{k}.ogg'

audio, segs, falas = [], [], []
t = 0.0
for nome, titulo, fs in BLOCOS:
    t0 = t
    for k, quem, txt in fs:
        d = dur(arq(k))
        audio.append((arq(k), t))
        if quem: falas.append((t, t + d + 0.25, quem, txt, nome))
        t += d + 0.22
    t += 0.15 if nome != 'fim' else 1.4
    segs.append((nome, t0, t, titulo))
TOTAL = t
S = {n: (a, b) for n, a, b, _ in segs}

def at(nome, k):  # início de uma fala dentro do bloco
    return next(a for a, b, q, x, n in falas if n == nome and q and x and x == dict(((kk, tt) for kk, qq, tt in next(f for f in BLOCOS if f[0] == nome)[2]))[k])

sfx = [('meme_boom', 0.0), ('meme_apito', S['largou'][1] - 1.4), ('meme_scratch', S['oficina'][1] - 2.0),
       ('soco_mesa', S['truco'][0] + 0.2), ('meme_boing', S['caramelo'][0] + 0.1), ('meme_bonk', S['bebado'][1] - 0.6),
       ('meme_trombone', S['pensao'][0] + 0.1), ('meme_grilo', S['pensao'][1] - 1.5), ('meme_tada', S['conquista'][0] + 2.0),
       ('meme_boom', S['fim'][0])]
print('total', round(TOTAL, 2), [(n, round(a, 2)) for n, a, b, _ in segs])

# --- peças visuais
FR = Image.open('/home/claude/repo/game/assets/ui/frames/panel.png').convert('RGBA')
FG = Image.open('/home/claude/repo/game/assets/ui/frames/panel_gold.png').convert('RGBA')
TAG = Image.open('/home/claude/repo/game/assets/ui/frames/tag_gold.png').convert('RGBA')
def nine(src, w, h, m=12, scale=4):
    W0, H0 = src.size; out = Image.new('RGBA', (w, h)); sm = m * scale
    big = src.resize((W0 * scale, H0 * scale), Image.NEAREST); BW, BH = big.size
    for (sx0, sx1, dx0, dx1) in [(0, sm, 0, sm), (sm, BW - sm, sm, w - sm), (BW - sm, BW, w - sm, w)]:
        for (sy0, sy1, dy0, dy1) in [(0, sm, 0, sm), (sm, BH - sm, sm, h - sm), (BH - sm, BH, h - sm, h)]:
            out.paste(big.crop((sx0, sy0, sx1, sy1)).resize((max(1, dx1 - dx0), max(1, dy1 - dy0)), Image.NEAREST), (dx0, dy0))
    return out

def wrap(txt, font, maxw):
    d = ImageDraw.Draw(Image.new('RGB', (4, 4))); out, cur = [], ''
    for w in txt.split():
        tst = (cur + ' ' + w).strip()
        if d.textlength(tst, font=font) > maxw and cur: out.append(cur); cur = w
        else: cur = tst
    out.append(cur); return out

PORT = {}
def portrait(q):
    if q not in PORT:
        im = Image.open(f'{P}/{q}.png').convert('RGBA').resize((250, 250), Image.LANCZOS)
        fr = nine(FG, 280, 280, m=10, scale=3); fr.paste(im, (15, 15), im); PORT[q] = fr
    return PORT[q]

BOX = {}
def fala_box(q, txt):  # caixa de diálogo no estilo do jogo: retrato + placa com nome + texto
    k = (q, txt)
    if k in BOX: return BOX[k]
    lines = wrap(txt, LIL, 640)
    h = max(330, 120 + 66 * len(lines))
    box = Image.new('RGBA', (1040, h + 40), (0, 0, 0, 0))
    pn = nine(FR, 1040, h, m=12, scale=4); box.paste(pn, (0, 40), pn)
    pr = portrait(q); box.paste(pr, (24, 40 + (h - 280) // 2), pr)
    d = ImageDraw.Draw(box)
    nm = NOME[q]; tw = int(d.textlength(nm, font=LIL_N)) + 60
    tg = nine(TAG, tw, 76, m=7, scale=4); box.paste(tg, (330, 4), tg)
    d.text((360, 14), nm, font=LIL_N, fill=(255, 214, 70), stroke_width=4, stroke_fill=(40, 18, 8))
    y = 40 + (h - 66 * len(lines)) // 2 + 10
    for ln in lines:
        d.text((340, y), ln, font=LIL, fill=(255, 248, 232), stroke_width=4, stroke_fill=(30, 14, 8)); y += 66
    BOX[k] = box
    return box

ach = nine(FG, 940, 300)
d = ImageDraw.Draw(ach)
d.text((60, 40), 'CONQUISTA DESBLOQUEADA!', font=BANG_S, fill=(255, 206, 64), stroke_width=4, stroke_fill=(30, 14, 8))
d.text((60, 120), 'Ganhou do carioca no caô', font=BANG_S, fill=(255, 255, 255), stroke_width=4, stroke_fill=(30, 14, 8))
d.text((60, 200), '+10 MALANDRAGEM', font=BANG_S, fill=(126, 214, 98), stroke_width=4, stroke_fill=(30, 14, 8))
nao = cap('NÃO.', tilt=6)

STILL = {n: Image.open(f'{T}/src2/{n}.png').convert('RGB') for n in ['nelsinho', 'gumercindo', 'osvaldo_gen']}
_sc = {}
def still(n, u):  # leve zoom (passo de 2%) para a imagem parada ganhar vida
    z = round((1.0 + 0.08 * min(1.0, max(0.0, u))) * 50) / 50
    k = (n, z)
    if k not in _sc:
        im = STILL[n]; w, h = im.size; cw, ch = int(w / z), int(h / z)
        _sc[k] = im.crop(((w - cw) // 2, (h - ch) // 2, (w - cw) // 2 + cw, (h - ch) // 2 + ch))
    return _sc[k], f's{n}{z}'

def visual(nome, t, t0, t1):
    u = (t - t0) / max(0.01, t1 - t0)
    if nome == 'oficina': return anim_frame('junta', t, t0)
    if nome == 'oficina0': return cap_frame('escolha', t, t0)
    if nome == 'fofoca2': return cap_frame('cot', t, t0 + 3)
    if nome == 'bebado': return still('osvaldo_gen', u)
    if nome == 'conquista': return still('nelsinho', u)
    if nome == 'novela': return still('gumercindo', u)
    if nome == 'largou': return anim_frame('largou', t, t0, fps=8)
    if nome == 'truco': return anim_frame('truco', t, t0, fps=10)
    if nome == 'caramelo': return cap_frame('espa', t, t0 - 1.0, fps=5)
    if nome == 'bebado': return anim_frame('vassoura', t, t0, fps=11)
    if nome == 'fofoca': return cap_frame('cot', t, t0)
    if nome == 'pensao': return anim_frame('pensao', t, t0, fps=9)
    if nome == 'conquista': return cap_frame('escolha', t, t0)
    if nome == 'novela': return cap_frame('fuga', t, t0)
    if nome == 'vidareal': return cap_frame('bike', t, t0)
    return keyart, 'key'

def frame3(t):
    nome, t0, t1, titulo = next((s for s in segs if s[1] <= t < s[2]), segs[-1])
    canvas = Image.new('RGB', (W, H), (28, 21, 18))
    u = (t - t0) / max(0.01, t1 - t0)
    if nome in ('hook', 'fim'):
        fg, bg = scene(keyart, 'key'); canvas.paste(bg, (0, 0))
        f2 = scaled(fg, 1.0 + 0.07 * u); canvas.paste(f2, ((W - f2.width) // 2, CY + (CH - f2.height) // 2))
        lk = min(1.0, (t - t0) / 0.3) * (1.0 + 0.06 * math.sin((t - t0) * 6))
        sh = (random.randint(-12, 12), random.randint(-8, 8)) if t - t0 < 0.25 else (0, 0)
        lg = scaled(logo, 2.1 * max(0.05, lk)); canvas.paste(lg, ((W - lg.width) // 2 + sh[0], 120 + sh[1]), lg)
        sl = scaled(slogan, 1.35); canvas.paste(sl, ((W - sl.width) // 2, CY + CH + 80), sl)
        if nome == 'fim':
            if u > 0.35:
                c2 = cap('A PRÓXIMA RODADA É POR MINHA CONTA!', font=BANG_S, color=(255, 255, 255), tilt=-2)
                canvas.paste(c2, ((W - c2.width) // 2, CY + CH + 330), c2)
            if u > 0.62:
                c3 = cap('...MENTIRA, É FIADO.', font=BANG_S, tilt=5); canvas.paste(c3, ((W - c3.width) // 2, CY + CH + 450), c3)
        return canvas
    im, key = visual(nome, t, t0, t1)
    fg, bg = scene(im, key)
    canvas.paste(bg, (0, 0))
    sh = (random.randint(-10, 10), random.randint(-6, 6)) if t - t0 < 0.22 else (0, 0)
    dd = ImageDraw.Draw(canvas)
    dd.rectangle([sh[0] - 10, CY - 10 + sh[1], W + 10 + sh[0], CY + CH + 10 + sh[1]], fill=(236, 214, 176))
    canvas.paste(fg, (sh[0], CY + sh[1]))
    if titulo:
        k = min(1.0, (t - t0) / 0.18)
        tp = cap(titulo, color=(255, 255, 255) if nome != 'vidareal' else (255, 206, 64))
        tp = scaled(tp, 0.6 + 0.4 * k) if k < 1 else tp
        canvas.paste(tp, ((W - tp.width) // 2, 330 - tp.height // 2), tp)
    # fala atual (caixa de diálogo do jogo)
    f = next((x for x in falas if x[0] <= t < x[1] and x[4] == nome), None)
    if f:
        bx = fala_box(f[2], f[3]); k = min(1.0, (t - f[0]) / 0.12)
        b2 = scaled(bx, 0.85 + 0.15 * k) if k < 1 else bx
        canvas.paste(b2, ((W - b2.width) // 2, CY + CH + 60), b2)
    if nome == 'conquista' and t > next(x for x in falas if x[3].startswith('Tu me')) [0] - 1.6 and t < next(x for x in falas if x[3].startswith('Tu me'))[0]:
        canvas.paste(ach, ((W - ach.width) // 2, CY + CH + 90), ach)
    sm = scaled(logo, 0.6); canvas.paste(sm, (W - sm.width - 30, H - sm.height - 50), sm)
    return canvas

random.seed(7)
for i in range(int(TOTAL * FPS)):
    frame3(i / FPS).save(f'{OUT3}/{i:05d}.jpg', quality=88)

inputs, flt, mix = [], [], []
for k, (p, st) in enumerate(audio):
    inputs += ['-i', p]; ms = int(st * 1000)
    flt.append(f'[{k + 1}:a]aresample=44100,aformat=channel_layouts=stereo,adelay={ms}|{ms},volume=1.5[v{k}]'); mix.append(f'[v{k}]')
b = len(audio)
inputs += ['-i', '/home/claude/assets_raw/music3/forro.mp3']
flt.append(f'[{b + 1}:a]aloop=loop=1:size=2e9,atrim=0:{TOTAL:.2f},volume=0.2,afade=t=out:st={TOTAL - 2.5:.2f}:d=2.5[mus]')
for j, (nm, st) in enumerate(sfx):
    inputs += ['-i', f'{SFX}/{nm}.ogg']; ms = int(st * 1000)
    flt.append(f'[{b + 2 + j}:a]aresample=44100,aformat=channel_layouts=stereo,adelay={ms}|{ms},volume=0.7[s{j}]'); mix.append(f'[s{j}]')
flt.append(''.join(mix[:b]) + f'amix=inputs={b}:normalize=0[voz]')
flt.append('[voz]asplit=2[vz1][vz2]')
flt.append('[mus][vz1]sidechaincompress=threshold=0.04:ratio=6:attack=20:release=350[md]')
flt.append('[md][vz2]' + ''.join(mix[b:]) + f'amix=inputs={2 + len(sfx)}:normalize=0,alimiter=limit=0.95[a]')
cmd = ['ffmpeg', '-v', 'error', '-y', '-framerate', str(FPS), '-i', f'{OUT3}/%05d.jpg'] + inputs + \
      ['-filter_complex', ';'.join(flt), '-map', '0:v', '-map', '[a]', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20',
       '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '160k', '-t', f'{TOTAL:.2f}', '-movflags', '+faststart', f'{T}/trailer3.mp4']
r = subprocess.run(cmd, capture_output=True, text=True)
print('ffmpeg', r.returncode, r.stderr[-800:])
