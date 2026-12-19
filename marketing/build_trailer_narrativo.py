import json,subprocess,textwrap,numpy as np,cv2,sys
from PIL import Image,ImageDraw,ImageFont,ImageFilter
W,H,FPS=1280,720,30
G='/home/claude/repo/game/assets/'; S='/home/claude/shots/'
VT=json.load(open('/home/claude/assets_raw/voxcheck/vox_texts.json'))
FONT=G+'fonts/LilitaOne-Regular.ttf'
def dur(p): return float(subprocess.run(['ffprobe','-v','error','-show_entries','format=duration','-of','csv=p=0',p],capture_output=True,text=True).stdout)
N=lambda i:f'n/N{i}.wav'
import os
def V(pid,k):
    out=f'vx/{pid}_{k}.wav'
    if not os.path.exists(out):
        subprocess.run(['ffmpeg','-loglevel','error','-y','-i',G+f'audio/vox/{pid}/{k}.ogg','-af','silenceremove=stop_periods=-1:stop_duration=0.3:stop_threshold=-42dB,apad=pad_dur=0.05','-ar','44100','-ac','2',out],check=True)
    return out
import sys as _s; _s.path.insert(0,'/home/claude/assets_raw/vox20'); from lines import VARDECI as _VD
TXT={'vardeci/desc4':_VD['desc4'],'genivaldo/reflexivo':'Eu não tô bêbado... tô reflexivo.','osvaldo/fiado':'Fiado? Fiado só amanhã. E amanhã nunca chega.','adilson/lascado':'Ai, meu Deus do céu... a mulher ficou com a casa, com a geladeira e até com o cachorro. Tô lascado.',
 'adilson/x02':'Osvaldo! Me esconde! O sargento tá vindo com o mandado da pensão! Três meses atrasada!',
 'osvaldo/x15':'Três meses? Tu deve mais pra ex do que pra mim? ...Tá, entra. Mas isso vai pra caderneta.',
 'genivaldo/x28':'Deita aqui na minha mesa, Adilson. Eu finjo que tô desmaiado em cima. Sou profissional nisso.',
 'firmino/x20':'Ou entra no meio da roda de truco, sô. Eu tampo ocê com o boné.',
 'paredao/porta':'E aí? Vai entrar ou vai ficar de enfeite na calçada?'}
def vtxt(pid,k): return TXT.get(f'{pid}/{k}') or VT.get(f'{pid}/{k}.ogg','')
NARR={1:"Você cresceu jogando videogame.",2:"Samurai. Ninja. Herói americano.",3:"Mas ninguém nunca fez um jogo... sobre a sua vida.",4:"Sobre o bairro onde você cresceu.",5:"Esse é o Adilson. A mulher largou dele... e ficou com tudo.",6:"Agora ele precisa recomeçar a vida. Num bairro onde o mecânico nunca entrega o carro...",7:"o pedreiro nunca termina a obra...",8:"a fofoqueira da janela sabe de tudo...",9:"e o bêbado do bar é o filósofo da rua.",10:"Tem truco valendo a saideira...",11:"o caramelo roubando espetinho...",12:"a Casa das Primas...",13:"e o baile flashback de sábado!",14:"Um RPG da vida real brasileira. Pra quem jogava no fliperama... e hoje paga boleto.",15:"Boteco Simulator. Puro suco do Brasil."}
BIO={'adilson':'Divorciado há seis meses. A ex ficou com a casa, a geladeira e o cachorro. Ele ficou com a bicicleta e as dívidas.',
 'nelsinho':'Vive tentando te pregar uma peça. Jura que nunca mentiu na vida. Mentiu agora.',
 'tonhao':'Mecânico. Teu carro tá "pronto amanhã" desde o ano passado.',
 'vardeci':'Pedreiro. Fala errado, cobra adiantado e a obra nunca acaba. Mas a rede dele tá no prumo.',
 'cotinha':'Sabe da tua vida antes de você. A janela dela pega melhor que o 5G.',
 'genivaldo':'O bêbado do bar. Filósofo depois da terceira. Jura que não tá bêbado, tá "reflexivo".',
 'osvaldo':'Dono do boteco. A placa diz "fiado só amanhã". O amanhã nunca chega.',
 'expedito':'Repórter do bairro. Briga de vizinho vira plantão urgente. Teu vexame vira manchete.',
 'zemaria':'Rei da pergunta de duplo sentido. Se ele te perguntar alguma coisa, NÃO responde.',
 'gumercindo':'Gaúcho de galpão. Empresta dinheiro com conselho de brinde. O conselho sai mais caro.',
 'firmino':'Joga truco desde 1970 e nunca perdeu. Segundo ele.',
 'paredao':'Segurança da Casa das Primas. Memória de elefante, braço de geladeira.'}
