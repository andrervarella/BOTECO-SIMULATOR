import cv2,numpy as np,subprocess,sys,math,os
from PIL import Image,ImageDraw,ImageFont,ImageFilter
R='/home/claude/reel/'; A=R+'game/assets/'; W,H,FPS=1080,1920,30; BY=250; BH=1350
LF=A+'fonts/LilitaOne-Regular.ttf'; NF=A+'fonts/Nunito-ExtraBold.ttf'
# ---------- clipes
class Clip:
    def __init__(s,n): s.c=cv2.VideoCapture(R+f'clip/{n}.mp4' if os.path.exists(R+f'clip/{n}.mp4') else R+f'clip/{n}.avi'); s.p=-1; s.f=None
    def at(s,t):
        i=max(0,int(round(t*FPS)))
        if i<s.p or i>s.p+60: s.c.set(cv2.CAP_PROP_POS_FRAMES,i); s.p=i-1
        while s.p<i:
            ok,f=s.c.read()
            if not ok: break
            s.f=f; s.p+=1
        return s.f
C={}
def clip(n,t):
    if n not in C: C[n]=Clip(n)
    return C[n].at(t)
def corta(f,cx,w,h,cy=None,z=1.0):
    fh,fw=f.shape[:2]; ch=fh/z; cw=ch*w/h
    if cw>fw: cw=fw; ch=cw*h/w
    x=min(max(cx-cw/2,0),fw-cw); y=min(max((cy if cy else fh/2)-ch/2,0),fh-ch)
    return cv2.resize(f[int(y):int(y+ch),int(x):int(x+cw)],(w,h),interpolation=cv2.INTER_LINEAR if fh>1000 else cv2.INTER_CUBIC)
