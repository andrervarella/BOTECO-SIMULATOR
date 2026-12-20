# Comercial v7 (vertical 1080x1920): só gameplay com as vozes do jogo. Abre com a marca, fofoqueira, história rapidinha, truco, mecânico, pedreiro, prefeito, mete o louco, carro do ovo, minigames.
import os, glob, subprocess, random, math
from trailer_common import *
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance

OUT4 = f'{T}/frames7'
os.makedirs(OUT4, exist_ok=True)
for f in glob.glob(f'{OUT4}/*.jpg'): os.remove(f)
V = f'{T}/v5/t'
V0 = f'{T}/v4'
SFX = '/home/claude/repo/game/assets/audio/sfx'
P = '/home/claude/repo/game/assets/portraits'
LIL = ImageFont.truetype('/home/claude/repo/game/assets/fonts/LilitaOne-Regular.ttf', 54)
LIL_N = ImageFont.truetype('/home/claude/repo/game/assets/fonts/LilitaOne-Regular.ttf', 44)
PRESS = ImageFont.truetype('/home/claude/dl/Bangers-Regular.ttf', 96)

def dur(p):
    return float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', p], capture_output=True, text=True).stdout)

# --- peças visuais (mesmo acabamento das caixas de diálogo do jogo)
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
def portrait(q, size=250):
    k = (q, size)
    if k not in PORT:
        if q == 'ovo': im = Image.open('/home/claude/repo/game/assets/ui/cenas/ovo_cobranca.png').convert('RGBA').crop((250, 60, 470, 280)).resize((size, size), Image.NEAREST)
        else: im = Image.open(f'{P}/{q}.png').convert('RGBA').resize((size, size), Image.NEAREST if size % 256 == 0 else Image.LANCZOS)
        fr = nine(FG, size + 30, size + 30, m=10, scale=3); fr.paste(im, (15, 15), im); PORT[k] = fr
    return PORT[k]

BOX = {}
def fala_box(q, txt):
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

