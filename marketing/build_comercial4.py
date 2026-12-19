# Comercial v4 (vertical 1080x1920, ~45 s): gancho do videogame, Zé Maria, bêbado x dono do bar, carioca, bico/forró.
import os, glob, subprocess, random, math
from trailer_common import *
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance

OUT4 = f'{T}/frames4'
os.makedirs(OUT4, exist_ok=True)
for f in glob.glob(f'{OUT4}/*.jpg'): os.remove(f)
V = f'{T}/v4/t'
V0 = f'{T}/v4'
SFX = '/home/claude/repo/game/assets/audio/sfx'
P = '/home/claude/repo/game/assets/portraits'
LIL = ImageFont.truetype('/home/claude/repo/game/assets/fonts/LilitaOne-Regular.ttf', 54)
LIL_N = ImageFont.truetype('/home/claude/repo/game/assets/fonts/LilitaOne-Regular.ttf', 44)
PRESS = ImageFont.truetype('/home/claude/dl/Bangers-Regular.ttf', 96)

def dur(p):
    return float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', p], capture_output=True, text=True).stdout)

NOME = {'adilson': 'ADILSON', 'osvaldo': 'SEU OSVALDO', 'genivaldo': 'GENIVALDO', 'zemaria': 'ZÉ MARIA'}

# bloco: (nome, título de cima, [(arquivo, quem, legenda)]) — quem=None é o narrador (legenda grande embaixo)
BLOCOS = [
    ('hook1', 'VOCÊ JOGAVA VIDEOGAME?', [('n1.wav', None, 'Você jogava videogame quando era moleque?')]),
    ('hook2', None, [('n2.wav', None, 'Pois é... cresceu. Agora o jogo é a vida real!')]),
    ('logo', None, [('n3.wav', None, None)]),
    ('ze1', 'O TIOZÃO DAS CILADAS', [('ze_s.wav', 'zemaria', 'Ô meu fíi, venha cá... tu dá carona?')]),
    ('ze2', 'ESCOLHA A RESPOSTA...', [('adi_dou.wav', 'adilson', 'Dô... ué, pur quê?')]),
    ('ze3', 'CAIU!', [('ze_p.wav', 'zemaria', 'Ele dá! Ahahahaha! O bar todo ouviu, Osvaldo!')]),
    ('ze4', None, [('n_ze.wav', None, None)]),
    ('bar', 'O DONO DO BAR', [('osv_sai.wav', 'osvaldo', 'Sai daqui, seu cachaceiro! Só sabe beber e não me paga!'),
                              ('gen_cut.wav', 'genivaldo', 'Ô Osvaldo... cê é meu amigo de verdade, piá. Me dá mais uma aí!')]),
    ('carioca', 'PASSE A PERNA NO CARIOCA', [('n4.wav', None, 'Passou a perna num malandro carioca? Ganha ponto de malandragem!')]),
    ('bico', None, [('n5.wav', None, 'Faz um bico, junta o dinheiro... e torra tudo no forró!')]),
    ('flash', None, []),
    ('fim', None, [('n6.wav', None, None)]),
]

audio, segs, falas = [], [], []
t = 0.0
for nome, titulo, fs in BLOCOS:
    t0 = t
    for k, quem, txt in fs:
        p = f'{V}/{k}'; d = dur(p)
        audio.append((p, t))
        if txt: falas.append((t, t + d + 0.2, quem, txt, nome))
        t += d + 0.14
    if nome == 'flash': t += 2.1
    t += 0.06 if nome != 'fim' else 1.5
    segs.append((nome, t0, t, titulo))
TOTAL = t
S = {n: (a, b) for n, a, b, _ in segs}
print('total', round(TOTAL, 2), [(n, round(a, 2)) for n, a, b, _ in segs])

sfx = [('meme_boom', S['logo'][0]), ('meme_scratch', S['hook2'][0] + 1.9), ('meme_bonk', S['hook2'][0] + 2.3),
       ('meme_grilo', S['ze2'][0] + 0.05), ('risada', S['ze3'][0] + 0.6), ('meme_trombone', S['ze3'][1] - 1.6),
       ('meme_tada', S['ze4'][0] + 2.9), ('meme_bonk', S['bar'][0] + 0.3), ('garrafa', S['bar'][1] - 1.2),
       ('levelup', S['carioca'][0] + 2.6), ('latido', S['bico'][0] + 1.9), ('moedas', S['bico'][0] + 0.3),
       ('soco_mesa', S['flash'][0] + 0.05), ('ooh', S['flash'][0] + 0.75), ('tombo', S['flash'][0] + 1.45), ('meme_boom', S['fim'][0])]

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
ach = card([('CONQUISTA DESBLOQUEADA!', (255, 206, 64)), ('Passou a perna no carioca', (255, 255, 255)), ('+10 MALANDRAGEM', (126, 214, 98))])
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

