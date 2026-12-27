# Monta as 10 imagens da Steam a partir das camadas (steam/CAPAS_STEAM.md). Cada formato tem composição própria.
from PIL import Image,ImageFilter,ImageDraw,ImageEnhance,ImageChops
import numpy as np,sys
L=Image.LANCZOS;S={n:Image.open(f'c_{n}.png') for n in('adilson','tonhao','osvaldo','trio','bairro','fiado')}
LOGO=Image.open('logo_limpo.png');A=Image.open('src/A.png').convert('RGB');B=Image.open('src/B.png').convert('RGB')
def tv(A,B):
    # a TV do fundo largo veio com tela verde lisa: recebe o jogo de futebol que está na TV do fundo em pé
    import cv2
    p=np.float32([[742,506.2],[811.5,498],[816.9,561],[746,565.6]]);q=np.float32([[1115,323],[1153,322],[1155.6,353.6],[1117,354.6]]);M=cv2.getPerspectiveTransform(p*4,q*4)
    b=np.asarray(B.resize((B.width*4,B.height*4),L));w=cv2.warpPerspective(b,M,(A.width*4,A.height*4),flags=cv2.INTER_AREA);m=np.zeros(w.shape[:2],np.uint8);cv2.fillConvexPoly(m,(q*4).astype(np.int32),255,cv2.LINE_AA)
    box=(1100,310,1170,370);W=Image.fromarray(w).resize(A.size,Image.BOX);Mk=Image.fromarray(m).resize(A.size,Image.BOX);A=A.copy();A.paste(W,(0,0),Mk);return A
A=tv(A,B)
def amplia(i,w,h):
    if w>i.width: i=i.resize((i.width*4,i.height*4),0)      # pixel nítido: repete e reduz
    return i.resize((w,h),L)
def fundo(src,box,W,H,blur=.8,luz=.92,sat=1.0):
    i=amplia(src.crop(box),W,H)
    if blur:i=i.filter(ImageFilter.GaussianBlur(blur))
    return ImageEnhance.Color(ImageEnhance.Brightness(i).enhance(luz)).enhance(sat).convert('RGBA')
def grad(im,f,cor=(30,12,34)):
    W,H=im.size;y,x=np.mgrid[0:H,0:W];a=np.clip(f(x/W,y/H),0,1)*255;l=Image.new('RGBA',im.size,cor+(255,));l.putalpha(Image.fromarray(a.astype(np.uint8)));im.alpha_composite(l)
def sombra_chao(im,x,y,w,f=.75):
    s=Image.new('L',im.size,0);h=max(6,w*.075);ImageDraw.Draw(s).ellipse((x-w/2,y-h*.75,x+w/2,y+h*.6),fill=int(255*f));s=s.filter(ImageFilter.GaussianBlur(max(2,w*.018)));l=Image.new('RGBA',im.size,(26,8,28,255));l.putalpha(s);im.alpha_composite(l)
def poe(im,n,h,x,pe,chao=True,recuo=0,recorte=None):
    """x = esquerda, pe = linha do pé. recuo escurece quem está atrás."""
    s=S[n]
    if recorte:s=s.crop(recorte)
    w=round(s.width*h/s.height);s=s.resize((w,h),L);r,g,b,a=s.split();c=Image.merge('RGB',(r,g,b))
    if recuo:c=Image.blend(c,Image.new('RGB',c.size,(96,48,70)),recuo)
    # luz da tarde em cima, sombra fria embaixo, pra colar no cenário
    yy=np.linspace(0,1,h)[:,None,None];k=np.asarray(c,np.float32);k=k*(1.05-.20*yy**2)*np.array([1+.0,1-.015,1-.03]);c=Image.fromarray(k.clip(0,255).astype(np.uint8))
    if chao:sombra_chao(im,x+w/2,pe-h*.012,w*.98)
    # halo escuro fino que separa do fundo
    H=Image.new('L',im.size,0);H.paste(a,(x,pe-h));hl=H.filter(ImageFilter.GaussianBlur(max(3,h*.014)));l=Image.new('RGBA',im.size,(24,6,22,255));l.putalpha(hl.point(lambda v:int(v*.55)));im.alpha_composite(l)
    c.putalpha(a);t=Image.new('RGBA',im.size,(0,0,0,0));t.paste(c,(x,pe-h));im.alpha_composite(t);return w
def logo(im,w,x,y,f=.8):
    q=LOGO.resize((w,round(LOGO.height*w/LOGO.width)),L)
    if w<700:r,g,b,a=q.split();q=Image.merge('RGB',(r,g,b)).filter(ImageFilter.UnsharpMask(.8,60,0));q.putalpha(a)
    a=Image.new('L',im.size,0);a.paste(q.getchannel('A'),(x+round(w*.008),y+round(w*.018)));a=a.filter(ImageFilter.GaussianBlur(w*.014));l=Image.new('RGBA',im.size,(18,4,14,255));l.putalpha(a.point(lambda v:int(v*f)));im.alpha_composite(l)
    t=Image.new('RGBA',im.size,(0,0,0,0));t.paste(q,(x,y));im.alpha_composite(t)
def fim(im,n,acaba=True):
    c=im.convert('RGB')
    if acaba:c=ImageEnhance.Contrast(c).enhance(1.05)
    c.save(f'FINAL/{n}.png',optimize=False);print(n,c.size)
vin=lambda q:(lambda x,y:q*(((x-.5)*2)**2*.5+((y-.5)*2)**2*.5)**1.4)

