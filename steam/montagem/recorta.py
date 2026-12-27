from PIL import Image;import numpy as np
from scipy import ndimage as N
from skimage.segmentation import watershed
def limpa(n):
    a=np.array(Image.open('src/'+n+'.png')).astype(np.float32);al=np.clip((a[...,3]-40)/(235-40),0,1);a[...,3]=al*255
    return a.astype(np.uint8)
def salva(a,m,f):
    o=a.copy();o[...,3]=np.where(m,o[...,3],0);i=Image.fromarray(o);b=i.getbbox();i=i.crop(b);i.save(f);print(f,b,i.size)
a=limpa('C1');l,k=N.label(a[...,3]>150);s=N.sum(a[...,3]>150,l,range(1,k+1));big=[i+1 for i in np.argsort(s)[::-1][:3]];print(s[np.argsort(s)[::-1][:5]])
big=big[:2]
xs=sorted(big,key=lambda q:N.center_of_mass(l==q)[1]);mk=np.zeros(l.shape,np.int32)
mk[l==xs[0]]=1
import cv2
co=np.zeros(l.shape,np.uint8);cv2.polylines(co,[np.array([[986,405],[991,424],[996,441],[999,452],[1003,466]])],False,1,2)
er=(l==xs[1])&(co==0);le,ke=N.label(er);se=N.sum(er,le,range(1,ke+1));tt=[i+1 for i in np.argsort(se)[::-1][:2]];print('par',np.sort(se)[::-1][:4]);tt.sort(key=lambda q:N.center_of_mass(le==q)[1])
mk[le==tt[0]]=2;mk[le==tt[1]]=3
w=watershed(np.zeros(l.shape),mk)
for i,n in enumerate(['adilson','tonhao','osvaldo']): salva(a,w==i+1,f'c_{n}.png')
salva(a,np.ones(l.shape,bool),'c_trio.png')
a=limpa('C2');salva(a,np.ones(a.shape[:2],bool),'c_bairro.png')
lum=a[...,:3].astype(np.float32).mean(2);op=a[...,3]>100
mk=np.zeros(op.shape,np.int32);X=lambda x,y:(int(600+x/2),int(540+y/2))
def pt(L,v):
    for x,y in L:
        x,y=X(x,y);mk[y-2:y+3,x-2:x+3]=v
pt([(200,330),(150,400),(170,230),(290,200),(340,240),(500,520),(300,600),(200,660),(90,800),(420,760),(500,890),(460,650),(560,640),(850,520),(800,700),(700,780),(700,900),(950,780),(1050,880),(960,560),(920,350),(780,280),(740,350),(1010,180),(1130,80),(1200,150),(1120,130),(970,260),(1110,240),(1080,280),(1120,310),(900,410),(980,400),(1040,400),(1120,410),(1210,370),(1280,350),(1350,355),(880,200),(1000,500),(820,440)],1)
pt([(60,200),(300,140),(420,200),(420,320),(330,310),(260,280),(350,380),(290,390),(440,370),(510,180),(520,260),(350,720),(340,790),(320,800),(520,750),(540,800),(500,770),(480,775),(560,750),(570,800),(1040,60),(1200,40),(1180,260),(1220,290),(1130,500),(1200,560),(1100,480),(1190,440),(1150,620),(1160,750),(1160,810),(1100,690),(1200,20),(1240,240),(1165,200),(1060,800),(1230,680)],2)
mk[~op]=3
# paredes = contorno preto
g=255-lum;w=watershed(g,mk);dog=w==1
preto=(lum<60)&op;dist=N.distance_transform_edt(~dog);dog|=preto&(dist<=7)
yy,xx=np.ogrid[-3:4,-3:4];dog=N.binary_opening(dog,yy*yy+xx*xx<=8);esp=(lambda q:(mk==1)|q)(dog);l,k=N.label(dog);s=N.sum(dog,l,range(1,k+1));dog=l==1+int(np.argmax(s));dog=N.binary_fill_holes(dog)&op&(N.binary_closing(dog,iterations=2)|dog)
q=a.copy();R,G_,B_=[q[...,i].astype(int) for i in range(3)];bd=N.binary_dilation(~dog,iterations=9);az=bd&dog&(B_>R+4);q[az,:3]=(10,6,10);salva(q,dog,'c_fiado.png')
i=Image.open('c_fiado.png');G=Image.new('RGBA',(i.width+20,i.height+20),(0,255,160,255));G.alpha_composite(i,(10,10));G=G.resize((G.width*2,G.height*2),0)
T=Image.new('RGBA',(1500,700),(0,255,160,255));x=0
for n in 'adilson','tonhao','osvaldo':
    q=Image.open(f'c_{n}.png');q=q.resize((q.width*2//3,q.height*2//3),1);T.alpha_composite(q,(x,0));x+=q.width+20
T.convert('RGB').save('/tmp/t.png');G.convert('RGB').save('/tmp/dog.png')