NAMES={'adilson':('ADILSON','o divorciado (interior de SP)'),'nelsinho':('NELSINHO CAÔ','carioca da Baixada'),'tonhao':('TONHÃO','mecânico baiano'),'vardeci':('VARDECI','pedreiro manezinho'),'cotinha':('DONA COTINHA','a fofoqueira da janela'),'genivaldo':('GENIVALDO','o bêbado paranaense'),'osvaldo':('SEU OSVALDO','dono do boteco, cuiabano'),'expedito':('EXPEDITO','repórter maranhense'),'zemaria':('ZÉ MARIA','baiano das ciladas'),'gumercindo':('GUMERCINDO','gaúcho de galpão'),'firmino':('SEU FIRMINO','goiano do truco'),'paredao':('PAREDÃO','segurança da Casa das Primas'),'beto':('BETO DO ROLO','o senhorio')}
# EDL: each shot = dict(kind, img, audio list [(path, offset)], dur, cap, who, music)
E=[]
def add(**k): E.append(k)
def narr(i,img,pad=0.35,**k): add(kind='img',img=img,aud=[(N(i),0.1)],dur=dur(N(i))+pad,cap=NARR[i],who=None,**k)
def char(pid,key,img=None,pad=0.35,extra=None):
    a=[(V(pid,key),0.15)]; d=dur(V(pid,key))+0.15
    cap=vtxt(pid,key)
    if extra:
        a.append((V(extra[0],extra[1]),d+0.25)); d+=0.25+dur(V(*extra)); cap=cap+'  /  '+vtxt(*extra)
    if img is None:
        d=max(d+pad, 0.6+len(BIO[pid])*0.03+1.6)
        add(kind='char',img=None,pid=pid,aud=[(p,o+0.5) for p,o in a],dur=d+0.5,cap=cap,who=pid)
    else:
        add(kind='img',img=img,pid=pid,aud=a,dur=d+pad,cap=cap,who=pid)
SHORT=len(sys.argv)>2 and sys.argv[2]=='short'
P='/home/claude/assets_raw/trailer2/'
def pens(pid,key,who):
    add(kind='img',img=P+'img_pensao.png',aud=[(V(pid,key),0.15)],dur=dur(V(pid,key))+0.45,cap=vtxt(pid,key),who=who)
# ---- abertura: o jogo primeiro
narr(15,G+'ui/title_keyart.png',pad=0.6,title=True); E[-1]['cap']=None
narr(14,G+'endings/desfecho_final_lenda.jpg',pad=0.4)
add(kind='card',txt='VOCÊ CRESCEU JOGANDO VIDEOGAME',aud=[(N(1),0.1)],dur=dur(N(1))+0.3,cap=None,who=None)
add(kind='strike',words=['SAMURAI','NINJA','HERÓI AMERICANO'],aud=[(N(2),0.05)],dur=dur(N(2))+0.4,cap=None,who=None)
narr(3,S+'g_mapa.png')
if SHORT:
    narr(5,P+'img_largou.png',pad=0.5)
    char('adilson','lascado')
    char('tonhao','pronto'); char('cotinha','credo'); char('genivaldo','reflexivo'); char('osvaldo','fiado')
    char('zemaria','saideira_s',extra=('zemaria','saideira_p'))
    pens('adilson','x02','adilson'); pens('osvaldo','x15','osvaldo')
    for f in ['g_truco','g_espetinho','g_primas','g_dancauto','g_tijolo','g_atender']:
        add(kind='img',img=S+f+'.png',aud=[],dur=0.9,cap=None,who=None,quick=True)
