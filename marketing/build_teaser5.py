# Teaser v5 (vertical 1080x1920, ~75 s): puro suco do Brasil, Zé Maria, Del Rey, escolhas, fofoca, bar, maus lençóis, truco/sinuca/baile.
import os, glob, subprocess, random, math
from trailer_common import *
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance

OUT4 = f'{T}/frames5'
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
        im = Image.open(f'{P}/{q}.png').convert('RGBA').resize((size, size), Image.NEAREST if size % 256 == 0 else Image.LANCZOS)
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

caiu_card = card([('CAIU NA DO ZÉ MARIA!', (255, 206, 64)), ('-8 MORAL NO BAIRRO', (240, 90, 70))])
desf_card = card([('DUVIDOU DO TONHÃO:', (255, 206, 64)), ('+10 CORAGEM', (126, 214, 98)), ('-5 MORAL: QUEBROU O CARRO', (240, 90, 70))])
fof_card = card([('FOFOCA VENDIDA!', (255, 206, 64)), ('+R$ 15  +PONTO DE FOFOCA', (126, 214, 98))])
resp = card([('SACOU A CILADA: +6', (126, 214, 98)), ('DEVOLVEU A PIADA: +15', (126, 214, 98)), ('CAIU: -8 MORAL', (240, 90, 70))])

STILL = {'zebar': Image.open('/home/claude/repo/game/assets/ui/cenas/zemaria_cilada.png').convert('RGB'),
         'osvaldo_gen': Image.open(f'{T}/src2/osvaldo_gen.png').convert('RGB'),
         'nelsinho': Image.open(f'{T}/src2/nelsinho.png').convert('RGB')}