# ---------- texto
_tc={}
def texto(s,fs,cor=(255,206,64),borda=(30,14,8),ang=0,fundo=None,larg=1000):
    k=(s,fs,cor,ang,fundo)
    if k in _tc: return _tc[k]
    f=ImageFont.truetype(LF,fs); d=ImageDraw.Draw(Image.new('RGBA',(4,4)))
    while d.multiline_textbbox((0,0),s,font=f,stroke_width=fs//9)[2]>larg: fs-=4; f=ImageFont.truetype(LF,fs)
    st=max(6,fs//9); b=d.multiline_textbbox((0,0),s,font=f,stroke_width=st,align='center',spacing=2)
    p=26 if fundo else 14; im=Image.new('RGBA',(int(b[2]-b[0]+2*p),int(b[3]-b[1]+2*p+8)),(0,0,0,0)); d=ImageDraw.Draw(im)
    if fundo: d.rounded_rectangle((0,0,im.width-1,im.height-9),22,fill=fundo+(255,),outline=(30,14,8,255),width=7)
    o=(p-b[0],p-b[1])
    d.multiline_text((o[0]+5,o[1]+7),s,font=f,fill=(0,0,0,150),stroke_width=st,stroke_fill=(0,0,0,150),align='center',spacing=2)
    d.multiline_text(o,s,font=f,fill=cor+(255,),stroke_width=0 if fundo else st,stroke_fill=borda+(255,),align='center',spacing=2)
    if ang: im=im.rotate(ang,expand=True,resample=Image.BICUBIC)
    a=np.array(im); a=a[...,[2,1,0,3]]; _tc[k]=a; return a
def cola(fr,im,cx,cy,esc=1.0,al=1.0):
    if esc<=0.02: return
    if abs(esc-1)>0.004: im=cv2.resize(im,(max(2,int(im.shape[1]*esc)),max(2,int(im.shape[0]*esc))),interpolation=cv2.INTER_LINEAR)
    h,w=im.shape[:2]; x=int(cx-w/2); y=int(cy-h/2); x0,y0=max(0,x),max(0,y); x1,y1=min(fr.shape[1],x+w),min(fr.shape[0],y+h)
    if x1<=x0 or y1<=y0: return
    s=im[y0-y:y1-y,x0-x:x1-x]; a=(s[...,3:4].astype(np.float32)/255*al); r=fr[y0:y1,x0:x1]; r[:]=(r*(1-a)+s[...,:3]*a).astype(np.uint8)
def pop(t,d=.22):
    if t<=0: return 0
    x=min(1,t/d); return 1+ (2.2*(x-1)**3+1.2*(x-1)**2) if x<1 else 1.0
def png(p,s=None,near=True):
    i=Image.open(p).convert('RGBA')
    if s: i=i.resize(s,Image.NEAREST if near else Image.LANCZOS)
    return np.array(i)[...,[2,1,0,3]].copy()
# ---------- fundo borrado + faixa de jogo
def quadro(f):
    s=cv2.resize(f,(27,48),interpolation=cv2.INTER_AREA); s=cv2.GaussianBlur(s,(0,0),2.5); bg=cv2.resize(s,(W,H),interpolation=cv2.INTER_CUBIC); return (bg*.45).astype(np.uint8)
def faixa(f):
    fr=quadro(f); fr[BY:BY+BH]=f; fr[BY-6:BY]=(30,180,240); fr[BY+BH:BY+BH+6]=(30,180,240); return fr
# ---------- celular na mão
S=3.4; mi=Image.open(R+'img/mao.png').convert('RGBA'); ma=np.array(mi)
tela=np.zeros(ma.shape[:2],np.uint8); m=((ma[...,:3].min(-1)>245)|(ma[...,3]==0)).astype(np.uint8); ff=m.copy(); msk=np.zeros((m.shape[0]+2,m.shape[1]+2),np.uint8); cv2.floodFill(ff,msk,(140,200),2); tela=(ff==2)
ma[tela]=0
TY,TX=np.where(tela); TB=(TX.min(),TY.min(),TX.max()+1,TY.max()+1)
MAO=np.array(Image.fromarray(ma).resize((int(288*S),int(512*S)),Image.NEAREST))[...,[2,1,0,3]].copy(); TELA=cv2.resize(tela.astype(np.uint8),(MAO.shape[1],MAO.shape[0]),interpolation=cv2.INTER_NEAREST)
SW,SH=int((TB[2]-TB[0])*S),int((TB[3]-TB[1])*S)
def celular(fr,cont,x=50,y=330):
    x=int(x); y=int(y); sx,sy=x+int(TB[0]*S),y+int(TB[1]*S); c=cv2.resize(cont,(SW,SH)) if cont.shape[:2]!=(SH,SW) else cont
    m=TELA[int(TB[1]*S):int(TB[1]*S)+SH,int(TB[0]*S):int(TB[0]*S)+SW]>0
    y1=min(H,sy+SH); 
    if y1>sy>=0: reg=fr[sy:y1,sx:sx+SW]; mm=m[:y1-sy]; reg[mm]=c[:y1-sy][mm]
    cola(fr,MAO,x+MAO.shape[1]/2,y+MAO.shape[0]/2)
def tela_chat(pid,msg,t):
    im=Image.new('RGB',(SW,SH),(24,18,20)); d=ImageDraw.Draw(im); f=ImageFont.truetype(NF,34); fb=ImageFont.truetype(LF,34)
    d.rectangle((0,0,SW,96),fill=(52,34,22)); d.text((26,28),'criando meu RPG...',font=fb,fill=(255,206,64))
    n=int(len(msg)*min(1,t/.28)); s=msg[:n]
    ls=[]; cur=''
    for w in s.split(' '):
        if d.textlength(cur+' '+w,font=f)>SW-130 and cur: ls.append(cur); cur=w
        else: cur=(cur+' '+w).strip()
    ls.append(cur); bh=len(ls)*44+34; bw=max(d.textlength(l,font=f) for l in ls)+44
    d.rounded_rectangle((SW-18-bw,124,SW-18,124+bh),22,fill=(32,120,78))
    for i,l in enumerate(ls): d.text((SW-18-bw+22,138+i*44),l,font=f,fill=(255,255,255))
    if t>.24:
        k=min(1,(t-.24)/.3); q=[8,12,18,28,48,96,256][min(6,int(k*7))]
        p=Image.open(A+f'portraits/{pid}.png').convert('RGBA'); bg=Image.new('RGBA',p.size,(112,74,48,255)); bg.alpha_composite(p); p=bg.convert('RGB').resize((q,q),Image.BOX).resize((SW-60,SW-60),Image.NEAREST)
        y0=300; d.rounded_rectangle((18,y0-12,SW-18,y0+SW-48),18,fill=(240,170,50)); im.paste(p,(30,y0))
        d.rounded_rectangle((30,y0+SW-20,30+int((SW-60)*k),y0+SW+4),10,fill=(90,220,120))
        d.text((30,y0+SW+20),'PRONTO!' if k>=1 else 'gerando pixel art...',font=fb,fill=(120,235,150) if k>=1 else (230,220,200))
    return np.array(im)[...,::-1].copy()
# ---------- cenas: cada uma devolve quadro(t)
VX=A+'audio/vox/'; SX=A+'audio/sfx/'
CENAS=[]; AUD=[]   # AUD: (arquivo, inicio_no_arquivo, dur, quando, ganho_dB)
T0=0.0
def cena(d,fn,sons=()):
    global T0
    CENAS.append((T0,d,fn))
    for a in sons: AUD.append((a[0],a[1],a[2],T0+a[3],a[4] if len(a)>4 else 0))
    T0+=d
NA=R+'aud/narr_raw'
def narr(a,b,off=0.0): return (NA,a,b-a,off,1.5)
def sfx(n,off=0,g=-8): return (SX+n+'.ogg',0,3,off,g)
def leg(fr,s,t,y=1500,fs=66): 
    im=texto(s,fs,(255,255,255)); cola(fr,im,W/2,y,pop(t))
def rot(fr,s,t,y=318,cor=(255,206,64),fs=92): im=texto(s,fs,cor,ang=2.5); cola(fr,im,W/2,y,pop(t))
# 1) GANCHO
def g1(t):
    L=[(0,.95,'goleiro',2.38,600),(.95,1.75,'caminho_casa',3.55,1220),(1.75,2.55,'penalti',4.55,800),(2.55,3.3,'desculpa',19.6,560),(3.3,9,'pensao',11.9,760)]
    for a,b,n,s,cx in L:
        if a<=t<b: f=clip(n,s+t-a); break
    c=corta(f,cx,SW,SH); fr=quadro(corta(f,cx,540,960)); z=1+0.03*abs(math.sin(t*5))
    celular(fr,c,50+7*math.sin(t*3),330+10*math.sin(t*4.3))
    cola(fr,texto('EU CRIEI ESSE\nRPG BRASILEIRO',104),W/2,370,pop(t+.2)*z)
    if t>2.3: cola(fr,texto('SÓ NO CELULAR!',124,(255,255,255),ang=-3,fundo=(205,40,30)),W/2,1390,pop(t-2.3))
    if t>2.9: cola(fr,texto('sem computador • com IA',58,(255,255,255)),W/2,1520,pop(t-2.9))
    return fr
cena(4.0,g1,[narr(0,4.0),(R+'clip/goleiro.avi',2.38,.95,0,-17),(R+'clip/caminho_casa.avi',3.55,.8,.95,-19),sfx('meme_apito',1.75,-16)])
# 2) GALERA
TODOS=['genivaldo','tico','jurandir','tonhao','osvaldo','dirceu','padre','prefeito','cotinha','gumercindo','nelsinho','firmino','beto','zuleide','zemaria','cicero','expedito','bira','lourival','naldo']
PT={p:None for p in TODOS}
for p in TODOS:
    i=Image.open(A+f'portraits/{p}.png').convert('RGBA'); b=Image.new('RGBA',i.size,(112,74,48,255)); b.alpha_composite(i); b=b.resize((236,236),Image.NEAREST); d=ImageDraw.Draw(b); d.rectangle((0,0,235,235),outline=(240,170,50,255),width=8); PT[p]=np.array(b)[...,[2,1,0,3]].copy()
key=cv2.imread(A+'ui/title_keyart.png')
def g2(t):
    fr=quadro(corta(key,key.shape[1]/2,540,960)); 
    for i,p in enumerate(TODOS):
        cola(fr,PT[p],W/2+(i%4-1.5)*252,560+(i//4)*252,pop(t-.05*i-.05))
    cola(fr,texto('A GALERA QUE TODO\nBAIRRO TEM',100),W/2,330,pop(t+.1)); return fr
cena(2.62,g2,[narr(4.12,6.74)]+[sfx('carta',.05*i,-20) for i in range(0,20,3)])
# 3) PERSONAGENS
CURTO=os.environ.get('CURTO')
def carta(pid,nome,na,nb,msg):
    d=nb-na
    def f(t):
        bg=quadro(corta(key,key.shape[1]/2,540,960)); c=tela_chat(pid,msg,t)
        celular(bg,c,50,330); cola(bg,texto(nome,112),W/2,400,pop(t+.05))
        if t>d-.12: 
            z=1+(t-(d-.12))/.12*.9; M=cv2.getRotationMatrix2D((535,1100),0,z); bg=cv2.warpAffine(bg,M,(W,H))
        return bg
    cena(d,f,[narr(na,nb),sfx('clique',0,-12),sfx('combo',.45,-17)])
FA={}
for l in open(R+'reel_a.log'):
    p=l.split()
    if p and p[0]=='FALA': FA[p[1]]=int(p[2])/30
def jogo(n,s,d,cx,nome,leg_=None,cx2=None,tv=0,z=1.0,g=0):
    def f(t):
        x=cx if cx2 is None or t<tv else cx+(cx2-cx)*min(1,(t-tv)/.25)
        if n=='goleiro' and t>2.0: x=790+230*min(1,(t-2.0)/.5)
        fr=faixa(corta(clip(n,s+t)[66:726],x,W,BH,z=z)); rot(fr,nome,1,fs=78)
        if leg_: leg(fr,leg_,t-.05)
        return fr
    m=.40 if n=='goleiro' else 0
    cena(d,f,[(R+f'clip/{n}.avi',s+m,d-m,m,g)]+([sfx('chute_gol',.02,-8)] if m else []))
def rua(pid,nome,d,vox,l,va=0.0,cx=575,cy=475):
    s=FA[pid]; P=cv2.resize(PT[pid],(600,600),interpolation=cv2.INTER_NEAREST)
    def f(t):
        q=clip('reel_a',s+t); fr=faixa(corta(q,cx,W,BH,cy=cy+210,z=1.75+.05*t/d)); rot(fr,nome,1,fs=78)
        b=abs(math.sin(t*10.5))*.022 if t<d-.35 else 0
        cola(fr,P,W/2,1010+8*math.sin(t*5.2),pop(t+.1)*(1+b))
        for x,y,z0,z1 in l:
            if z0<=t<z1: cola(fr,texto(x,74,(255,255,255)),W/2,1440,pop(t-z0+.06))
        return fr
    cena(d,f,[(VX+f'{pid}/{vox}.ogg',va,d,0.03,1)])
def bar(pid,nome,s,d,l,cy=330):
    def f(t):
        q=clip('balcao',s+min(t,2.2)); a=corta(q[60:560,:470],190,W,620,cy=300,z=1.05); a=np.clip(a.astype(np.float32)*1.75,0,255).astype(np.uint8)
        b=corta(q[95:775,410:1295],440,W,BH-620)
        fr=faixa(np.vstack([a,b])); fr[BY+616:BY+624]=(30,180,240); rot(fr,nome,1,fs=78); leg(fr,l,t-.05,y=BY+620); return fr
    cena(d,f,[(R+'clip/balcao.avi',s,d,0,1)])
carta('genivaldo','O BÊBADO',6.78,7.7,'faz o bêbado do bairro')
jogo('goleiro',2.32,2.84,610,'O BÊBADO DO BAIRRO',cx2=790,tv=.45)
if not CURTO: carta('tico','O NOIA',7.7,8.52,'agora o noia que vende de tudo')
if not CURTO: rua('tico','O NOIA DO BAIRRO',3.6,'n02',[('"Do mercado livre...',0,0,1.18),('Livre de nota!\nLivre de dono!',0,1.18,2.72),('Livre de tudo!"',0,2.72,9)],2.42)
if not CURTO: carta('jurandir','O MENDIGO',8.52,9.48,'o mendigo das latinhas')
if not CURTO: rua('jurandir','O MENDIGO DO BAIRRO',4.45,'bc_pinga',[('"Uma pinguinha, patrão!',0,0,1.6),('E guarda a garrafa pra mim,\nque vale dez centavo."',0,1.6,9)],cy=500)
carta('tonhao','O MECÂNICO',9.48,10.55,'mecânico que nunca entrega')
jogo('desculpa',17.25,3.35,590,'O MECÂNICO DO BAIRRO',cx2=1010,tv=2.55)
if not CURTO: carta('osvaldo','O DONO DO BAR',10.68,11.92,'dono do bar brabo')
if not CURTO: jogo('apartar',4.2,2.2,810,'O DONO DO BAR DO BAIRRO')
if not CURTO: carta('dirceu','O TIOZÃO',11.97,12.86,'o tiozão que reclama de tudo')
if not CURTO: rua('dirceu','O TIOZÃO DO BAIRRO',5.2,'n09',[('"Seis e meia da manhã\nchegando agora?!',0,0,2.75),('É por isso que a minha\nfilha te largou!"',0,2.75,9)],cy=440)
carta('padre','O PADRE',12.92,13.82,'um padre... com sede')
bar('padre','O PADRE DO BAIRRO',13.53,3.5,'"Me vê uma água benta.\nDaquela de quarenta graus."')
if not CURTO: carta('prefeito','O POLÍTICO',13.82,14.86,'político em campanha')
if not CURTO: rua('prefeito','O POLÍTICO DO BAIRRO',5.2,'vl_contapref',[('"Meu povo!',0,0,.95),('Eu soube que a prefeitura\ntem conta neste bar...',0,.95,4.05),('Vim usar!"',0,4.05,9)])
# 4) BRASIL INTEIRO + TRUCO
def g4(t):
    fr=quadro(corta(key,key.shape[1]/2,540,960))
    for i,(p,n) in enumerate([('gumercindo','GAÚCHO'),('nelsinho','CARIOCA'),('firmino','MINEIRO'),('tonhao','BAIANO')]):
        im=cv2.resize(PT[p],(430,430),interpolation=cv2.INTER_NEAREST); x,y=W/2+(i%2*2-1)*240,760+(i//2)*520; e=pop(t-.18*i-.1); cola(fr,im,x,y,e); cola(fr,texto(n,74,(255,255,255)),x,y+225,e)
    cola(fr,texto('TEM GENTE DO\nBRASIL INTEIRO!',110),W/2,370,pop(t+.1)); return fr
cena(2.35,g4,[narr(15.05,17.4)]+[sfx('combo',.18*i+.1,-16) for i in range(4)])
def trk(pid,uf,num,d,vox,cor):
    s=FA[pid]; P=cv2.resize(PT[pid],(560,560),interpolation=cv2.INTER_NEAREST)
    def f(t):
        fr=faixa(corta(clip('reel_a',s+t),540,W,BH,cy=700)); sh=(1-min(1,t/.35))*16*math.sin(t*90)
        cola(fr,P,W/2+sh,760,pop(t+.06)*(1+.03*math.sin(t*22))); cola(fr,texto(uf,84,(255,255,255),fundo=cor),W/2,1080,pop(t)); cola(fr,texto(num,190),W/2+sh,400,pop(t)*(1+.05*abs(math.sin(t*9)))); return fr
    cena(d,f,[(VX+f'{pid}/{vox}.ogg',0,d,.02,2),sfx('soco_mesa',0,-10)])
trk('gumercindo','GAÚCHO','TRUCO!',1.8,'t3a',(30,120,60)); trk('nelsinho','CARIOCA','SEIS!',2.1,'t6a',(30,90,180)); trk('firmino','MINEIRO','NOVE!',1.5,'t9',(190,40,30)); trk('tonhao','BAIANO','DOZE!',2.25,'t12',(200,120,20))
# 5) CHEGA DE SAMURAI
MG=[('fuga',9.6,650,'FUGA DO BRUTÃO'),('caminho_casa',3.6,1230,'LEVAR O BÊBADO PRA CASA'),('penalti',3.75,800,'PÊNALTI DE VÁRZEA'),('brasa',7.0,860,'ESPETINHO NA BRASA'),('conserto',3.4,900,'CONSERTAR O DEL REY'),('pensao',12.4,760,'SE ESCONDER DA PENSÃO')]
DM=.76
def g5(t):
    i=min(len(MG)-1,int(t/DM)); n,s,cx,nm=MG[i]; u=t-i*DM; fr=faixa(corta(clip(n,s+u)[66:726],cx,W,BH,z=1+.08*u))
    if t<1.42: cola(fr,texto('CHEGA DE\nSAMURAI!',150),W/2,430,pop(t+.05))
    elif t<3.3: cola(fr,texto('AQUI É\nTRUCO E FIADO',136),W/2,430,pop(t-1.42))
    else: cola(fr,texto('UM MINIGAME\nMAIS DOIDO QUE O OUTRO',92),W/2,390,pop(t-3.3))
    cola(fr,texto(nm,62,(255,255,255),fundo=(205,40,30)),W/2,1500,pop(u+.08)); return fr
cena(DM*len(MG),g5,[narr(17.5,20.85)]+[sfx('carta',DM*i,-14) for i in range(len(MG))]+[(R+'clip/conserto.avi',1.9,.76,DM*5,-9)])
# 6) LOGO
logo=png(A+'ui/logo.png'); logo=cv2.resize(logo,(980,int(logo.shape[0]*980/logo.shape[1])),interpolation=cv2.INTER_AREA); slo=png(A+'ui/slogan.png'); slo=cv2.resize(slo,(860,int(slo.shape[0]*860/slo.shape[1])),interpolation=cv2.INTER_AREA)
def g6(t):
    k=key[330:]; fr=quadro(corta(k,k.shape[1]/2,540,960)); g=corta(k,k.shape[1]/2,W,900,z=1+.05*t); fr[720:1620]=g; fr[714:720]=(30,180,240); fr[1620:1626]=(30,180,240); cola(fr,logo,W/2,440,pop(t+.05)); cola(fr,slo,W/2,730,pop(t-1.8)); return fr
cena(3.55,g6,[narr(20.95,24.5),sfx('meme_boom',0,-12)])
# 7) MARCA
G7=[('genivaldo','o bêbado'),('tonhao','o enrolado'),('osvaldo','o brabo'),('dirceu','o tiozão'),('nelsinho','o malandro'),('cotinha','a fofoqueira')]
def g7(t):
    fr=quadro(corta(key,key.shape[1]/2,540,960)); q=int(t*7)%6 if t<1.6 else -1
    for i,(p,n) in enumerate(G7):
        x,y=W/2+(i%3-1)*330,760+(i//3)*400; e=pop(t-.05*i+.1)*(1.12 if i==q else 1); cola(fr,cv2.resize(PT[p],(296,296),interpolation=cv2.INTER_NEAREST),x,y,e); cola(fr,texto(n,50,(255,255,255)),x,y+168,e)
    cola(fr,texto('QUAL DELES É\nO TEU AMIGO?',116),W/2,400,pop(t+.1)); cola(fr,texto('MANDA PRA ELE!',92,(255,255,255),fundo=(205,40,30)),W/2,1450,pop(t-1.2)*(1+.04*math.sin(t*9))); return fr
cena(3.1,g7,[narr(24.74,27.01)])
DUR=T0
def frame(T):
    for a,d,fn in CENAS:
        if a<=T<a+d: return fn(T-a)
    return CENAS[-1][2](CENAS[-1][1]-.02)
if __name__=='__main__':
    print('dur',round(DUR,2)); [print(round(a,2),round(d,2)) for a,d,_ in CENAS]
    if sys.argv[1]=='fotos':
        ts=[float(x) for x in sys.argv[2:]] or [a+d*.7 for a,d,_ in CENAS]
        n=8; o=np.zeros((480*((len(ts)+n-1)//n),270*n,3),np.uint8)
        for i,T in enumerate(ts): o[(i//n)*480:(i//n)*480+480,(i%n)*270:(i%n)*270+270]=cv2.resize(frame(T),(270,480),interpolation=cv2.INTER_AREA)
        cv2.imwrite('/tmp/fotos.jpg',o)
    else:
        if not os.environ.get('SOM'):
            p=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','bgr24','-s',f'{W}x{H}','-r','30','-i','-','-c:v','libx264','-preset','veryfast','-crf','19','-pix_fmt','yuv420p',R+('mudo_c.mp4' if CURTO else 'mudo.mp4')],stdin=subprocess.PIPE)
            for i in range(int(DUR*FPS)): p.stdin.write(frame(i/FPS).tobytes())
            p.stdin.close(); p.wait()

        # ---------- som
        n='_c' if CURTO else ''; cmd=['ffmpeg','-v','error','-y']; fl=[]
        for i,(a,st,d,q,g) in enumerate(AUD):
            cmd+=['-ss',f'{st:.3f}','-t',f'{d:.3f}','-i',a]
            fl.append(f'[{i}:a]aresample=48000,aformat=channel_layouts=stereo,volume={g}dB,afade=t=in:d=0.01,adelay={int(q*1000)}:all=1[a{i}]')
        N=len(AUD); tt=[a for a,d,f in CENAS if f.__name__=='g4'][0]; tl=[a for a,d,f in CENAS if f.__name__=='g6'][0]
        M=[('forro',0,tt),('truco',tt,tl),('forro_sanfona',tl,DUR)]
        for k,(m,a,b) in enumerate(M):
            cmd+=['-stream_loop','-1','-t',f'{b-a:.3f}','-i',A+f'audio/music/{m}.ogg']
            fl.append(f'[{N+k}:a]aresample=48000,aformat=channel_layouts=stereo,loudnorm=I=-20:TP=-3,aresample=48000,afade=t=in:d=0.08,afade=t=out:st={b-a-.25:.3f}:d=0.25,adelay={int(a*1000)}:all=1[m{k}]')
        fl.append(''.join(f'[a{i}]' for i in range(N))+f'amix={N}:normalize=0:duration=longest,apad,atrim=0:{DUR},asplit[v1][v2]')
        fl.append('[m0][m1][m2]amix=3:normalize=0,apad,atrim=0:'+str(DUR)+'[mm]')
        fl.append('[mm][v2]sidechaincompress=threshold=0.02:ratio=5:attack=15:release=260[md]')
        fl.append('[v1][md]amix=2:normalize=0,loudnorm=I=-14:TP=-1.2:LRA=9,aresample=48000[o]')
        O=R+('boteco-reels-curto.mp4' if CURTO else 'boteco-reels.mp4')
        cmd+=['-i',R+f'mudo{n}.mp4','-filter_complex',';'.join(fl),'-map',f'{N+3}:v','-map','[o]','-c:v','copy','-c:a','aac','-b:a','192k','-t',str(DUR),'-movflags','+faststart',O]
        q=subprocess.run(cmd,capture_output=True,text=True); print(O,q.returncode,q.stderr[:600])