else:
    narr(4,G+'endings/desfecho_furo_reportagem.jpg')
    # ---- o Adilson
    narr(5,P+'img_largou.png',pad=0.5)
    char('adilson','lascado')
    char('nelsinho','clube')
    narr(6,G+'endings/desfecho_bum.jpg')
    char('tonhao','pronto',extra=('adilson','carro'))
    narr(7,S+'g_obra.png')
    char('vardeci','desc4')
    narr(8,S+'g_cotinha.png')
    char('cotinha','credo')
    narr(9,G+'endings/desfecho_show_cobranca.jpg')
    char('genivaldo','reflexivo')
    char('osvaldo','fiado')
    char('expedito','bordao3')
    char('zemaria','saideira_s',extra=('zemaria','saideira_p'))
    char('gumercindo','empresta')
    # ---- a vida no bairro
    narr(10,S+'g_truco.png')
    char('firmino','truco')
    narr(11,S+'g_espetinho.png',pad=0.9)
    narr(12,G+'ui/cenas/primas_fachada.png')
    char('paredao','porta')
    narr(13,S+'g_dancauto.png',music='flash')
    add(kind='img',img=G+'endings/desfecho_dedicatoria.jpg',aud=[],dur=1.8,cap=None,who=None,music='flash')
    # pensão: o bar esconde o Adilson do sargento
    pens('adilson','x02','adilson'); pens('osvaldo','x15','osvaldo'); pens('genivaldo','x28','genivaldo'); pens('firmino','x20','firmino')
    for f in ['g_atender','g_tijolo','g_sinuca','g_conserto','g_zemaria','g_oficina']:
        add(kind='img',img=S+f+'.png',aud=[],dur=0.85,cap=None,who=None,quick=True)
add(kind='img',img=G+'ui/title_keyart.png',aud=[],dur=3.2,cap=None,who=None,title=True,endcard=True)