def i1():
    im=fundo(A,(500,40,1720,610),920,430,.7,1.02,1.06);grad(im,lambda x,y:.62*np.clip((x-.5)/.35,0,1));grad(im,vin(.4))
    poe(im,'osvaldo',392,318,428);poe(im,'tonhao',372,176,430);poe(im,'adilson',414,-14,432)
    poe(im,'fiado',140,640,422);logo(im,408,498,92);fim(im,'01_header_capsule_920x430')
def i2():
    im=fundo(A,(860,150,1290,312),462,174,1.2,.62);logo(im,452,5,2,.6);fim(im,'02_small_capsule_462x174')
def i3():
    im=fundo(A,(470,0,1733,724),1232,706,.7,1.03,1.06);grad(im,lambda x,y:.5*np.clip((.42-y)/.42,0,1));grad(im,vin(.35))
    poe(im,'bairro',418,622,690,recuo=.10);poe(im,'trio',462,6,700)
    logo(im,600,316,14);fim(im,'03_main_capsule_1232x706')
def i4():
    im=fundo(B,(0,40,1024,1267),748,896,.7,1.02,1.05);grad(im,lambda x,y:.75*np.clip((y-.55)/.4,0,1));grad(im,vin(.3))
    poe(im,'osvaldo',545,430,700);poe(im,'tonhao',520,238,712);poe(im,'adilson',615,-22,738)
    logo(im,690,29,628);fim(im,'04_vertical_capsule_748x896')
def i5():
    im=fundo(A,(300,0,1586,724),1438,810,2.0,.52,.68);grad(im,lambda x,y:.35+.45*np.clip((y-.45)/.55,0,1),(22,14,30));fim(im,'05_page_background_1438x810',False)
def i6():
    im=fundo(B,(0,0,1024,1536),600,900,.7,1.02,1.05);grad(im,lambda x,y:.55*np.clip((.36-y)/.36,0,1));grad(im,vin(.35))
    poe(im,'osvaldo',566,296,846);poe(im,'adilson',628,-34,852);poe(im,'tonhao',474,196,880);poe(im,'fiado',146,384,892)
    logo(im,548,26,14);fim(im,'06_library_capsule_600x900')
def i7():
    im=fundo(A,(330,60,1510,611),920,430,.7,1.02,1.06);grad(im,lambda x,y:.6*np.clip((.52-x)/.35,0,1));grad(im,vin(.4))
    poe(im,'osvaldo',392,712,428);poe(im,'tonhao',372,566,430);poe(im,'adilson',414,372,432)
    poe(im,'fiado',124,60,420);logo(im,410,14,104);fim(im,'07_library_header_920x430')
def i8():
    im=fundo(A.resize((3840,1280),L) if 0 else amplia(A,3840,1280),(0,24,3840,1264),3840,1240,0,.97)
    poe(im,'trio',610,1920-453,1066);grad(im,lambda x,y:.45*np.clip((.42-x)/.42,0,1)*np.clip((y-.45)/.45,0,1));fim(im,'08_library_hero_3840x1240')
def i9():
    q=LOGO.resize((1280,round(LOGO.height*1280/LOGO.width)),L);q.save('FINAL/09_library_logo_1280.png');print('09',q.size)
def i10():
    im=fundo(A,(760,160,1560,610),800,450,.7,1.0,1.05);grad(im,lambda x,y:.6*np.clip((.45-x)/.45,0,1));grad(im,vin(.35))
    poe(im,'bairro',384,236,444);logo(im,290,10,14);fim(im,'10_event_cover_800x450')
def i11():
    im=fundo(A,(0,24,2172,728-0),1920,622,.7,1.0,1.05) if 0 else fundo(A,(100,20,2172,691),1920,622,.7,1.0,1.05);grad(im,vin(.35));grad(im,lambda x,y:.35*np.clip(1-abs(x-.5)/.25,0,1))
    poe(im,'trio',470,30,604);poe(im,'bairro',452,1920-680,600);logo(im,560,682,190);fim(im,'11_event_header_1920x622')
def i12():
    # ícone: o focinho do Fiado com o espetinho, no vermelho do logo
    n=1024;im=Image.new('RGBA',(n,n),(124,18,20,255));y,x=np.mgrid[0:n,0:n];d=np.hypot(x-n/2,y-n*.45)/(n*.72);c=np.array([196,44,34])*(1-np.clip(d,0,1))[...,None]+np.array([92,10,18])*np.clip(d,0,1)[...,None];im=Image.fromarray(c.astype(np.uint8)).convert('RGBA')
    f=S['fiado'].crop((318,0,677,330));k=1060/f.width;f=f.resize((1060,round(f.height*k)),L);a=np.asarray(f.getchannel('A')).astype(np.float32);h,w=a.shape
    yy,xx=np.mgrid[0:h,0:w]
    t=Image.new('L',(n,n),0);t.paste(f.getchannel('A'),(-22,120));l=Image.new('RGBA',(n,n),(20,4,10,255));l.putalpha(t.filter(ImageFilter.GaussianBlur(26)).point(lambda v:int(v*.8)));im.alpha_composite(l)
    q=Image.new('RGBA',(n,n));q.paste(f,(-22,120));im.alpha_composite(q)
    b=ImageDraw.Draw(im);b.rectangle((0,0,n-1,n-1),outline=(240,214,170,255),width=34)
    im.save('/tmp/icone.png');im.resize((512,512),L).save('FINAL/12_shortcut_icon_512.png');im.resize((256,256),L).save('FINAL/12_shortcut_icon_256.png');im.convert('RGB').resize((184,184),L).save('FINAL/13_app_icon_184.jpg',quality=95,subsampling=0)
if __name__=='__main__':
    for k in(sys.argv[1:] or map(str,range(1,13))):globals()['i'+k]()
