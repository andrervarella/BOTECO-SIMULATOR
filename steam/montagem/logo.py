# logo oficial: mesma arte, ampliada sem IA (interpolação + nitidez). Tira só a sombra embutida, que vinha cortada à direita.
from PIL import Image,ImageFilter;import numpy as np,cv2
from scipy import ndimage as N
a=np.array(Image.open('/home/claude/boteco-simulator/game/assets/ui/logo.png').convert('RGBA'));al=a[...,3]
pl=al>=250;l,k=N.label(pl);s=N.sum(pl,l,range(1,k+1));pl=N.binary_fill_holes(l==1+int(np.argmax(s)))
rgb=cv2.inpaint(a[...,:3],(~pl).astype(np.uint8)*255,3,cv2.INPAINT_TELEA);h,w=al.shape;K=6
u=cv2.resize(rgb.astype(np.float32),(w*K,h*K),interpolation=cv2.INTER_CUBIC);u=cv2.GaussianBlur(u,(0,0),K*.45)
for r,q in((K*1.1,1.3),(K*.55,.7)): u=np.clip(u+q*(u-cv2.GaussianBlur(u,(0,0),r)),0,255)
m=cv2.resize(pl.astype(np.float32),(w*K,h*K),interpolation=cv2.INTER_CUBIC);m=cv2.GaussianBlur(m,(0,0),K*.9);m=np.clip((m-.5)*K*1.2+.5,0,1)
o=np.dstack([u,m*255]).round().astype(np.uint8);o=Image.fromarray(o,'RGBA');o=o.crop(o.getbbox());o.save('logo_limpo.png');print(o.size)
if __name__=='__main__':
    g=Image.new('RGBA',(1300,980),(70,110,160,255));q=o.resize((1280,round(o.height*1280/o.width)),1);g.paste(q,(10,5),q);q=o.resize((640,round(o.height*640/o.width)),1);g.paste(q,(10,520),q);q=o.resize((430,round(o.height*430/o.width)),1);g.paste(q,(700,520),q);q=o.resize((110,round(o.height*110/o.width)),1);g.paste(q,(700,800),q);g.convert('RGB').save('/tmp/l.jpg',quality=92)
