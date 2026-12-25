# Reel "Quem tá faltando no bairro?" (25/12/2026). python3 quem.py fotos | go [n das cenas a refazer]
import sys; ARG=sys.argv[1:]; sys.argv=['x']
from monta import *; import monta as M0
M0.CENAS.clear(); M0.AUD.clear(); M0.T0=0.0
N2=R+'aud/narr2_raw'
def nr(a,b,off=0.0): return (N2,a,b-a,off,1.5)
def vx(p,k): return VX+f'{p}/{k}.ogg'
def du(f): return float(subprocess.run(['ffprobe','-v','error','-show_entries','format=duration','-of','csv=p=0',f],capture_output=True,text=True).stdout)
BG=quadro(corta(key,key.shape[1]/2,540,960))
VERM=(205,40,30); BR=(255,255,255)
# espaço vazio "?"
def vaga(t,l=236):
    b=np.zeros((l,l,4),np.uint8); k=.5+.5*math.sin(t*9); b[...,:3]=(int(30+20*k),int(30+30*k),int(150+60*k)); b[...,3]=255; cv2.rectangle(b,(4,4),(l-5,l-5),(255,255,255,255),8)
    q=texto('?',int(l*.8)); f=b[...,:3].copy(); cola(f,q,l/2,l/2,1+.12*k); b[...,:3]=f; return b
