# Comercial v6 (vertical 1080x1920): gancho do guincho, história do Adilson rapidinho, carro do ovo, dentadura, várzea, apagão, montagem.
import os, glob, subprocess, random, math
from trailer_common import *
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance

OUT4 = f'{T}/frames6'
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


CEN = '/home/claude/repo/game/assets/ui/cenas'; CAPI = '/home/claude/repo/game/assets/ui/capitulos'
VOX = '/home/claude/repo/game/assets/audio/vox'
def big(p):  # cenas 688x384 ampliadas sem borrar
    im = Image.open(p).convert('RGB'); return im.resize((im.width * 2, im.height * 2), Image.NEAREST)
STILL = {'guincho': big(f'{CAPI}/cap4_guincho.png'), 'largado': big(f'{CAPI}/cap1_largado.png'), 'ovo': big(f'{CEN}/ovo_cobranca.png'),
         'firmino': big(f'{CEN}/louco_firmino.png'), 'campo': big(f'{CEN}/campo_varzea.png'), 'apagao': big(f'{CEN}/apagao_bairro.png'),
         'vaneirao': big(f'{CEN}/vaneirao_tias.png'), 'louco': big(f'{CEN}/louco_genivaldo.png'), 'pagode': big(f'{CEN}/pagode_feijoada.png'),
         'vassoura': big(f'{CEN}/vassoura_sumiu.png')}