C2 = {n: seq(f'{T}/cap/{n}') for n in ['brasa', 'danca', 'caminho', 'mapa', 'ze', 'espa', 'truco', 'cot', 'bike']}
def cap2(name, t, t0, fps=4):
    fr = C2[name]; i = min(int((t - t0) * fps), len(fr) - 1)
    return fr[i], f'k{name}{i}'

# gancho retrô: key art reduzida a poucos pixels e poucas cores, com linhas de TV de tubo
_retro = keyart.resize((96, 54), Image.BILINEAR).quantize(16).convert('RGB').resize((CW, CH), Image.NEAREST)
_scan = Image.new('RGBA', (CW, CH), (0, 0, 0, 0)); _ds = ImageDraw.Draw(_scan)
for y in range(0, CH, 6): _ds.rectangle([0, y, CW, y + 2], fill=(0, 0, 0, 90))
_retro.paste(_scan, (0, 0), _scan)
press = cap('PRESS START', font=PRESS, color=(255, 255, 255), tilt=0)

def visual(nome, t, t0, t1):
    u = (t - t0) / max(0.01, t1 - t0)
    if nome == 'hook1': return _retro, 'retro'
    if nome == 'hook2': return (_retro, 'retro') if t - t0 < 1.95 else cap2('bike', t, t0 + 1.95)
    if nome == 'largou': return anim_frame('largou', t, t0, fps=8)
    if nome == 'ze1': return still('zebar', u)
    if nome == 'ze2': return cap2('ze', t, t0 - 1.0)
    if nome == 'ze3': return still('zebar', 0.6 + u, zmax=0.16)
    if nome == 'bar': return still('osvaldo_gen', u)
    if nome == 'carioca': return still('nelsinho', u)
    if nome == 'bico':
        if u < 0.36: return cap2('brasa', t, t0, fps=6)
        if u < 0.56: return cap2('espa', t, t0 + 1.0, fps=6)
        return cap2('danca', t, t0 + 2.0, fps=6)
    if nome == 'flash':
        x = t - t0
        if x < 0.7: return cap2('truco', t, t0 + 1.5, fps=6)
        if x < 1.4: return cap2('cot', t, t0, fps=6)
        return cap2('caminho', t, t0 + 1.0, fps=6)
    return keyart, 'key'

def bico_title(t, t0, t1):
    u = (t - t0) / max(0.01, t1 - t0)
    if u < 0.36: return 'FAZ BICO NA BRASA'
    if u < 0.56: return 'O CARAMELO ROUBA TEU ESPETINHO'
    return 'E TORRA TUDO NO FORRÓ!'

def flash_title(t, t0):
    x = t - t0
    return 'TRUCO VALENDO A SAIDEIRA' if x < 0.7 else ('FOFOCA NA JANELA' if x < 1.4 else 'VOLTA PRA CASA PELA SARJETA')