GR=['genivaldo','tonhao','firmino','cotinha','dirceu',None,'tico','padre','prefeito','jurandir','osvaldo','nelsinho']
def grade(fr,t,y0,pq=False,ani=True):
    pos=lambda i:(W/2+(i%4-1.5)*262,y0+(i//4)*262)
    for i,p in enumerate(GR):
        if p: cola(fr,cv2.resize(PT[p],(246,246),interpolation=cv2.INTER_NEAREST),*pos(i),min(1,.82+pop(t-.03*i+.25)*.18))
    x,y=pos(GR.index(None)); cola(fr,vaga(t,246),x,y,1.14+.07*math.sin(t*9)); return x,y
def vivo(L,t):
    i=min(len(L)-1,int(t/1.1)); n,s_,cx=L[i]; return cv2.convertScaleAbs(corta(clip(n,s_+t-i*1.1)[66:726],cx,W,H),alpha=.42)
# 1 gancho
def h1(t):
    fr=vivo([('penalti',3.75,800),('caminho_casa',3.55,1220),('fuga',9.6,650)],t); grade(fr,t,860)
    cola(fr,texto('QUE FIGURA DO\nTEU BAIRRO',118),W/2,440,1.0+.02*math.sin(t*6)); 
    if t>1.45: cola(fr,texto('TÁ FALTANDO?',124,BR,ang=-3,fundo=VERM),W/2,1560,pop(t-1.45))
    return fr
cena(3.25,h1,[nr(0,3.2),sfx('meme_boom',0,-15)])
def titulo(d,na,nb,clipn,s,cx,pid,l1,l2,z=1.0,sons=()):
    P=cv2.resize(PT[pid],(520,520),interpolation=cv2.INTER_NEAREST)
    def f(t):
        fr=faixa(corta(clip(clipn,s+t)[66:726],cx,W,BH,z=z+.06*t)); cola(fr,P,W/2,860,pop(t+.08)*(1+.012*math.sin(t*20)))
        cola(fr,texto(l1,112),W/2,440,pop(t+.1)); 
        if l2: cola(fr,texto(l2,84,BR,ang=-3,fundo=(30,130,60)),W/2,1260,pop(t-d*.42))
        return fr
    cena(d,f,[nr(na,nb),sfx('carta',0,-10)]+list(sons))
titulo(1.62,3.3,4.92,'caminho_casa',3.55,1230,'genivaldo','O BÊBADO','JÁ TENHO!')
# 2 goleiro toma gol
def go(t):
    s=2.75+t; cx=1060+150*min(1,max(0,(s-2.95)/.3)); fr=faixa(corta(clip('goleiro',s)[66:700],cx,W,BH)); rot(fr,'O MELHOR GOLEIRO DO BAIRRO',1,fs=74,y=185); return fr
cena(2.8,go,[(R+'clip/goleiro.avi',2.86,2.62,.11,1),sfx('chute_gol',.0,-9)])
titulo(2.5,5.0,7.45,'conserto',3.4,900,'tonhao','O MECÂNICO\nQUE NUNCA ENTREGA','TAMBÉM!')
# 3 desculpa: manual em japonês > essa desculpa é minha
def de(t):
    if t<2.2: fr=faixa(corta(clip('desculpa',11.55+t)[60:726],575,W,BH))
    else: fr=faixa(corta(clip('desculpa',24.72+t-2.2)[60:726],1130,W,BH))
    rot(fr,'"CADÊ O MEU CARRO?"',1,fs=84,y=185); return fr
cena(4.95,de,[(R+'clip/desculpa.avi',11.55,2.2,0,1),(R+'clip/desculpa.avi',24.72,2.75,2.2,1)])
titulo(1.3,7.64,8.92,'truco',1.2,840,'firmino','O VÉIO DO TRUCO','')
# 4 truco
a3,a6,a9=du(vx('firmino','t3c')),du(vx('tonhao','t6a')),du(vx('firmino','t9'))
b1=a3+.05; b2=b1+a6+.05; b3=b2+a9+.15
def tr(t):
    if t<b1: s=min(2.75+t,4.1); p,l='firmino','"TRUCO, orelha seca!"'; u=t
    elif t<b2: u=t-b1; s=min(4.95+u,6.1); p,l='tonhao','"SEIS! E eu nem vi\nminhas carta!"'
    else: u=t-b2; s=min(6.4+u,7.6); p,l='firmino','"NOVE, pé de rato!"'
    f=clip('truco',s) if s>=getattr(tr,'u',0) or True else None
    fr=faixa(corta(f[0:760],850,W,BH)); sh=(1-min(1,u/.35))*18*math.sin(u*90); im=cv2.resize(PT[p],(440,440),interpolation=cv2.INTER_NEAREST)
    cola(fr,im,(260 if p=='firmino' else W-260)+sh,1290,pop(u+.08)*(1+.025*math.sin(u*22))); leg(fr,l,u,y=1700,fs=84); rot(fr,'VALENDO A SAIDEIRA',1,fs=84,y=185); return fr
cena(b3,tr,[(vx('firmino','t3c'),0,a3,.02,2),(vx('tonhao','t6a'),0,a6,b1,2),(vx('firmino','t9'),0,a9,b2,2)]+[sfx('soco_mesa',x,-10) for x in(0,b1,b2)])
# 5 chamada
RC=[('cotinha','A FOFOQUEIRA',8.93,None),('dirceu','O TIOZÃO',10.2,'reel_a'),('tico','O NOIA',11.2,'reel_a'),('padre','O PADRE',12.12,'reel_a'),('prefeito','O POLÍTICO',13.08,'reel_a'),('jurandir','O MENDIGO',14.18,'reel_a'),('osvaldo','O DONO DO BAR',15.23,'apartar')]
FIM=16.55
def rc(t):
    T=8.93+t; i=max(k for k in range(len(RC)) if RC[k][2]<=T); p,n,a,c=RC[i]; u=T-a
    if c=='reel_a': fr=faixa(corta(clip('reel_a',FA[p]+.3+u),575,W,BH,cy=685,z=1.75))
    elif c: fr=faixa(corta(clip('apartar',4.4+u)[66:726],810,W,BH))
    else: fr=faixa(corta(key[330:],key.shape[1]*.5,W,BH,z=1.1+.1*u))
    sh=(1-min(1,u/.2))*14*math.sin(u*90); cola(fr,cv2.resize(PT[p],(760,760),interpolation=cv2.INTER_NEAREST),W/2+sh,940,min(1.25,1.25-.25*min(1,u/.12))); cola(fr,texto(n,124),W/2,430,pop(u+.1)); 
    for k in range(len(RC)): cola(fr,cv2.resize(PT[RC[k][0]],(130,130),interpolation=cv2.INTER_NEAREST),W/2+(k-3)*146,1730,pop(T-RC[k][2]) if k<=i else 0)
    return fr
cena(FIM-8.93,rc,[nr(8.93,FIM)]+[sfx('soco_mesa',a-8.93,-14) for _,_,a,_ in RC])
# 6 celular deitado na mão
mi2=np.array(Image.open(R+'img/maos_deitado.png').convert('RGBA')); m2=((mi2[...,:3].min(-1)>245)&(mi2[...,3]>0)).astype(np.uint8); nn,lab,st,_=cv2.connectedComponentsWithStats(m2); k=1+int(np.argmax(st[1:,4])); tl2=lab==k
S2=5.6; ma2=mi2.copy(); ma2[tl2]=0
bx=(st[k][0],st[k][1],st[k][0]+st[k][2],st[k][1]+st[k][3]); MA2=np.array(Image.fromarray(ma2).resize((int(344*S2),int(192*S2)),Image.NEAREST))[...,[2,1,0,3]].copy(); TE2=cv2.resize(tl2.astype(np.uint8),(MA2.shape[1],MA2.shape[0]),interpolation=cv2.INTER_NEAREST)
def deitado(fr,cont,cx,cy):
    x=int(cx-(bx[0]+bx[2])/2*S2); y=int(cy-(bx[1]+bx[3])/2*S2); sx,sy=int(bx[0]*S2),int(bx[1]*S2); sw,sh=int((bx[2]-bx[0])*S2),int((bx[3]-bx[1])*S2)
    c=corta(cont,cont.shape[1]/2,sw,sh); mm=TE2[sy:sy+sh,sx:sx+sw]>0; reg=fr[y+sy:y+sy+sh,x+sx:x+sx+sw]; reg[mm]=c[mm]; cola(fr,MA2,x+MA2.shape[1]/2,y+MA2.shape[0]/2)
PH=[('penalti',3.75),('fuga',9.6),('brasa',7.0),('caminho_casa',3.6),('buzios',6.0),('pensao',12.4),('conserto',3.4)]; DP=6.6/7
def ce(t):
    i=min(6,int(t/DP)); n,s=PH[i]; fr=BG.copy(); deitado(fr,clip(n,s+t-i*DP),W/2+6*math.sin(t*3),1080+9*math.sin(t*4.1))
    if t<4.7: cola(fr,logo,W/2,430,pop(t+.05)); cola(fr,slo,W/2,1660,pop(t-2.9)); 
    else: cola(fr,texto('DÁ PRA JOGAR\nNO CELULAR!',136),W/2,430,pop(t-4.7+.05)*(1+.02*math.sin(t*12))); cola(fr,texto('direto no navegador',66,BR,fundo=VERM),W/2,1660,pop(t-5.1))
    return fr
cena(6.6,ce,[nr(16.65,23.2,.0),sfx('meme_boom',0,-13)]+[sfx('carta',DP*i,-16) for i in range(1,7)])
# 7 pedido
SU=['a tia do bolo?','o cara do som alto?','o primo do Pix?','a vizinha da janela?','o dono do churrasco?']
def pe(t):
    fr=vivo([('brasa',7.0,860),('fuga',10.7,650),('buzios',6.0,854),('pensao',12.4,760),('penalti',3.75,800),('caminho_casa',3.55,1220)],t); x,y=grade(fr,t,900); i=int(t/.62)%len(SU); 
    cola(fr,texto(SU[i],72,BR,fundo=(30,90,170)),W/2,y+175,pop((t%.62)+.06)) if t<2.6 else None
    cola(fr,texto('COMENTA QUEM\nTÁ FALTANDO!',124),W/2,460,pop(t+.1))
    if t>2.3: cola(fr,texto('TE MANDO O LINK\nPRA JOGAR DE GRAÇA',84,BR,fundo=VERM),W/2,1630-20,pop(t-2.3)*(1+.03*math.sin(t*9)))
    return fr
cena(5.7,pe,[nr(23.38,28.4,.02),sfx('combo',2.3,-13)])
CE=M0.CENAS; AU=M0.AUD; D=M0.T0
if __name__=='__main__':
    print('dur',round(D,2)); [print(i,round(a,2),round(d,2),f.__name__) for i,(a,d,f) in enumerate(CE)]
    if ARG[0]=='fotos':
        ts=[a+d*q for a,d,_ in CE for q in (.12,.5,.9)]; n=11; o=np.zeros((324*((len(ts)+n-1)//n),182*n,3),np.uint8)
        for i,T in enumerate(ts):
            a,d,f=[c for c in CE if c[0]<=T][-1]; o[(i//n)*324:(i//n)*324+324,(i%n)*182:(i%n)*182+182]=cv2.resize(f(T-a),(182,324),interpolation=cv2.INTER_AREA)
        cv2.imwrite('/tmp/fotos.jpg',o); sys.exit()
    os.makedirs(R+'qs',exist_ok=True); so=[int(x) for x in ARG[1:]] or range(len(CE)); fim=0
    fr_=[round(a*FPS) for a,_,_ in CE]+[round(D*FPS)]
    if ARG[0]=='go':
        for i in so:
            a,d,f=CE[i]; o=R+f'qs/{i}.mp4'; p=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r','30','-i','-','-c:v','libx264','-preset','medium','-profile:v','high','-crf','21','-maxrate','7M','-bufsize','14M','-pix_fmt','yuv420p',R+f'qs/t{i}.mp4'],stdin=subprocess.PIPE)
            for k in range(fr_[i+1]-fr_[i]): p.stdin.write(cv2.cvtColor(f(min(d-.001,k/FPS)),cv2.COLOR_BGR2RGB).tobytes())
            p.stdin.close(); assert p.wait()==0; os.rename(R+f'qs/t{i}.mp4',o)
    open(R+'qs/l.txt','w').write(''.join(f"file '{i}.mp4'\n" for i in range(len(CE))))
    subprocess.run(['ffmpeg','-v','error','-y','-f','concat','-i',R+'qs/l.txt','-c','copy',R+'qs/mudo.mp4'],check=True)
    cmd=['ffmpeg','-v','error','-y']; fl=[]
    for i,(a,s,d,q,g) in enumerate(AU):
        cmd+=['-ss',f'{s:.3f}','-t',f'{d:.3f}','-i',a]; fl.append(f'[{i}:a]aresample=48000,aformat=channel_layouts=stereo,volume={g}dB,afade=t=in:d=0.01,adelay={int(q*1000)}:all=1[a{i}]')
    N=len(AU); tt,te,tf=CE[5][0],CE[7][0],CE[8][0]
    for k,(m,a,b) in enumerate([('forro',0,tt),('truco',tt,te),('forro_sanfona',te,D)]):
        cmd+=['-stream_loop','-1','-t',f'{b-a:.3f}','-i',A+f'audio/music/{m}.ogg']; fl.append(f'[{N+k}:a]aresample=48000,aformat=channel_layouts=stereo,loudnorm=I=-20:TP=-3,aresample=48000,afade=t=in:d=0.08,afade=t=out:st={b-a-.25:.3f}:d=0.25,adelay={int(a*1000)}:all=1[m{k}]')
    fl.append(''.join(f'[a{i}]' for i in range(N))+f'amix={N}:normalize=0:duration=longest,apad,atrim=0:{D},asplit[v1][v2]'); fl.append(f'[m0][m1][m2]amix=3:normalize=0,apad,atrim=0:{D}[mm]')
    fl.append('[mm][v2]sidechaincompress=threshold=0.02:ratio=5:attack=15:release=260[md]'); fl.append('[v1][md]amix=2:normalize=0,loudnorm=I=-14:TP=-1.2:LRA=9,aresample=48000[o]')
    cmd+=['-i',R+'qs/mudo.mp4','-filter_complex',';'.join(fl),'-map',f'{N+3}:v','-map','[o]','-c:v','copy','-c:a','aac','-b:a','192k','-t',str(D),'-movflags','+faststart',R+'quem-ta-faltando.mp4']
    q=subprocess.run(cmd,capture_output=True,text=True); print(q.returncode,q.stderr[:500])
