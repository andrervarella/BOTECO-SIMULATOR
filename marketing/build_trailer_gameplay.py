# Trailer v3 do Boteco Simulator: gameplay de verdade (gravada do jogo em modo demo), cortes rápidos,
# narração do Bira por cima da gameplay (som do jogo abaixa) e falas dos personagens com o som do jogo.
import subprocess, os, sys, json
from PIL import Image, ImageDraw, ImageFont, ImageFilter
GP = '/home/claude/assets_raw/gameplay/'
NA = '/home/claude/assets_raw/trailer2/n/'
G = '/home/claude/repo/game/assets/'
OUT = '/home/claude/assets_raw/trailer3/'
TMP = OUT + 'seg/'
os.makedirs(TMP, exist_ok=True)
W, H = 1280, 720
FONT = G + 'fonts/LilitaOne-Regular.ttf'
INTER = '/usr/share/fonts/opentype/inter/Inter-SemiBold.otf'
SHORT = len(sys.argv) > 2 and sys.argv[2] == 'short'
NARR = {5: "Esse é o Adilson. A mulher largou dele... e ficou com tudo.",
        6: "Agora ele precisa recomeçar a vida. Num bairro onde o mecânico nunca entrega o carro...",
        7: "o pedreiro nunca termina a obra...", 8: "a fofoqueira da janela sabe de tudo...",
        9: "e o bêbado do bar é o filósofo da rua.", 10: "Tem truco valendo a saideira...",
        11: "o caramelo roubando espetinho...", 12: "a Casa das Primas...", 13: "e o baile flashback de sábado!",
        14: "Um RPG da vida real brasileira. Pra quem jogava no fliperama... e hoje paga boleto.",
        15: "Boteco Simulator. Puro suco do Brasil."}

def dur(p):
    return float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', p], capture_output=True, text=True).stdout)