NARR = {}
def narr_box(txt):  # legenda do narrador: texto branco grande, sem retrato
    if txt in NARR: return NARR[txt]
    lines = wrap(txt.upper(), BANG_S, 960)
    im = Image.new('RGBA', (W, 100 * len(lines) + 40), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    y = 10
    for ln in lines:
        tw = d.textlength(ln, font=BANG_S)
        d.text(((W - tw) / 2, y), ln, font=BANG_S, fill=(255, 255, 255), stroke_width=7, stroke_fill=(30, 14, 8)); y += 100
    NARR[txt] = im
    return im

def card(lines_cols, w=940):
    h = 80 + 84 * len(lines_cols)
    im = nine(FG, w, h); d = ImageDraw.Draw(im); y = 40
    for txt, col in lines_cols:
        d.text((60, y), txt, font=BANG_S, fill=col, stroke_width=4, stroke_fill=(30, 14, 8)); y += 84
    return im


VOX = '/home/claude/repo/game/assets/audio/vox'; V7 = f'{T}/v7'; V5 = f'{T}/v5/t'
NAMES = ['title', 'cot', 'bike', 'truco', 'conserto', 'tijolo', 'prefeito', 'loucogen', 'louconel', 'sinuca', 'danca', 'goleiro', 'penalti', 'fuga', 'espa']
C2 = {n: seq(f'{T}/cap/{n}') for n in NAMES}
# a janela da Cotinha em close (corta a caixa de fala do jogo, que mostra outra frase)
C2['cot'] = [im.crop((262, 84, 703, 332)).resize((960, 540), Image.NEAREST) for im in C2['cot']]
C2['espa'] = C2['espa'][20:]
def cap2(name, t, t0, fps=5, loop=False):
    fr = C2[name]; i = int(max(0.0, t - t0) * fps)
    i = i % len(fr) if loop else min(i, len(fr) - 1)
    return fr[i], f'k{name}{i}'

NOME = {'cotinha': 'DONA COTINHA', 'firmino': 'SEU FIRMINO', 'tonhao': 'TONHÃO', 'vardeci': 'VARDECI', 'prefeito': 'PREFEITO ZÉ PROMESSA', 'genivaldo': 'GENIVALDO', 'ovo': 'CARRO DO OVO'}
def corta_pausa(src, dst, de, ate):
    r = subprocess.run(['ffmpeg', '-i', src, '-af', 'silencedetect=noise=-32dB:d=0.2', '-f', 'null', '-'], capture_output=True, text=True).stderr
    ini = [float(x.split('silence_start: ')[1].split()[0]) for x in r.split('\n') if 'silence_start' in x]
    ini = [x for x in ini if de < x < ate]
    fim = (ini[-1] + 0.15) if ini else ate
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', src, '-t', f'{fim:.2f}', '-af', f'afade=t=out:st={fim - 0.08:.2f}:d=0.08', dst]); return fim
print('corte ovo', corta_pausa(f'{VOX}/ovo/cobra.ogg', f'{V7}/ovo_cobra.wav', 8.0, 11.6))
J = '__jogo'   # a fala já aparece na caixa do próprio jogo, sem legenda por cima
BLOCOS = [
    ('abre', None, [(f'{V7}/n_abre.mp3', None, None)]),
    ('cot', 'A FOFOQUEIRA DA JANELA', [(f'{V5}/cot_psiu.wav', 'cotinha', 'Psiu! Sabe da maior? O Vardeci tá fazendo a obra deitado na rede!')]),
    ('hist', 'ESSE É O ADILSON', [(f'{V7}/n_hist.mp3', None, None)]),
    ('truco', 'PEÇA SEIS NO TRUCO', [(f'{V7}/fir_seis.mp3', 'firmino', 'Seis, rato! Seis, ladrão! Eu vi tua mão tremer, sô!')]),
    ('mec', 'O MECÂNICO QUE NUNCA ENTREGA', [(f'{V5}/ton_pronto.wav', 'tonhao', 'Tá pronto, meu rei! Só falta o motor, a porta e as roda, véi.')]),
    ('obra', 'O PEDREIRO E A DESCULPA DO DIA', [(f'{VOX}/vardeci/desc5.ogg', 'vardeci', 'O caminhão de areia atolô. Atolô na areia, patrão. Ironia do destino.')]),
    ('pol', 'COBRE O PREFEITO ZÉ PROMESSA', [(f'{VOX}/prefeito/p2.ogg', 'prefeito', 'Na minha gestão, a obra não para! Porque pra parar, mano, ela precisava ter começado.')]),
    ('louco', 'METE O LOUCO', [(f'{VOX}/genivaldo/lc_no.ogg', 'genivaldo', 'Ladrão de cana! Osvaldo, bota na conta dele! A de hoje e a de dois mil e dezenove!')]),
    ('ovo', 'COBRE O FIADO PELO CARRO DO OVO', [(f'{V7}/ovo_cobra.wav', 'ovo', 'Atenção, bairro! Recado do Bar do Osvaldo: o Nelsinho Caô tá devendo desde a Copa! Paga o homem, Nelsinho! Quem deve no fiado não come ovo!')]),
    ('mini', None, []),
    ('fim', None, [(f'{V7}/n_fim.mp3', None, None)]),
]
EXTRA = {'abre': 0.1, 'cot': 0.6, 'hist': 0.3, 'truco': 0.9, 'mec': 0.8, 'obra': 0.7, 'pol': 0.6, 'louco': 0.6, 'ovo': 0.4, 'mini': 7.0}
audio, segs, falas = [], [], []
t = 0.0
for nome, titulo, fs in BLOCOS:
    t0 = t
    for k, quem, txt in fs:
        d = dur(k); audio.append((k, t))
        if txt: falas.append((t, t + d + 0.3, quem, txt, nome))
        t += d + 0.14
    t += EXTRA.get(nome, 0.06)
    if nome == 'fim': t += 1.8
    segs.append((nome, t0, t, titulo))
TOTAL = t
S = {n: (a, b) for n, a, b, _ in segs}
print('total', round(TOTAL, 2), [(n, round(a, 2)) for n, a, b, _ in segs])
h0 = S['hist'][0]
PERDAS = [(1.76, 'LARGOU DA MULHER', (255, 206, 64)), (3.36, 'SEM CASA', (240, 90, 70)), (4.32, 'SEM GELADEIRA', (240, 90, 70)), (5.36, 'SEM CACHORRO', (240, 90, 70)), (9.28, 'RECOMEÇO: NO BOTECO!', (126, 214, 98))]
sfx = [('meme_boom', 0.0), ('porta', S['cot'][0]), ('ooh', S['cot'][1] - 0.7)] + [('meme_bonk', h0 + a) for a, _, _ in PERDAS[:4]] + [('levelup', h0 + 9.3)] + \
      [('carta', S['truco'][0]), ('plateia1', S['truco'][1] - 1.0), ('motor_falha', S['mec'][0]), ('meme_trombone', S['mec'][1] - 1.0),
       ('tombo', S['obra'][0] + 0.3), ('meme_grilo', S['obra'][1] - 1.0), ('meme_scratch', S['pol'][0]), ('risada', S['pol'][1] - 0.9),
       ('meme_boing', S['louco'][0]), ('fracasso', S['louco'][1] - 0.9), ('meme_boom', S['ovo'][0]), ('plateia1', S['ovo'][1] - 1.2)] + \
      [('tacada', S['mini'][0] + 0.2), ('meme_bonk', S['mini'][0] + 1.4), ('chute_gol', S['mini'][0] + 3.0), ('torcida_gol', S['mini'][0] + 3.3), ('meme_bonk', S['mini'][0] + 4.2),
       ('meme_bonk', S['mini'][0] + 5.6), ('meme_tada', S['mini'][1] - 0.8), ('meme_boom', S['fim'][0])]
MINI = [(0.2, 'sinuca', 'SINUCA VALENDO GRANA'), (0.4, 'danca', 'BAILE FLASHBACK'), (0.6, 'penalti', 'PÊNALTI DE VÁRZEA'), (0.8, 'fuga', 'FUJA DO OFICIAL DA PENSÃO'), (1.0, 'espa', 'VENDA ESPETINHO')]
ABRE = [(0.25, 'bike', ''), (0.5, 'truco', ''), (0.75, 'danca', ''), (1.0, 'espa', '')]
def montage(u, parts):
    for lim, name, tit in parts:
        if u < lim: return name, tit
    return parts[-1][1], parts[-1][2]
_ms = {}
VIS = {'cot': 'cot', 'hist': 'bike', 'truco': 'truco', 'mec': 'conserto', 'obra': 'tijolo', 'pol': 'prefeito', 'louco': 'loucogen', 'ovo': 'louconel'}
def visual(nome, t, t0, t1):
    u = (t - t0) / max(0.01, t1 - t0)
    if nome in ('mini', 'abre', 'fim'):
        name, _ = montage(u, MINI if nome == 'mini' else ABRE)
        if (nome, name) not in _ms: _ms[(nome, name)] = t
        return cap2(name, t, _ms[(nome, name)], fps=8, loop=True)
    return cap2(VIS[nome], t, t0, fps=5, loop=VIS[nome] in ('bike', 'conserto', 'tijolo', 'truco', 'cot'))

def frame7(t):
    nome, t0, t1, titulo = next((s for s in segs if s[1] <= t < s[2]), segs[-1])
    canvas = Image.new('RGB', (W, H), (28, 21, 18))
    u = (t - t0) / max(0.01, t1 - t0)
    im, key = visual(nome, t, t0, t1)
    fg, bg = scene(im, key); canvas.paste(bg, (0, 0))
    sh = (random.randint(-10, 10), random.randint(-6, 6)) if t - t0 < 0.22 else (0, 0)
    dd = ImageDraw.Draw(canvas)
    dd.rectangle([sh[0] - 10, CY - 10 + sh[1], W + 10 + sh[0], CY + CH + 10 + sh[1]], fill=(236, 214, 176))
    canvas.paste(fg, (sh[0], CY + sh[1]))
    if nome in ('abre', 'fim'):   # marca grande em cima do gameplay correndo
        lk = min(1.0, (t - t0) / 0.3) * (1.0 + 0.05 * math.sin((t - t0) * 6))
        lg = scaled(logo, 2.0 * max(0.05, lk)); canvas.paste(lg, ((W - lg.width) // 2 + sh[0], 90 + sh[1]), lg)
        if nome == 'abre':
            if t - t0 > 2.0:
                c3 = cap('PURO SUCO DO BRASIL!', tilt=-3); canvas.paste(c3, ((W - c3.width) // 2, CY + CH + 70), c3)
            if t - t0 > 4.0:
                c4 = cap('O RPG BRASILEIRO', tilt=2, color=(255, 255, 255)); canvas.paste(c4, ((W - c4.width) // 2, CY + CH + 300), c4)
        else:
            sl = scaled(slogan, 1.35); canvas.paste(sl, ((W - sl.width) // 2, CY + CH + 60), sl)
            if t - t0 > 1.6:
                c3 = cap('MARCA O CALOTEIRO DA TURMA!', tilt=-3); c3 = scaled(c3, min(1.0, 1000 / c3.width)); canvas.paste(c3, ((W - c3.width) // 2, CY + CH + 330), c3)
        return canvas
    tt, ts = titulo, t0
    if nome == 'mini':
        name, tt = montage(u, MINI); ts = _ms.get((nome, name), t0)
    if tt:
        k = min(1.0, (t - ts) / 0.18)
        tp = cap(tt, color=(255, 206, 64) if nome in ('mini', 'louco') else (255, 255, 255))
        if tp.width > 1040: tp = scaled(tp, 1040 / tp.width)
        tp = scaled(tp, 0.6 + 0.4 * k) if k < 1 else tp
        canvas.paste(tp, ((W - tp.width) // 2, 330 - tp.height // 2), tp)
    if nome == 'hist':   # a vida dele vai carimbando embaixo, no tempo da narração
        y = CY + CH + 50
        for a, txt, col in PERDAS:
            if t - t0 >= a:
                kk = min(1.0, (t - t0 - a) / 0.15)
                c = cap(txt, color=col, tilt=-3); c = scaled(c, min(0.8, 980 / c.width) * (1.5 - 0.5 * kk))
                canvas.paste(c, ((W - c.width) // 2, y), c)
            y += 118
    f = next((x for x in falas if x[0] <= t < x[1] and x[4] == nome), None)
    alto = False
    if f and f[2] and f[2] != J:
        bx = fala_box(f[2], f[3]); k = min(1.0, (t - f[0]) / 0.12); alto = bx.height > 420
        b2 = scaled(bx, 0.85 + 0.15 * k) if k < 1 else bx
        canvas.paste(b2, ((W - b2.width) // 2, CY + CH + 60), b2)
    if not alto and nome != 'hist':
        sm = scaled(logo, 0.6); canvas.paste(sm, (W - sm.width - 30, H - sm.height - 50), sm)
    return canvas

if __name__ == '__main__':
    import sys
    random.seed(7)
    if len(sys.argv) > 1:
        for x in sys.argv[1:]: frame7(float(x)).save(f'/tmp/c7_{x}.jpg', quality=85)
        sys.exit()
    for i in range(int(TOTAL * FPS)):
        frame7(i / FPS).save(f'{OUT4}/{i:05d}.jpg', quality=88)
    inputs, flt, mix = [], [], []
    for k, (p, st) in enumerate(audio):
        inputs += ['-i', p]; ms = int(st * 1000)
        flt.append(f'[{k + 1}:a]aresample=44100,aformat=channel_layouts=stereo,adelay={ms}|{ms},volume=1.6[v{k}]'); mix.append(f'[v{k}]')
    b = len(audio)
    MUS = '/home/claude/repo/game/assets/audio/music'
    inputs += ['-i', f'{MUS}/pagode.ogg', '-i', f'{MUS}/flashback2.ogg']
    tj = S['mini'][0]
    flt.append(f'[{b + 1}:a]aloop=loop=3:size=2e9,atrim=0:{tj:.2f},volume=0.20,afade=t=out:st={tj - 0.4:.2f}:d=0.4[m1]')
    flt.append(f'[{b + 2}:a]atrim=0:{TOTAL - tj:.2f},volume=0.32,adelay={int(tj * 1000)}|{int(tj * 1000)},afade=t=out:st={TOTAL - 2.0:.2f}:d=2.0[m2]')
    flt.append('[m1][m2]amix=inputs=2:normalize=0[mus]')
    for j, (nm, st) in enumerate(sfx):
        inputs += ['-i', f'{SFX}/{nm}.ogg']; ms = int(max(0, st) * 1000)
        vol = 0.9 if nm.startswith(('plateia', 'torcida', 'risada')) else 0.6
        flt.append(f'[{b + 3 + j}:a]aresample=44100,aformat=channel_layouts=stereo,adelay={ms}|{ms},volume={vol}[s{j}]'); mix.append(f'[s{j}]')
    flt.append(''.join(mix[:b]) + f'amix=inputs={b}:normalize=0[voz]')
    flt.append('[voz]asplit=2[vz1][vz2]')
    flt.append('[mus][vz1]sidechaincompress=threshold=0.04:ratio=6:attack=20:release=350[md]')
    flt.append('[md][vz2]' + ''.join(mix[b:]) + f'amix=inputs={2 + len(sfx)}:normalize=0,alimiter=limit=0.95[a]')
    cmd = ['ffmpeg', '-v', 'error', '-y', '-framerate', str(FPS), '-i', f'{OUT4}/%05d.jpg'] + inputs + \
          ['-filter_complex', ';'.join(flt), '-map', '0:v', '-map', '[a]', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20',
           '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '160k', '-t', f'{TOTAL:.2f}', '-movflags', '+faststart', f'{T}/comercial7.mp4']
    r = subprocess.run(cmd, capture_output=True, text=True)
    print('ffmpeg', r.returncode, r.stderr[-800:])
