# Trailers curtos do Boteco Simulator.
import os, glob, subprocess, random, math
from trailer_common import *
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance

OUT4 = f'{T}/frames8'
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


# Trailers curtos (~20 s, vertical): narrador anuncia, o gameplay acontece com a voz do personagem; música troca a cada bloco.
VOX = '/home/claude/repo/game/assets/audio/vox'; V7 = f'{T}/v7'; V5 = f'{T}/v5/t'; MUS = '/home/claude/repo/game/assets/audio/music'
NOME = {'cotinha': 'DONA COTINHA', 'firmino': 'SEU FIRMINO', 'tonhao': 'TONHÃO', 'vardeci': 'VARDECI', 'nelsinho': 'NELSINHO CAÔ', 'osvaldo': 'SEU OSVALDO'}
C2 = {}
def clip(n):
    if n not in C2:
        C2[n] = seq(f'{T}/cap/{n}')
        if n == 'cot': C2[n] = [im.crop((262, 84, 703, 332)).resize((960, 540), Image.NEAREST) for im in C2[n]]
    return C2[n]
GAP_FALA, GAP_NARR = 0.35, 0.15
def monta(saida, blocos):
    # bloco: (clipe, titulo, audio, quem, texto, musica)
    for f in glob.glob(f'{OUT4}/*.jpg'): os.remove(f)
    segs, t = [], 0.0
    for b in blocos:
        d = dur(b[2]) + (GAP_FALA if b[3] else GAP_NARR)
        segs.append((t, t + d, b)); t += d
    TOTAL = t + 0.8
    def frame(tt):
        t0, t1, b = next((s for s in segs if s[0] <= tt < s[1]), segs[-1])
        fr = clip(b[0]); i = int((tt - t0) * 6) % len(fr)
        canvas = Image.new('RGB', (W, H), (28, 21, 18))
        fg, bg = scene(fr[i], f'{b[0]}{i}'); canvas.paste(bg, (0, 0))
        sh = (random.randint(-10, 10), random.randint(-6, 6)) if tt - t0 < 0.2 else (0, 0)
        ImageDraw.Draw(canvas).rectangle([sh[0] - 10, CY - 10 + sh[1], W + 10 + sh[0], CY + CH + 10 + sh[1]], fill=(236, 214, 176))
        canvas.paste(fg, (sh[0], CY + sh[1]))
        if b[1] == 'LOGO':
            lg = scaled(logo, 2.0); canvas.paste(lg, ((W - lg.width) // 2, 90), lg)
        elif b[1]:
            k = min(1.0, (tt - t0) / 0.18)
            tp = cap(b[1], color=(255, 206, 64))
            if tp.width > 1040: tp = scaled(tp, 1040 / tp.width)
            tp = scaled(tp, 0.6 + 0.4 * k) if k < 1 else tp
            canvas.paste(tp, ((W - tp.width) // 2, 330 - tp.height // 2), tp)
        alto = False
        if b[3]:
            bx = fala_box(b[3], b[4]); alto = bx.height > 420
            canvas.paste(bx, ((W - bx.width) // 2, CY + CH + 60), bx)
        elif b[4]:
            nb = narr_box(b[4]); canvas.paste(nb, (0, CY + CH + 110), nb)
        if not alto and b[1] != 'LOGO':
            sm = scaled(logo, 0.6); canvas.paste(sm, (W - sm.width - 30, H - sm.height - 50), sm)
        return canvas
    random.seed(7)
    for i in range(int(TOTAL * FPS)): frame(i / FPS).save(f'{OUT4}/{i:05d}.jpg', quality=88)
    inputs, flt, vz, ms_ = [], [], [], []
    n = 1
    for t0, t1, b in segs:
        inputs += ['-i', b[2]]; ms = int(t0 * 1000)
        flt.append(f'[{n}:a]aresample=44100,aformat=channel_layouts=stereo,adelay={ms}|{ms},volume=1.6[v{n}]'); vz.append(f'[v{n}]'); n += 1
    # música: junta blocos seguidos com a mesma faixa, troca com corte seco e um tombo curto de volume
    grupos = []
    for t0, t1, b in segs:
        if grupos and grupos[-1][2] == b[5]: grupos[-1][1] = t1
        else: grupos.append([t0, t1, b[5]])
    grupos[-1][1] = TOTAL
    for g0, g1, m in grupos:
        inputs += ['-i', f'{MUS}/{m}.ogg']; ms = int(g0 * 1000); d = g1 - g0
        flt.append(f'[{n}:a]aresample=44100,aformat=channel_layouts=stereo,atrim=4:{4 + d:.2f},asetpts=PTS-STARTPTS,afade=t=in:d=0.12,afade=t=out:st={d - 0.25:.2f}:d=0.25,volume=0.42,adelay={ms}|{ms}[m{n}]'); ms_.append(f'[m{n}]'); n += 1
    sf = [('meme_boom', 0.0)] + [('meme_bonk', s[0]) for s in segs[1:] if s[2][3]] + [('plateia1', s[1] - 0.9) for s in segs if s[2][3]] + [('meme_tada', TOTAL - 1.6)]
    sx = []
    for nm, st in sf:
        inputs += ['-i', f'{SFX}/{nm}.ogg']; ms = int(max(0, st) * 1000)
        flt.append(f'[{n}:a]aresample=44100,aformat=channel_layouts=stereo,adelay={ms}|{ms},volume={0.8 if nm.startswith("plateia") else 0.55}[s{n}]'); sx.append(f'[s{n}]'); n += 1
    flt.append(''.join(vz) + f'amix=inputs={len(vz)}:normalize=0[voz]')
    flt.append(''.join(ms_) + f'amix=inputs={len(ms_)}:normalize=0[mus]')
    flt.append('[voz]asplit=2[vz1][vz2]')
    flt.append('[mus][vz1]sidechaincompress=threshold=0.03:ratio=5:attack=20:release=300[md]')
    flt.append('[md][vz2]' + ''.join(sx) + f'amix=inputs={2 + len(sx)}:normalize=0,alimiter=limit=0.95[a]')
    cmd = ['ffmpeg', '-v', 'error', '-y', '-framerate', str(FPS), '-i', f'{OUT4}/%05d.jpg'] + inputs + ['-filter_complex', ';'.join(flt), '-map', '0:v', '-map', '[a]',
           '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '160k', '-t', f'{TOTAL:.2f}', '-movflags', '+faststart', saida]
    r = subprocess.run(cmd, capture_output=True, text=True)
    print(saida, round(TOTAL, 1), 's ffmpeg', r.returncode, r.stderr[-500:])

if __name__ == '__main__':
    N = f'{T}/v8'
    FIM = f'{N}/fim.wav'
    A = [('danca', 'LOGO', f'{N}/a1.wav', None, 'No bar, tem malandro com negócio bom...', 'bar'),
         ('sinuca', 'O MALANDRO', f'{VOX}/nelsinho/x05.ogg', 'nelsinho', 'Qual foi, mermão? Adilson! Voltou pro bairro? Tá com cara de quem perdeu o divórcio E o ônibus.', 'malandro'),
         ('atender', None, f'{N}/a2.wav', None, 'Tem dono de bar que não perdoa fiado...', 'bar'),
         ('atender', 'O DONO DO BAR', f'{V5}/osv_sai.wav', 'osvaldo', 'Sai daqui, seu cachaceiro! Só sabe beber e não me paga!', 'bar'),
         ('danca', 'LOGO', FIM, None, 'Bota na conta!', 'flashback2')]
    B = [('bike', 'LOGO', f'{N}/b1.wav', None, 'No bairro, a fofoca corre solta...', 'forro'),
         ('cot', 'A FOFOQUEIRA', f'{V5}/cot_psiu.wav', 'cotinha', 'Psiu! Sabe da maior? O Vardeci tá fazendo a obra deitado na rede!', 'forro'),
         ('conserto', None, f'{N}/b2.wav', None, 'O mecânico nunca entrega o carro...', 'oficina'),
         ('conserto', 'O MECÂNICO', f'{V5}/ton_pronto.wav', 'tonhao', 'Tá pronto, meu rei! Só falta o motor, a porta e as roda, véi.', 'oficina'),
         ('espa', 'LOGO', FIM, None, 'Bota na conta!', 'flashback2')]
    C = [('truco', 'LOGO', f'{N}/a3.wav', None, 'Tem truco valendo a honra!', 'truco'),
         ('truco', 'PEÇA SEIS', f'{V7}/fir_seis.mp3', 'firmino', 'Seis, rato! Seis, ladrão! Eu vi tua mão tremer, sô!', 'truco'),
         ('tijolo', None, f'{N}/b3.wav', None, 'O pedreiro sempre tem uma desculpa!', 'brega'),
         ('tijolo', 'O PEDREIRO', f'{VOX}/vardeci/desc5.ogg', 'vardeci', 'O caminhão de areia atolô. Atolô na areia, patrão. Ironia do destino.', 'brega'),
         ('penalti', 'LOGO', FIM, None, 'Bota na conta!', 'flashback2')]
    monta(f'{T}/curto_A_bar.mp4', A)
    monta(f'{T}/curto_B_bairro.mp4', B)
    monta(f'{T}/curto_C_truco.mp4', C)