def topcap(txt, path, size=34):
    """faixa no topo com a narração (a caixa de diálogo do jogo fica embaixo)"""
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    f = ImageFont.truetype(FONT, size)
    import textwrap
    lines = textwrap.wrap(txt, 52)
    h = 22 + 44 * len(lines)
    d.rectangle((0, 0, W, h), fill=(12, 6, 4, 190))
    d.rectangle((0, h - 3, W, h), fill=(200, 60, 30, 230))
    y = 12
    for ln in lines:
        bb = d.textbbox((0, 0), ln, font=f)
        d.text(((W - (bb[2] - bb[0])) // 2, y), ln, font=f, fill=(255, 226, 140), stroke_width=4, stroke_fill=(20, 8, 4)); y += 44
    im.save(path)

def chapcard(img, n, titulo, path):
    im = Image.open(img).convert('RGB').resize((W, int(W * Image.open(img).size[1] / Image.open(img).size[0])), Image.NEAREST)
    c = Image.new('RGB', (W, H)); c.paste(im, (0, (H - im.size[1]) // 2))
    d = ImageDraw.Draw(c, 'RGBA')
    d.rectangle((0, H - 150, W, H), fill=(10, 5, 3, 215)); d.rectangle((0, H - 150, W, H - 146), fill=(200, 60, 30, 255))
    d.text((48, H - 132), 'CAPÍTULO %d DO ADILSON' % n, font=ImageFont.truetype(FONT, 30), fill=(255, 210, 90))
    d.text((48, H - 92), titulo.upper(), font=ImageFont.truetype(FONT, 62), fill=(250, 240, 220), stroke_width=5, stroke_fill=(20, 8, 4))
    c.save(path)

def endcard(path):
    im = Image.open(G + 'ui/title_keyart.png').convert('RGB').resize((W, H))
    d = ImageDraw.Draw(im, 'RGBA'); f = ImageFont.truetype(FONT, 44)
    t = 'VERSÃO DE TESTE JÁ PRA JOGAR'
    bb = d.textbbox((0, 0), t, font=f)
    d.text(((W - (bb[2] - bb[0])) // 2, H - 86), t, font=f, fill=(255, 226, 140), stroke_width=6, stroke_fill=(20, 8, 4))
    im.save(path)

segs = []
def clip(v, a, b, narr=None, g=1.0, cap=None, zoom=1.0):
    segs.append(dict(k='clip', v=GP + v + '.avi', a=a, b=b, narr=narr, g=g, cap=cap, zoom=zoom))
def still(img, d, narr=None, cap=None, kb=True):
    segs.append(dict(k='still', img=img, d=d, narr=narr, cap=cap, kb=kb))

# ------------------------------------------------------------------ roteiro v4
NARR.update({16: "E é você quem escolhe a resposta. Pode ser na educação... ou metendo o louco.",
             17: "E quando o sargento vem cobrar a pensão... o bar inteiro esconde.",
             18: "Tem bico pra fazer, fofoca pra espalhar... e fiado pra pendurar."})
def abre():
    still(G + 'ui/title_keyart.png', dur(NA + 'N15.wav') + 0.3, narr=15)
    clip('novo', 62.0, 64.2, narr=14, g=0.25, cap=NARR[14])
    clip('truco', 3.0, 5.0, g=0.25, cap=NARR[14])
    clip('espauto', 8.0, 10.0, g=0.25, cap=NARR[14])
    clip('atender', 2.0, 4.0, g=0.25, cap=NARR[14])
    # a história do Adilson logo de cara
    still(OUT + 'cap1.png', dur(NA + 'N5.wav') + 0.4, narr=5, cap=NARR[5])
    clip('novo', 14.3, 22.0)                                  # "Ai, meu Deus do céu... tô lascado"
    clip('novo', 64.2, 67.6, narr=6, g=0.25, cap=NARR[6])      # vai recomeçar a vida...
    clip('cobrar', 0.6, 4.3, g=0.25, cap=NARR[6])              # ...o mecânico nunca entrega o carro
def mecanico(curto=False):
    clip('cobrar', 4.4, 12.6)                                 # "Cadê meu carro, porra?" / "Tá pronto, meu rei. Só falta montar."
    if not curto: clip('cobrar', 16.6, 19.4)                  # "Porque eu mexi por dentro, animal!"
    clip('cobrar', 19.8, 25.8, narr=16, g=0.5, cap=NARR[16])   # as respostas na tela + METE O LOUCO
    clip('cobrar', 26.0, 29.6)                                # BUM
    if not curto:
        clip('cobrar', 34.6, 37.4)                            # "MINHA CHAVE TREZE!"
        clip('cobrar', 40.2, 42.8)                            # desfecho BUM!
abre()
if SHORT:
    mecanico(True)
    clip('zefusca', 0.4, 10.4)
    clip('pensao2', 10.0, 17.8)
    still(OUT + 'end.png', 2.6, kb=False)
else:
    mecanico()
    # o pedreiro
    clip('tijoloauto', 1.0, 3.9, narr=7, g=0.3, cap=NARR[7])
    clip('obra2', 7.4, 18.0)                                  # respostas na tela + "O rejunte tá secano desde 2019"
    # a fofoqueira e o repórter
    clip('cotinha', 7.2, 10.6, narr=8, g=0.3, cap=NARR[8])
    clip('cotinha', 0.3, 6.8)
    clip('expedito', 1.8, 9.4)
    # o bêbado e o rei da cilada
    clip('atender', 6.0, 9.8, narr=9, g=0.3, cap=NARR[9])
    clip('zefusca', 0.4, 13.2)
    # o que dá pra fazer
    clip('tijoloauto', 4.0, 5.8, narr=18, g=0.3, cap=NARR[18])
    clip('atender', 10.0, 11.8, g=0.3, cap=NARR[18])
    clip('sinuca', 4.0, 5.9, g=0.3, cap=NARR[18])
    clip('truco', 19.6, 22.4, narr=10, g=0.3, cap=NARR[10])
    clip('espauto', 11.5, 14.2, narr=11, g=0.3, cap=NARR[11])
    clip('espauto', 20.6, 23.0)
    clip('primas2', 1.6, 11.2)
    clip('primas', 14.0, 16.2, narr=12, g=0.3, cap=NARR[12])
    clip('dancauto', 3.0, 6.4, narr=13, g=0.35, cap=NARR[13])
    clip('dancauto', 6.4, 8.6)
    # a pensão
    clip('pensao2', 0.6, 4.0, narr=17, g=0.25, cap=NARR[17])
    still(OUT + 'pensao_hd.png', 1.4, cap=NARR[17], kb=True)
    clip('pensao2', 4.0, 9.8)
    clip('pensao2', 10.0, 17.8)                               # "Tu deve mais pra mim do que pra tua ex!"
    clip('pensao2', 18.0, 27.4)
    clip('pensao2', 30.0, 33.0)
    clip('pensao', 44.2, 46.8)
    still(OUT + 'cap4.png', 1.7, kb=True)
    still(OUT + 'cap5.png', 1.7, kb=True)
    still(OUT + 'cap6.png', 1.7, kb=True)
    still(OUT + 'end.png', 3.4, kb=False)

# ------------------------------------------------------------------ cartões
chapcard(G + 'ui/capitulos/cap1_largado.png', 1, 'Largado com a mala', OUT + 'cap1.png')
chapcard(G + 'ui/capitulos/cap4_guincho.png', 4, 'Cadê o Del Rey?', OUT + 'cap4.png')
chapcard(G + 'ui/capitulos/cap5_baile.png', 5, 'Coração de segunda mão', OUT + 'cap5.png')
chapcard(G + 'ui/capitulos/cap6_recomeco.png', 6, 'Recomeço', OUT + 'cap6.png')
Image.open(G + 'ui/capitulos/cap3_pensao.png').convert('RGB').resize((W, int(W * 384 / 688)), Image.NEAREST).crop((0, 0, W, H)).save(OUT + 'pensao_hd.png')
endcard(OUT + 'end.png')

# ------------------------------------------------------------------ render dos segmentos
VENC = ['-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20', '-pix_fmt', 'yuv420p', '-r', '30']
AENC = ['-c:a', 'aac', '-b:a', '160k', '-ar', '44100', '-ac', '2']
files = []
for i, s in enumerate(segs):
    out = TMP + '%02d.mp4' % i
    capp = None
    if s.get('cap'):
        capp = TMP + 'cap%02d.png' % i; topcap(s['cap'], capp)
    if s['k'] == 'clip':
        d = s['b'] - s['a']
        if s['narr']:
            d = max(d, 0.0)
        inp = ['-ss', '%.3f' % s['a'], '-t', '%.3f' % d, '-i', s['v']]
        vf = '[0:v]scale=%d:%d,fps=30,setsar=1[v0]' % (W, H)
        af = '[0:a]aresample=44100,aformat=channel_layouts=stereo,volume=%.2f[a0]' % s['g']
    else:
        d = s['d']
        inp = ['-loop', '1', '-t', '%.3f' % d, '-i', s['img']]
        if s['kb']:
            fr = int(d * 30)
            vf = "[0:v]scale=%d:%d,zoompan=z='1+0.06*on/%d':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=%d:s=%dx%d:fps=30,setsar=1[v0]" % (W * 2, H * 2, fr, fr, W, H)
        else:
            vf = '[0:v]scale=%d:%d,fps=30,setsar=1[v0]' % (W, H)
        inp += ['-f', 'lavfi', '-t', '%.3f' % d, '-i', 'anullsrc=r=44100:cl=stereo']
        af = '[1:a]anull[a0]'
    k = len([x for x in inp if x == '-i'])
    fc = [vf, af]
    vlast, alast = 'v0', 'a0'
    if capp:
        inp += ['-i', capp]; fc.append('[%s][%d:v]overlay=0:0[v1]' % (vlast, k)); vlast = 'v1'; k += 1
    fc.append('[%s]fade=t=in:d=0.08,fade=t=out:st=%.3f:d=0.08[vo]' % (vlast, max(0, d - 0.08)))
    fc.append('[%s]afade=t=in:d=0.04,afade=t=out:st=%.3f:d=0.06[ao]' % (alast, max(0, d - 0.06)))
    cmd = ['ffmpeg', '-loglevel', 'error', '-y'] + inp + ['-filter_complex', ';'.join(fc), '-map', '[vo]', '-map', '[ao]', '-t', '%.3f' % d] + VENC + AENC + [out]
    subprocess.run(cmd, check=True)
    files.append(out)
# narração do Bira em cima de tudo, no tempo global (uma fala pode atravessar vários cortes)
lst = TMP + 'list.txt'
open(lst, 'w').write(''.join("file '%s'\n" % f for f in files))
name = sys.argv[1] if len(sys.argv) > 1 else 'trailer_v3'
subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', '-f', 'concat', '-safe', '0', '-i', lst, '-c', 'copy', TMP + 'base.mp4'], check=True)
t = 0.0; narrs = []
for s2, f in zip(segs, files):
    if s2.get('narr'): narrs.append((t + 0.12, NA + 'N%d.wav' % s2['narr']))
    t += dur(f)
inp = ['-i', TMP + 'base.mp4']; fc = ['[0:a]volume=1.0[g]']; mix = '[g]'
for j, (t0, f) in enumerate(narrs):
    inp += ['-i', f]; ms = int(t0 * 1000)
    fc.append('[%d:a]aresample=44100,aformat=channel_layouts=stereo,volume=1.6,adelay=%d|%d[n%d]' % (j + 1, ms, ms, j)); mix += '[n%d]' % j
fc.append('%samix=inputs=%d:duration=first:normalize=0,loudnorm=I=-15:TP=-1.5:LRA=11[a]' % (mix, len(narrs) + 1))
subprocess.run(['ffmpeg', '-loglevel', 'error', '-y'] + inp + ['-filter_complex', ';'.join(fc), '-map', '0:v', '-map', '[a]', '-c:v', 'copy', '-c:a', 'aac', '-b:a', '160k', '-ar', '44100', OUT + name + '.mp4'], check=True)
print('ok', name, round(dur(OUT + name + '.mp4'), 1), 'seg', len(files))