_sc = {}
def still(n, u, zmax=0.10):
    z = round((1.0 + zmax * min(1.0, max(0.0, u))) * 50) / 50
    k = (n, z)
    if k not in _sc:
        im = STILL[n]; w, h = im.size; cw, ch = int(w / z), int(h / z)
        _sc[k] = im.crop(((w - cw) // 2, (h - ch) // 2, (w - cw) // 2 + cw, (h - ch) // 2 + ch))
    return _sc[k], f's{n}{z}'

C2 = {n: seq(f'{T}/cap/{n}') for n in ['danca', 'ze', 'truco', 'cot', 'oficina', 'escolha', 'atender', 'sinuca', 'primas', 'fuga', 'tijolo', 'expedito', 'obra']}
C2['tijolo'] = C2['tijolo'][:19]
def cap2(name, t, t0, fps=4):
    fr = C2[name]; i = min(int((t - t0) * fps), len(fr) - 1)
    return fr[i], f'k{name}{i}'


NOME = {'adilson': 'ADILSON', 'osvaldo': 'SEU OSVALDO', 'genivaldo': 'GENIVALDO', 'zemaria': 'ZÉ MARIA',
        'tonhao': 'TONHÃO', 'cotinha': 'DONA COTINHA', 'expedito': 'EXPEDITO'}
BLOCOS = [
    ('logo', None, [('n_logo.wav', None, None)]),
    ('ze1', 'O TIOZÃO DAS CILADAS', [('ze_fusca_s.wav', 'zemaria', 'Rapáiz, comprei um Fusca que só pega empurrado...')]),
    ('ze2', 'ESCOLHA A RESPOSTA...', [('adi_ze.wav', 'adilson', 'E cê empurra sozinho, Zé?')]),
    ('ze3', 'CAIU!', [('ze_fusca_p.wav', 'zemaria', 'Tô empurrando, rapáiz! Se tu quiser, eu empurro em tu também!')]),
    ('delrey', 'COBRE O MECÂNICO ENROLÃO', [('adi_delrey.wav', 'adilson', 'Tonhão, cadê meu Del Rey? Tá aí faiz treis mêis!'),
                                           ('ton_pronto.wav', 'tonhao', 'Tá pronto, meu rei! Só falta o motor, a porta e as roda, véi.')]),
    ('desf', 'CADA ESCOLHA, UM DESFECHO', [('n_desf.wav', None, 'Cada resposta tem um desfecho. Ou tu se dá bem no bairro... ou vira piada!')]),
    ('cot', 'A FOFOCA DA JANELA', [('cot_psiu.wav', 'cotinha', 'Psiu! Sabe da maior? O Vardeci tá fazendo a obra deitado na rede!')]),
    ('fof', 'FIQUE BEM INFORMADO', [('n_fof.wav', None, 'Fique bem informado no bairro... e ganhe ponto!'),
                                     ('exp_compra.wav', 'expedito', 'Fofoca boa eu compro, rapaz! Manda que eu boto no ar!')]),
    ('bar', 'SEJA O DONO DO BAR', [('osv_balcao.wav', 'osvaldo', 'Aqui é balcão, num é banco! Pendura, mas paga, ô caloteiro!')]),
    ('bar2', 'BOTA O BÊBADO PRA FORA', [('osv_sai.wav', 'osvaldo', 'Sai daqui, seu cachaceiro! Só sabe beber e não me paga!'),
                                        ('gen_cut.wav', 'genivaldo', 'Ô Osvaldo... cê é meu amigo de verdade, piá. Me dá mais uma aí!')]),
    ('lenc', None, [('n_lenc.wav', None, 'Arruma encrenca, toma porta na cara... e se mete em maus lençóis!')]),
    ('jogue', None, [('n_jogue.wav', None, 'Jogue truco, jogue sinuca... e torra tudo no baile flashback!')]),
    ('fim', None, [('n_fim.wav', None, None)]),
]
EXTRA = {'ze3': 2.0, 'lenc': 1.2, 'jogue': 0.8, 'desf': 0.6, 'fof': 0.8}

audio, segs, falas = [], [], []
t = 0.0
for nome, titulo, fs in BLOCOS:
    t0 = t
    for k, quem, txt in fs:
        p = f'{V}/{k}'; d = dur(p)
        audio.append((p, t))
        if txt: falas.append((t, t + d + 0.2, quem, txt, nome))
        t += d + 0.14
    t += EXTRA.get(nome, 0.06)
    if nome == 'fim': t += 1.6
    segs.append((nome, t0, t, titulo))
TOTAL = t
S = {n: (a, b) for n, a, b, _ in segs}
print('total', round(TOTAL, 2), [(n, round(a, 2)) for n, a, b, _ in segs])
fz = falas[[f[4] for f in falas].index('ze3')]
sfx = [('meme_boom', S['logo'][0]), ('meme_grilo', S['ze2'][0] + 0.05), ('plateia1', fz[1] - 0.05), ('meme_trombone', S['ze3'][1] - 1.3),
       ('motor_falha', S['delrey'][0] + 0.2), ('meme_bonk', S['delrey'][1] - 0.6), ('levelup', S['desf'][0] + 3.2),
       ('porta', S['cot'][0] + 0.1), ('moedas', S['fof'][1] - 1.0), ('garrafa', S['bar'][0] + 0.4), ('meme_bonk', S['bar2'][0] + 0.3),
       ('tombo', S['lenc'][0] + 2.0), ('fracasso', S['lenc'][1] - 1.0), ('carta', S['jogue'][0] + 0.2), ('tacada', S['jogue'][0] + 2.0),
       ('meme_tada', S['jogue'][1] - 1.0), ('meme_boom', S['fim'][0])]

def montage(t, t0, t1, parts):
    u = (t - t0) / max(0.01, t1 - t0)
    for lim, name, tit in parts:
        if u < lim:
            return name, tit
    return parts[-1][1], parts[-1][2]

LENC = [(0.36, 'primas', 'BARRADO NA CASA DAS PRIMAS'), (0.68, 'fuga', 'O BRUTÃO TE ACHOU'), (1.0, 'tijolo', 'BICO NA OBRA DO VARDECI')]
JOGUE = [(0.3, 'truco', 'TRUCO VALENDO A SAIDEIRA'), (0.6, 'sinuca', 'SINUCA COM O MALANDRO'), (1.0, 'danca', 'BAILE FLASHBACK!')]
_mstart = {}
def visual(nome, t, t0, t1):
    u = (t - t0) / max(0.01, t1 - t0)
    if nome == 'ze1': return still('zebar', u)
    if nome == 'ze2': return cap2('ze', t, t0 - 1.0)
    if nome == 'ze3': return still('zebar', 0.6 + u, zmax=0.16)
    if nome == 'delrey': return cap2('oficina', t, t0, fps=4)
    if nome == 'desf': return cap2('escolha', t, t0, fps=4)
    if nome == 'cot': return cap2('cot', t, t0, fps=3)
    if nome == 'fof': return cap2('expedito', t, t0, fps=3)
    if nome == 'bar': return cap2('atender', t, t0, fps=4)
    if nome == 'bar2': return still('osvaldo_gen', u)
    if nome in ('lenc', 'jogue'):
        parts = LENC if nome == 'lenc' else JOGUE
        name, _ = montage(t, t0, t1, parts)
        k = (nome, name)
        if k not in _mstart: _mstart[k] = t
        return cap2(name, t, _mstart[k], fps=6)
    return keyart, 'key'

def frame5(t):
    nome, t0, t1, titulo = next((s for s in segs if s[1] <= t < s[2]), segs[-1])
    canvas = Image.new('RGB', (W, H), (28, 21, 18))
    u = (t - t0) / max(0.01, t1 - t0)
    if nome in ('logo', 'fim'):
        fg, bg = scene(keyart, 'key')
        canvas.paste(bg, (0, 0))
        f2 = scaled(fg, 1.0 + 0.07 * u); canvas.paste(f2, ((W - f2.width) // 2, CY + (CH - f2.height) // 2))
        lk = min(1.0, (t - t0) / 0.3) * (1.0 + 0.06 * math.sin((t - t0) * 6))
        sh = (random.randint(-12, 12), random.randint(-8, 8)) if t - t0 < 0.25 else (0, 0)
        lg = scaled(logo, 2.1 * max(0.05, lk)); canvas.paste(lg, ((W - lg.width) // 2 + sh[0], 120 + sh[1]), lg)
        if nome == 'logo' and t - t0 > 1.5:
            c3 = cap('PURO SUCO DO BRASIL!', tilt=-3); canvas.paste(c3, ((W - c3.width) // 2, CY + CH + 120), c3)
        if nome == 'fim':
            sl = scaled(slogan, 1.35); canvas.paste(sl, ((W - sl.width) // 2, CY + CH + 80), sl)
            if t - t0 > 1.4:
                c3 = cap('BOTA NA CONTA!', tilt=-3); canvas.paste(c3, ((W - c3.width) // 2, CY + CH + 330), c3)
        return canvas
    im, key = visual(nome, t, t0, t1)
    fg, bg = scene(im, key)
    canvas.paste(bg, (0, 0))
    sh = (random.randint(-10, 10), random.randint(-6, 6)) if t - t0 < 0.22 else (0, 0)
    dd = ImageDraw.Draw(canvas)
    dd.rectangle([sh[0] - 10, CY - 10 + sh[1], W + 10 + sh[0], CY + CH + 10 + sh[1]], fill=(236, 214, 176))
    canvas.paste(fg, (sh[0], CY + sh[1]))
    tt, ts = titulo, t0
    if nome in ('lenc', 'jogue'):
        tt = montage(t, t0, t1, LENC if nome == 'lenc' else JOGUE)[1]
        ts = _mstart.get((nome, montage(t, t0, t1, LENC if nome == 'lenc' else JOGUE)[0]), t0)
    if tt:
        k = min(1.0, (t - ts) / 0.18)
        tp = cap(tt, color=(255, 255, 255) if nome not in ('ze3', 'lenc') else (255, 206, 64))
        tp = scaled(tp, 0.6 + 0.4 * k) if k < 1 else tp
        canvas.paste(tp, ((W - tp.width) // 2, 330 - tp.height // 2), tp)
    f = next((x for x in falas if x[0] <= t < x[1] and x[4] == nome), None)
    if f:
        if f[2]:
            bx = fala_box(f[2], f[3]); k = min(1.0, (t - f[0]) / 0.12)
            b2 = scaled(bx, 0.85 + 0.15 * k) if k < 1 else bx
            canvas.paste(b2, ((W - b2.width) // 2, CY + CH + 60), b2)
        else:
            nb = narr_box(f[3]); canvas.paste(nb, (0, CY + CH + 90), nb)
    if nome == 'ze3' and t > fz[1] - 0.2:
        canvas.paste(caiu_card, ((W - caiu_card.width) // 2, CY + CH - caiu_card.height - 24), caiu_card)
    if nome == 'desf' and t - t0 > 3.0:
        d2 = scaled(desf_card, 0.8); canvas.paste(d2, (40, CY + 30), d2)
    if nome == 'fof' and t > S['fof'][1] - 1.3:
        d2 = scaled(fof_card, 0.8); canvas.paste(d2, ((W - d2.width) // 2, CY - d2.height + 40), d2)
    sm = scaled(logo, 0.6); canvas.paste(sm, (W - sm.width - 30, H - sm.height - 50), sm)
    return canvas

if __name__ == '__main__':
    import sys
    random.seed(7)
    if len(sys.argv) > 1:
        for x in sys.argv[1:]:
            frame5(float(x)).save(f'/tmp/c5_{x}.jpg', quality=85)
        sys.exit()
    for i in range(int(TOTAL * FPS)):
        frame5(i / FPS).save(f'{OUT4}/{i:05d}.jpg', quality=88)
    inputs, flt, mix = [], [], []
    for k, (p, st) in enumerate(audio):
        inputs += ['-i', p]; ms = int(st * 1000)
        flt.append(f'[{k + 1}:a]aresample=44100,aformat=channel_layouts=stereo,adelay={ms}|{ms},volume=1.5[v{k}]'); mix.append(f'[v{k}]')
    b = len(audio)
    MUS = '/home/claude/repo/game/assets/audio/music'
    inputs += ['-i', f'{MUS}/pagode.ogg', '-i', f'{MUS}/flashback2.ogg']
    tj = S['jogue'][0]
    flt.append(f'[{b + 1}:a]aloop=loop=3:size=2e9,atrim=0:{tj:.2f},volume=0.22,afade=t=out:st={tj - 0.4:.2f}:d=0.4[m1]')
    flt.append(f'[{b + 2}:a]atrim=0:{TOTAL - tj:.2f},volume=0.26,adelay={int(tj * 1000)}|{int(tj * 1000)},afade=t=out:st={TOTAL - 2.0:.2f}:d=2.0[m2]')
    flt.append('[m1][m2]amix=inputs=2:normalize=0[mus]')
    for j, (nm, st) in enumerate(sfx):
        inputs += ['-i', f'{SFX}/{nm}.ogg']; ms = int(st * 1000)
        vol = 0.9 if nm.startswith('plateia') else 0.6
        flt.append(f'[{b + 3 + j}:a]aresample=44100,aformat=channel_layouts=stereo,adelay={ms}|{ms},volume={vol}[s{j}]'); mix.append(f'[s{j}]')
    flt.append(''.join(mix[:b]) + f'amix=inputs={b}:normalize=0[voz]')
    flt.append('[voz]asplit=2[vz1][vz2]')
    flt.append('[mus][vz1]sidechaincompress=threshold=0.04:ratio=6:attack=20:release=350[md]')
    flt.append('[md][vz2]' + ''.join(mix[b:]) + f'amix=inputs={2 + len(sfx)}:normalize=0,alimiter=limit=0.95[a]')
    cmd = ['ffmpeg', '-v', 'error', '-y', '-framerate', str(FPS), '-i', f'{OUT4}/%05d.jpg'] + inputs + \
          ['-filter_complex', ';'.join(flt), '-map', '0:v', '-map', '[a]', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20',
           '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '160k', '-t', f'{TOTAL:.2f}', '-movflags', '+faststart', f'{T}/teaser5.mp4']
    r = subprocess.run(cmd, capture_output=True, text=True)
    print('ffmpeg', r.returncode, r.stderr[-800:])