# ---------- timeline
PRE=0.5; t=PRE
for e in E: e['t0']=t; t+=e['dur']
TOT=t+0.3
print('shots',len(E),'total',round(TOT,1))
fbig=ImageFont.truetype(FONT,64); fcap=ImageFont.truetype(FONT,36); fname=ImageFont.truetype(FONT,44); forig=ImageFont.truetype('/usr/share/fonts/opentype/inter/Inter-SemiBold.otf',24); fbio=ImageFont.truetype('/usr/share/fonts/opentype/inter/Inter-SemiBold.otf',34)
def draw_cap(dr,txt,col):
    lines=textwrap.wrap(txt,46)[:3]; y=H-34-len(lines)*44
    for ln in lines:
        bb=dr.textbbox((0,0),ln,font=fcap); dr.text(((W-(bb[2]-bb[0]))//2,y),ln,font=fcap,fill=col,stroke_width=5,stroke_fill=(15,8,4)); y+=44
def overlay(e):
    o=Image.new('RGBA',(W,H),(0,0,0,0)); dr=ImageDraw.Draw(o)
    if e.get('cap'):
        g=Image.new('L',(1,H)); 
        for y in range(H): g.putpixel((0,y),int(max(0,(y-H*0.6)/(H*0.4))*170))
        o.paste((0,0,0,255),(0,0,W,H),g.resize((W,H)))
        draw_cap(dr,e['cap'],(255,255,255) if e.get('who') else (255,226,140))
    if e.get('endcard'):
        f2=ImageFont.truetype(FONT,40); t='VERSÃO DE TESTE JÁ PRA JOGAR'
        bb=dr.textbbox((0,0),t,font=f2); dr.text(((W-(bb[2]-bb[0]))//2,H-80),t,font=f2,fill=(255,226,140),stroke_width=5,stroke_fill=(20,8,4))
    if e.get('who') and e['kind']=='img':
        nm,org=NAMES[e['who']]
        nl=len(textwrap.wrap(e.get('cap') or '',46)[:3]); y0=H-34-nl*44-70
        dr.rounded_rectangle((40,y0,40+22+dr.textbbox((0,0),nm,font=fname)[2],y0+58),10,fill=(120,30,20,235))
        dr.text((51,y0+4),nm,font=fname,fill=(255,226,140))
    return np.array(o)
cache={}
def load(p):
    if p not in cache: cache[p]=cv2.imread(p)
    return cache[p]
def charbg(pid):
    bg=cv2.imread(G+'ui/minigames/balcao_bg.png'); bg=cv2.resize(bg,(W,H)); bg=cv2.GaussianBlur(bg,(0,0),9); bg=(bg*0.45).astype(np.uint8)
    im=Image.fromarray(cv2.cvtColor(bg,cv2.COLOR_BGR2RGB)).convert('RGBA')
    p=Image.open(G+f'portraits/{pid}.png').convert('RGBA'); sz=430; p=p.resize((sz,sz),Image.LANCZOS)
    im.alpha_composite(p,(70,H-sz-150)); dr=ImageDraw.Draw(im)
    nm,org=NAMES[pid]; big=ImageFont.truetype(FONT,72)
    dr.text((560,170),nm,font=big,fill=(255,226,140),stroke_width=6,stroke_fill=(30,10,5))
    dr.text((564,260),org.upper(),font=forig,fill=(240,230,210))
    dr.rectangle((560,300,1180,305),fill=(200,50,30))
    return cv2.cvtColor(np.array(im.convert('RGB')),cv2.COLOR_RGB2BGR)
def card(txt):
    im=Image.new('RGB',(W,H),(12,8,10)); dr=ImageDraw.Draw(im)
    lines=textwrap.wrap(txt,20); y=H//2-len(lines)*40
    for ln in lines:
        bb=dr.textbbox((0,0),ln,font=fbig); dr.text(((W-(bb[2]-bb[0]))//2,y),ln,font=fbig,fill=(245,235,220)); y+=80
    return cv2.cvtColor(np.array(im),cv2.COLOR_RGB2BGR)
for e in E:
    e['ov']=overlay(e)
    if e['kind']=='char': e['base']=charbg(e['pid'])
    if e['kind']=='card': e['base']=card(e['txt'])
    if e['kind']=='strike':
        e['bases']=[]
        for w in e['words']:
            a=card(w); b=a.copy(); cv2.line(b,(W//2-330,H//2+40),(W//2+330,H//2-60),(30,30,210),14,cv2.LINE_AA); e['bases']+=[a,b]
def kb(im,lt,D,i,title=False):
    h,w=im.shape[:2]; k=max(W/w,H/h)
    z=(1.0+0.07*lt/D) if i%2==0 else (1.07-0.07*lt/D)
    if title: z=1.0+0.025*lt/D
    s=k*z; cx=w/2+((-1)**i)*w*0.015*(lt/D); cy=h/2 if not title else h*0.47
    M=np.array([[s,0,W/2-cx*s],[0,s,H/2-cy*s]],np.float32)
    return cv2.warpAffine(im,M,(W,H),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT)
def render(i,lt):
    e=E[i]; D=e['dur']
    if e['kind']=='img': fr=kb(load(e['img']),lt,D+0.3,i,e.get('title'))
    elif e['kind']=='char':
        fr=e['base'].copy()
        n=int(max(0,lt-0.35)/0.03); txt=BIO[e['pid']][:n]
        if txt:
            im=Image.fromarray(cv2.cvtColor(fr,cv2.COLOR_BGR2RGB)); dr=ImageDraw.Draw(im)
            y=330
            for ln in textwrap.wrap(BIO[e['pid']],36):
                part=ln[:max(0,len(txt)-(y-330)//46*0)] if False else None
                y+=46
            # typewriter across wrapped lines
            lines=textwrap.wrap(BIO[e['pid']],36); left=len(txt); y=330
            for ln in lines:
                if left<=0: break
                seg=ln[:left]; left-=len(ln)+1
                dr.text((562,y),seg,font=fbio,fill=(255,245,225),stroke_width=3,stroke_fill=(20,8,4)); y+=46
            fr=cv2.cvtColor(np.array(im),cv2.COLOR_RGB2BGR)
        # bob do retrato ao falar
    elif e['kind']=='card': fr=e['base'].copy()
    else:
        n=len(e['words']); seg=D/n; j=min(n-1,int(lt/seg)); fr=e['bases'][j*2+(1 if lt-j*seg>seg*0.55 else 0)].copy()
    o=e['ov']; a=o[:,:,3:4].astype(np.float32)/255
    if a.max()>0: fr=(fr*(1-a)+o[:,:,[2,1,0]]*a).astype(np.uint8)
    if e['kind']=='char':
        # legenda com o texto do personagem por cima
        pass
    return fr
for e in E:
    if e['kind']=='char' and e.get('cap'):
        pass
out=sys.argv[1] if len(sys.argv)>1 else 'trailer'
p=subprocess.Popen(['ffmpeg','-loglevel','error','-y','-f','rawvideo','-pix_fmt','bgr24','-s',f'{W}x{H}','-r',str(FPS),'-i','-','-c:v','libx264','-preset','veryfast','-crf','19','-pix_fmt','yuv420p',out+'_v.mp4'],stdin=subprocess.PIPE)
XF=0.22
for n in range(int(TOT*FPS)):
    t=n/FPS
    if t<PRE: p.stdin.write(np.zeros((H,W,3),np.uint8).tobytes()); continue
    i=max(j for j in range(len(E)) if E[j]['t0']<=t); lt=t-E[i]['t0']
    fr=render(i,min(lt,E[i]['dur']))
    if i>0 and lt<XF and not E[i].get('quick') and E[i]['kind']!='strike':
        fr=cv2.addWeighted(fr,lt/XF,render(i-1,E[i-1]['dur']),1-lt/XF,0)
    if i==len(E)-1 and lt>E[i]['dur']-0.8: fr=(fr*max(0,(E[i]['dur']-lt)/0.8)).astype(np.uint8)
    p.stdin.write(fr.tobytes())
p.stdin.close(); p.wait()
# ---------- áudio
inp=[];fl=[];k=0
for e in E:
    for path,off in e['aud']:
        inp+=['-i',path]; ms=int((e['t0']+off)*1000); fl.append(f'[{k}]aresample=44100,aformat=channel_layouts=stereo,adelay={ms}|{ms},volume=1.35[a{k}]'); k+=1
fs=[e for e in E if e.get('music')=='flash'] or [{'t0':TOT,'dur':0.1}]; f0=fs[0]['t0']; f1=fs[-1]['t0']+fs[-1]['dur']
inp+=['-i','/home/claude/assets_raw/music8/Forro_sanfona_take1.mp3','-i',G+'audio/music/flashback.ogg']
fl.append(f'[{k}]aresample=44100,aformat=channel_layouts=stereo,aloop=loop=-1:size=2e9,atrim=0:{TOT:.2f},volume=0.20,volume=enable=\'between(t,{f0-0.2:.2f},{f1:.2f})\':volume=0[m1]'); k+=1
fl.append(f'[{k}]aresample=44100,aformat=channel_layouts=stereo,atrim=20:{20+f1-f0+0.5:.2f},asetpts=PTS-STARTPTS,volume=0.32,afade=t=in:d=0.3,afade=t=out:st={max(0.0,f1-f0-0.4):.2f}:d=0.5,adelay={int(f0*1000)}|{int(f0*1000)}[m2]'); k+=1
mix=''.join(f'[a{j}]' for j in range(k-2))+'[m1][m2]'
fl.append(f'{mix}amix=inputs={k}:normalize=0,afade=t=in:d=0.6,afade=t=out:st={TOT-1.5:.2f}:d=1.5,alimiter=limit=0.95[out]')
subprocess.run(['ffmpeg','-loglevel','error','-y']+inp+['-filter_complex',';'.join(fl),'-map','[out]','-t',f'{TOT:.2f}',out+'_a.wav'],check=True)
subprocess.run(['ffmpeg','-loglevel','error','-y','-i',out+'_v.mp4','-i',out+'_a.wav','-c:v','copy','-c:a','aac','-b:a','160k','-shortest',out+'.mp4'],check=True)
json.dump([{k2:v for k2,v in e.items() if k2 not in ('ov','base','bases')} for e in E],open(out+'_edl.json','w'),ensure_ascii=False,indent=0,default=str)
print('ok',TOT)