_sc = {}
def still(n, u, zmax=0.10):
    z = round((1.0 + zmax * min(1.0, max(0.0, u))) * 50) / 50
    k = (n, z)
    if k not in _sc:
        im = STILL[n]; w, h = im.size; cw, ch = int(w / z), int(h / z)
        _sc[k] = im.crop(((w - cw) // 2, (h - ch) // 2, (w - cw) // 2 + cw, (h - ch) // 2 + ch))
    return _sc[k], f's{n}{z}'
C2 = {n: seq(f'{T}/cap/{n}') for n in ['goleiro', 'penalti', 'truco', 'danca']}
def cap2(name, t, t0, fps=4):
    fr = C2[name]; i = min(int((t - t0) * fps), len(fr) - 1)
    return fr[i], f'k{name}{i}'

NOME = {'adilson': 'ADILSON', 'ovo': 'CARRO DO OVO', 'firmino': 'SEU FIRMINO', 'lourival': 'SEU LOURIVAL', 'padre': 'PADRE QUIRINO'}
V6 = f'{T}/v6'; os.makedirs(V6, exist_ok=True)
# a fala de apresentação do Adilson é cortada na última pausa (fica só a parte da separação)
def corta_pausa(src, dst, antes_de):
    r = subprocess.run(['ffmpeg', '-i', src, '-af', 'silencedetect=noise=-32dB:d=0.22', '-f', 'null', '-'], capture_output=True, text=True).stderr
    ini = [float(x.split('silence_start: ')[1].split()[0]) for x in r.split('\n') if 'silence_start' in x]
    ini = [x for x in ini if 2.0 < x < antes_de]
    fim = (ini[-1] + 0.12) if ini else antes_de
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', src, '-t', f'{fim:.2f}', '-af', f'afade=t=out:st={fim - 0.08:.2f}:d=0.08', dst])
    return fim
print('corte historia', corta_pausa(f'{VOX}/adilson/lascado.ogg', f'{V6}/adi_hist.wav', 8.6))

BLOCOS = [
    ('gancho', 'SEXTA, 7 DA MANHÃ', [(f'{VOX}/adilson/v19_01.ogg', 'adilson', 'Ô moço! Moço do guincho! Esse carro tem dono! O dono sou eu! De cueca, mas sou eu!')]),
    ('logo', None, [(f'{T}/v5/t/n_logo.wav', None, None)]),
    ('hist', 'ESSE É O ADILSON', [(f'{V6}/adi_hist.wav', 'adilson', 'Ai, meu Deus do céu... a mulher ficou com a casa, com a geladeira e até com o cachorro. Tô lascado.')]),
    ('ovo', 'COBRE O CALOTEIRO PELO CARRO DO OVO', [(f'{VOX}/ovo/cobra.ogg', 'ovo', 'Atenção, bairro! Recado do Bar do Osvaldo: o Nelsinho Caô tá devendo desde a Copa! Paga o homem, Nelsinho! Quem deve no fiado não come ovo! E olha o ovo: trinta por dez real!')]),
    ('dent', 'ACHE A DENTADURA DO SEU FIRMINO', [(f'{VOX}/firmino/m_dent.ogg', 'firmino', 'Minino, fumiu minha dentadura, fô! Fem ela eu num grito truco, num como torrefmo e num forrio pra viúva. Acha ela pra mim, uai!')]),
    ('fut', 'JOGUE NA VÁRZEA', [(f'{VOX}/lourival/prelecao.ogg', 'lourival', 'Escuta aqui, bando de perna de pau! Hoje é guerra! Quem não correr, eu boto o Fiado no lugar. E ele corre mais que vocês tudo.')]),
    ('pen', None, []),
    ('apag', 'APAGUE A GUERRA DE SOM', [(f'{VOX}/padre/disj.ogg', 'padre', 'Em nome do Pai, abaixa esse som! ...Não abaixou? Então o Senhor vai aumentar o Dele.')]),
    ('mont', None, []),
    ('fim', None, [(f'{T}/v5/t/n_fim.wav', None, None)]),
]
EXTRA = {'gancho': 0.7, 'hist': 0.5, 'ovo': 0.5, 'dent': 0.5, 'pen': 4.2, 'mont': 7.2, 'apag': 0.4}
audio, segs, falas = [], [], []
t = 0.0
for nome, titulo, fs in BLOCOS:
    t0 = t
    for k, quem, txt in fs:
        d = dur(k); audio.append((k, t))
        if txt: falas.append((t, t + d + 0.2, quem, txt, nome))
        t += d + 0.14
    t += EXTRA.get(nome, 0.06)
    if nome == 'fim': t += 1.6
    segs.append((nome, t0, t, titulo))
TOTAL = t
S = {n: (a, b) for n, a, b, _ in segs}
print('total', round(TOTAL, 2), [(n, round(a, 2)) for n, a, b, _ in segs])
h0, h1 = S['hist']
PERDAS = [(0.30, 'SEM CASA'), (0.50, 'SEM GELADEIRA'), (0.68, 'SEM CACHORRO'), (0.88, 'COM UM DEL REY QUEBRADO')]
sfx = [('meme_scratch', 0.0), ('motor_falha', 0.3), ('meme_trombone', S['gancho'][1] - 1.2), ('meme_boom', S['logo'][0])] + \
      [('meme_bonk', h0 + u * (h1 - h0)) for u, _ in PERDAS] + \
      [('meme_boom', S['ovo'][0]), ('plateia1', S['ovo'][1] - 1.4), ('meme_boing', S['dent'][0] + 0.1), ('meme_grilo', S['dent'][1] - 1.2),
       ('meme_apito', S['fut'][0]), ('chute_gol', S['pen'][0] + 0.5), ('tombo', S['pen'][0] + 1.3), ('chute_gol', S['pen'][0] + 2.4), ('torcida_gol', S['pen'][0] + 2.7),
       ('meme_scratch', S['apag'][0]), ('meme_boom', S['apag'][1] - 0.5)] + \
      [('meme_bonk', S['mont'][0] + i * 1.8) for i in range(4)] + [('meme_tada', S['mont'][1] - 0.9), ('meme_boom', S['fim'][0])]
MONT = [(0.25, 'vaneirao', 'DANCE O VANEIRÃO DAS TIAS'), (0.5, 'truco', 'GRITE TRUCO NO CAMPEONATO'), (0.75, 'louco', 'METE O LOUCO'), (1.0, 'pagode', 'SALVE O BAR ATÉ DOMINGO')]
PEN = [(0.5, 'goleiro', 'DEFENDA COM A CARA'), (1.0, 'penalti', 'BATA O PÊNALTI DE VÁRZEA')]
def montage(u, parts):
    for lim, name, tit in parts:
        if u < lim: return name, tit
    return parts[-1][1], parts[-1][2]
_ms = {}
def visual(nome, t, t0, t1):
    u = (t - t0) / max(0.01, t1 - t0)
    if nome == 'gancho': return still('guincho', u, 0.16)
    if nome == 'hist': return still('largado', u, 0.12)
    if nome == 'ovo': return still('ovo', u, 0.14)
    if nome == 'dent': return still('firmino' if u < 0.6 else 'vassoura', u)
    if nome == 'fut': return still('campo', u, 0.12)
    if nome == 'apag': return still('apagao', u, 0.14)
    if nome in ('pen', 'mont'):
        name, _ = montage(u, PEN if nome == 'pen' else MONT)
        if (nome, name) not in _ms: _ms[(nome, name)] = t
        if name in C2: return cap2(name, t, _ms[(nome, name)], fps=7)
        return still(name, (t - _ms[(nome, name)]) / 1.8, 0.12)
    return keyart, 'key'

def frame6(t):
    nome, t0, t1, titulo = next((s for s in segs if s[1] <= t < s[2]), segs[-1])
    canvas = Image.new('RGB', (W, H), (28, 21, 18))
    u = (t - t0) / max(0.01, t1 - t0)
    if nome in ('logo', 'fim'):
        fg, bg = scene(keyart, 'key'); canvas.paste(bg, (0, 0))
        f2 = scaled(fg, 1.0 + 0.07 * u); canvas.paste(f2, ((W - f2.width) // 2, CY + (CH - f2.height) // 2))
        lk = min(1.0, (t - t0) / 0.3) * (1.0 + 0.06 * math.sin((t - t0) * 6))
        sh = (random.randint(-12, 12), random.randint(-8, 8)) if t - t0 < 0.25 else (0, 0)
        lg = scaled(logo, 2.1 * max(0.05, lk)); canvas.paste(lg, ((W - lg.width) // 2 + sh[0], 120 + sh[1]), lg)
        if nome == 'logo' and t - t0 > 1.5:
            c3 = cap('PURO SUCO DO BRASIL!', tilt=-3); canvas.paste(c3, ((W - c3.width) // 2, CY + CH + 120), c3)
        if nome == 'fim':
            sl = scaled(slogan, 1.35); canvas.paste(sl, ((W - sl.width) // 2, CY + CH + 80), sl)
            if t - t0 > 1.4:
                c3 = cap('MARCA O CALOTEIRO DA TURMA!', tilt=-3); c3 = scaled(c3, min(1.0, 1000 / c3.width)); canvas.paste(c3, ((W - c3.width) // 2, CY + CH + 330), c3)
        return canvas
    im, key = visual(nome, t, t0, t1)
    fg, bg = scene(im, key); canvas.paste(bg, (0, 0))
    sh = (random.randint(-10, 10), random.randint(-6, 6)) if t - t0 < 0.22 else (0, 0)
    dd = ImageDraw.Draw(canvas)
    dd.rectangle([sh[0] - 10, CY - 10 + sh[1], W + 10 + sh[0], CY + CH + 10 + sh[1]], fill=(236, 214, 176))
    canvas.paste(fg, (sh[0], CY + sh[1]))
    tt, ts = titulo, t0
    if nome in ('pen', 'mont'):
        name, tt = montage(u, PEN if nome == 'pen' else MONT); ts = _ms.get((nome, name), t0)
    if tt:
        k = min(1.0, (t - ts) / 0.18)
        tp = cap(tt, color=(255, 206, 64) if nome in ('pen', 'mont', 'gancho') else (255, 255, 255))
        if tp.width > 1040: tp = scaled(tp, 1040 / tp.width)
        tp = scaled(tp, 0.6 + 0.4 * k) if k < 1 else tp
        canvas.paste(tp, ((W - tp.width) // 2, 330 - tp.height // 2), tp)
    if nome == 'hist':   # o que ele perdeu vai carimbando na tela
        y = CY + 40
        for uu, txt in PERDAS:
            if u >= uu:
                kk = min(1.0, (u - uu) * (t1 - t0) / 0.15)
                c = cap(txt, color=(240, 90, 70) if txt.startswith('SEM') else (255, 206, 64), tilt=-4); c = scaled(c, 0.62 * (1.6 - 0.6 * kk))
                canvas.paste(c, (60, y), c)
            y += 120
    f = next((x for x in falas if x[0] <= t < x[1] and x[4] == nome), None)
    if f and f[2]:
        bx = fala_box(f[2], f[3]); k = min(1.0, (t - f[0]) / 0.12)
        b2 = scaled(bx, 0.85 + 0.15 * k) if k < 1 else bx
        canvas.paste(b2, ((W - b2.width) // 2, CY + CH + 60), b2)
    if not (f and f[2] and fala_box(f[2], f[3]).height > 420):   # caixa alta: a marquinha sairia por cima do texto
        sm = scaled(logo, 0.6); canvas.paste(sm, (W - sm.width - 30, H - sm.height - 50), sm)
    return canvas

if __name__ == '__main__':
    import sys
    random.seed(7)
    if len(sys.argv) > 1:
        for x in sys.argv[1:]: frame6(float(x)).save(f'/tmp/c6_{x}.jpg', quality=85)
        sys.exit()
    for i in range(int(TOTAL * FPS)):
        frame6(i / FPS).save(f'{OUT4}/{i:05d}.jpg', quality=88)
    inputs, flt, mix = [], [], []
    for k, (p, st) in enumerate(audio):
        inputs += ['-i', p]; ms = int(st * 1000)
        flt.append(f'[{k + 1}:a]aresample=44100,aformat=channel_layouts=stereo,adelay={ms}|{ms},volume=1.6[v{k}]'); mix.append(f'[v{k}]')
    b = len(audio)
    MUS = '/home/claude/repo/game/assets/audio/music'
    inputs += ['-i', f'{MUS}/pagode.ogg', '-i', f'{MUS}/flashback2.ogg']
    tj = S['mont'][0]
    flt.append(f'[{b + 1}:a]aloop=loop=3:size=2e9,atrim=0:{tj:.2f},volume=0.20,afade=t=out:st={tj - 0.4:.2f}:d=0.4[m1]')
    flt.append(f'[{b + 2}:a]atrim=0:{TOTAL - tj:.2f},volume=0.30,adelay={int(tj * 1000)}|{int(tj * 1000)},afade=t=out:st={TOTAL - 2.0:.2f}:d=2.0[m2]')
    flt.append('[m1][m2]amix=inputs=2:normalize=0[mus]')
    for j, (nm, st) in enumerate(sfx):
        inputs += ['-i', f'{SFX}/{nm}.ogg']; ms = int(max(0, st) * 1000)
        vol = 0.9 if nm.startswith(('plateia', 'torcida')) else 0.6
        flt.append(f'[{b + 3 + j}:a]aresample=44100,aformat=channel_layouts=stereo,adelay={ms}|{ms},volume={vol}[s{j}]'); mix.append(f'[s{j}]')
    flt.append(''.join(mix[:b]) + f'amix=inputs={b}:normalize=0[voz]')
    flt.append('[voz]asplit=2[vz1][vz2]')
    flt.append('[mus][vz1]sidechaincompress=threshold=0.04:ratio=6:attack=20:release=350[md]')
    flt.append('[md][vz2]' + ''.join(mix[b:]) + f'amix=inputs={2 + len(sfx)}:normalize=0,alimiter=limit=0.95[a]')
    cmd = ['ffmpeg', '-v', 'error', '-y', '-framerate', str(FPS), '-i', f'{OUT4}/%05d.jpg'] + inputs + \
          ['-filter_complex', ';'.join(flt), '-map', '0:v', '-map', '[a]', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20',
           '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '160k', '-t', f'{TOTAL:.2f}', '-movflags', '+faststart', f'{T}/comercial6.mp4']
    r = subprocess.run(cmd, capture_output=True, text=True)
    print('ffmpeg', r.returncode, r.stderr[-800:])
