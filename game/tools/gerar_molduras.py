# Gera molduras 9-patch no estilo da placa do logo (madeira, borda creme gasta, pregos)
from PIL import Image
import random, os
OUT='/home/claude/repo/game/assets/ui/frames'; os.makedirs(OUT,exist_ok=True)
def hexc(h,a=255): h=h.lstrip('#'); return (int(h[0:2],16),int(h[2:4],16),int(h[4:6],16),a)
def shade(c,f): return tuple(max(0,min(255,int(v*f))) for v in c[:3])+(c[3],)
def frame(name,w,h,wood,border,seed=1,nails=True,bw=2,plank=5,alpha=255):
    random.seed(seed)
    im=Image.new('RGBA',(w,h),(0,0,0,0)); p=im.load()
    wood=hexc(wood,alpha); border=hexc(border); dark=hexc('#140d0a')
    # madeira: tábuas horizontais
    rows=[]
    for y in range(h):
        band=y//plank; f=[0.92,1.0,0.96,1.04,0.9][band%5]
        rows.append(shade(wood,f))
    for y in range(h):
        for x in range(w):
            c=rows[y]
            if y%plank==0: c=shade(wood,0.72)          # junta entre tábuas
            elif random.random()<0.05: c=shade(c,0.85)  # veio
            p[x,y]=c
    # luz em cima, sombra embaixo (por dentro da borda)
    o=bw+1
    for x in range(o,w-o):
        p[x,o]=shade(p[x,o],1.18); p[x,h-o-1]=shade(p[x,h-o-1],0.7)
    # borda creme gasta
    for y in range(h):
        for x in range(w):
            d=min(x,y,w-1-x,h-1-y)
            if d==0: p[x,y]=dark
            elif d<=bw:
                c=border
                r=random.random()
                if r<0.12: c=shade(border,0.82)
                elif r<0.16: c=shade(border,1.08)
                p[x,y]=c
            elif d==bw+1: p[x,y]=shade(p[x,y],0.55)  # linha escura interna
    # cantos arredondados
    for (cx,cy) in [(0,0),(w-1,0),(0,h-1),(w-1,h-1)]:
        p[cx,cy]=(0,0,0,0)
        p[abs(cx-1) if cx else 1, cy]=dark if True else None
        p[cx, abs(cy-1) if cy else 1]=dark
    # beirada lascada, como a placa do logo
    for i in range(2, w-2):
        if random.random()<0.10:
            for (x,y,dy) in [(i,0,1),(i,h-1,-1)]:
                p[x,y]=(0,0,0,0); p[x,y+dy]=dark
    for j in range(2, h-2):
        if random.random()<0.10:
            for (x,y,dx) in [(0,j,1),(w-1,j,-1)]:
                p[x,y]=(0,0,0,0); p[x+dx,y]=dark
    if nails:
        for (nx,ny) in [(bw+3,bw+3),(w-bw-5,bw+3),(bw+3,h-bw-5),(w-bw-5,h-bw-5)]:
            p[nx,ny]=hexc('#e6dfd0'); p[nx+1,ny]=hexc('#b9b0a0'); p[nx,ny+1]=hexc('#b9b0a0'); p[nx+1,ny+1]=hexc('#5c544a')
    # sombra embutida (2px embaixo e à direita)
    out=Image.new('RGBA',(w+2,h+2),(0,0,0,0))
    sh=Image.new('RGBA',(w,h),(0,0,0,0)); sp=sh.load()
    for y in range(h):
        for x in range(w):
            if p[x,y][3]>0: sp[x,y]=(0,0,0,120)
    out.alpha_composite(sh,(2,2)); out.alpha_composite(im,(0,0))
    out.save(f'{OUT}/{name}.png')
    return out
# botões (madeira escura; em foco vira a placa vermelha do logo)
frame('btn',40,24,'#3b2619','#ecd6b0',1,plank=4)
frame('btn_hi',40,24,'#7a1c17','#f2b840',2,plank=4)
frame('btn_press',40,24,'#5e1612','#f2b840',3,plank=4)
frame('btn_off',40,24,'#2a221d','#6a5a4a',4,nails=False,plank=4)
# painéis e balões
frame('panel',64,64,'#2a1f19','#ecd6b0',5,plank=6,alpha=246)
frame('panel_gold',64,64,'#2a1f19','#f2b840',6,plank=6,alpha=250)
frame('panel_red',48,48,'#6e1915','#ecd6b0',7,plank=5)
frame('tag',32,18,'#7a1c17','#ecd6b0',8,nails=False,plank=4)
frame('tag_gold',32,18,'#f2b840','#3a2412',9,nails=False,plank=4)
# prévia ampliada
prev=Image.new('RGBA',(330,150),(60,90,60,255)); x=4
for n in ['btn','btn_hi','btn_press','btn_off','tag','tag_gold']:
    t=Image.open(f'{OUT}/{n}.png'); prev.alpha_composite(t,(x,4)); x+=t.width+4
x=4
for n in ['panel','panel_gold','panel_red']:
    t=Image.open(f'{OUT}/{n}.png'); prev.alpha_composite(t,(x,40)); x+=t.width+6
prev.resize((990,450),Image.NEAREST).save('/home/claude/shots/frames.png')