def frame4(t):
    nome, t0, t1, titulo = next((s for s in segs if s[1] <= t < s[2]), segs[-1])
    canvas = Image.new('RGB', (W, H), (28, 21, 18))
    u = (t - t0) / max(0.01, t1 - t0)
    if nome in ('logo', 'fim', 'ze4'):
        fg, bg = scene(keyart if nome != 'ze4' else STILL['zebar'], 'key' if nome != 'ze4' else 'zb')
        canvas.paste(bg, (0, 0))
        if nome == 'ze4':
            pr = portrait('zemaria', 512); k = min(1.0, (t - t0) / 0.2)
            p2 = scaled(pr, 0.7 + 0.3 * k) if k < 1 else pr
            canvas.paste(p2, ((W - p2.width) // 2, 560 + (pr.height - p2.height) // 2), p2)
            c1 = cap('NÃO CAIA NA CILADA', color=(255, 255, 255), tilt=-3); canvas.paste(c1, ((W - c1.width) // 2, 230), c1)
            c1b = cap('DO ZÉ MARIA', tilt=2); canvas.paste(c1b, ((W - c1b.width) // 2, 370), c1b)
            if t - t0 > 2.9:
                c2 = cap('...E GANHE PONTO!', color=(126, 214, 98), tilt=-4); canvas.paste(c2, ((W - c2.width) // 2, 1160), c2)
                rs = scaled(resp, 0.9); canvas.paste(rs, ((W - rs.width) // 2, 1360), rs)
            return canvas
        f2 = scaled(fg, 1.0 + 0.07 * u); canvas.paste(f2, ((W - f2.width) // 2, CY + (CH - f2.height) // 2))
        lk = min(1.0, (t - t0) / 0.3) * (1.0 + 0.06 * math.sin((t - t0) * 6))
        sh = (random.randint(-12, 12), random.randint(-8, 8)) if t - t0 < 0.25 else (0, 0)
        lg = scaled(logo, 2.1 * max(0.05, lk)); canvas.paste(lg, ((W - lg.width) // 2 + sh[0], 120 + sh[1]), lg)
        if nome == 'logo' and t - t0 > 1.7:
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
    tt = titulo
    if nome == 'hook2' and t - t0 >= 1.95: tt = 'A MULHER TE LARGOU SÓ COM A BICICLETA'
    if nome == 'bico': tt = bico_title(t, t0, t1)
    if nome == 'flash': tt = flash_title(t, t0)
    if tt:
        k = min(1.0, (t - t0) / 0.18)
        tp = cap(tt, color=(255, 255, 255) if nome not in ('hook2', 'ze3') else (255, 206, 64))
        tp = scaled(tp, 0.6 + 0.4 * k) if k < 1 else tp
        canvas.paste(tp, ((W - tp.width) // 2, 330 - tp.height // 2), tp)
    if nome == 'hook1' and int((t - t0) * 3) % 2 == 0:
        canvas.paste(press, ((W - press.width) // 2, CY + CH // 2 - press.height // 2), press)
    f = next((x for x in falas if x[0] <= t < x[1] and x[4] == nome), None)
    if f:
        if f[2]:
            bx = fala_box(f[2], f[3]); k = min(1.0, (t - f[0]) / 0.12)
            b2 = scaled(bx, 0.85 + 0.15 * k) if k < 1 else bx
            canvas.paste(b2, ((W - b2.width) // 2, CY + CH + 60), b2)
        elif nome not in ('bico',):
            nb = narr_box(f[3]); canvas.paste(nb, (0, CY + CH + 90), nb)
    if nome == 'ze3' and t - t0 > 2.2:
        canvas.paste(caiu_card, ((W - caiu_card.width) // 2, CY + CH - caiu_card.height - 24), caiu_card)
    if nome == 'carioca' and t - t0 > 2.5:
        a2 = scaled(ach, 0.62); canvas.paste(a2, ((W - a2.width) // 2, CY - a2.height - 4), a2)
    if nome == 'bico':
        nb = narr_box('Faz um bico, junta o dinheiro... e torra tudo no forró!'); canvas.paste(nb, (0, CY + CH + 90), nb)
    sm = scaled(logo, 0.6); canvas.paste(sm, (W - sm.width - 30, H - sm.height - 50), sm)
    return canvas

if __name__ == '__main__':
    import sys
    random.seed(7)
    if len(sys.argv) > 1:   # prévia: só alguns instantes
        for x in sys.argv[1:]:
            frame4(float(x)).save(f'/tmp/c4_{x}.jpg', quality=85)
        sys.exit()
    for i in range(int(TOTAL * FPS)):
        frame4(i / FPS).save(f'{OUT4}/{i:05d}.jpg', quality=88)
    inputs, flt, mix = [], [], []
    for k, (p, st) in enumerate(audio):
        inputs += ['-i', p]; ms = int(st * 1000)
        flt.append(f'[{k + 1}:a]aresample=44100,aformat=channel_layouts=stereo,adelay={ms}|{ms},volume=1.5[v{k}]'); mix.append(f'[v{k}]')
    b = len(audio)
    m0 = S['logo'][0]
    inputs += ['-i', f'{V0}/chip.wav', '-i', '/home/claude/assets_raw/music3/forro.mp3']
    flt.append(f'[{b + 1}:a]aresample=44100,aformat=channel_layouts=stereo,atrim=0:{m0:.2f},volume=0.5,afade=t=out:st={m0 - 0.3:.2f}:d=0.3[chip]')
    flt.append(f'[{b + 2}:a]aloop=loop=1:size=2e9,atrim=0:{TOTAL - m0:.2f},volume=0.22,adelay={int(m0 * 1000)}|{int(m0 * 1000)},afade=t=out:st={TOTAL - 2.5:.2f}:d=2.5[mus0]')
    flt.append('[chip][mus0]amix=inputs=2:normalize=0[mus]')
    for j, (nm, st) in enumerate(sfx):
        inputs += ['-i', f'{SFX}/{nm}.ogg']; ms = int(st * 1000)
        flt.append(f'[{b + 3 + j}:a]aresample=44100,aformat=channel_layouts=stereo,adelay={ms}|{ms},volume=0.6[s{j}]'); mix.append(f'[s{j}]')
    flt.append(''.join(mix[:b]) + f'amix=inputs={b}:normalize=0[voz]')
    flt.append('[voz]asplit=2[vz1][vz2]')
    flt.append('[mus][vz1]sidechaincompress=threshold=0.04:ratio=6:attack=20:release=350[md]')
    flt.append('[md][vz2]' + ''.join(mix[b:]) + f'amix=inputs={2 + len(sfx)}:normalize=0,alimiter=limit=0.95[a]')
    cmd = ['ffmpeg', '-v', 'error', '-y', '-framerate', str(FPS), '-i', f'{OUT4}/%05d.jpg'] + inputs + \
          ['-filter_complex', ';'.join(flt), '-map', '0:v', '-map', '[a]', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20',
           '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '160k', '-t', f'{TOTAL:.2f}', '-movflags', '+faststart', f'{T}/comercial4.mp4']
    r = subprocess.run(cmd, capture_output=True, text=True)
    print('ffmpeg', r.returncode, r.stderr[-800:])
