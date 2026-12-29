cd /home/claude/artifact_demo; B=/home/claude/boteco-simulator/build/web_demo
emp(){ gzip -9 -c "$1" | base64 -w0 > all.txt; N=$(stat -c%s all.txt); H=$(( (N/2)/4*4 )); head -c $H all.txt > $2.gz.b64.1.txt; tail -c +$((H+1)) all.txt > $2.gz.b64.2.txt; rm all.txt; }
emp $B/index.pck index.pck; emp $B/sons.pck sons.pck; gzip -9 -c $B/index.wasm | base64 -w0 > index.wasm.gz.b64.txt
cp $B/index.js $B/index.audio.worklet.js $B/index.audio.position.worklet.js $B/index.icon.png $B/index.apple-touch-icon.png $B/index.png .

python3 - <<'P'
s=open('/home/claude/artifact_web/index.html').read()
def r(a,b):
    global s; assert s.count(a)>=1,a[:60]; s=s.replace(a,b)
r('<html lang="en">','<html lang="pt-BR">')
r('<title>Boteco Simulator - protótipo de teste</title>','<title>Boteco Simulator: que figura do bairro é você?</title>\n<link rel="artifact-thumbnail" href="thumb.jpg">\n<meta name="description" content="O RPG da vida real brasileira. Jogue de graça no celular e descubra que figura do bairro é você.">')
import re
s=re.sub(r'<meta name="claude:search"[^>]*>','<meta name="claude:search" content="Demo grátis do Boteco Simulator, comédia brasileira em pixel art para celular: engane o cobrador da pensão, confira a mercadoria do Tico e bote o Del Rey pra andar.">',s)
r('<script>\n(function(){var of','<script>window.DEMO_LINK="https://claude.ai/artifact/JvwpaDdDpSSMyfYqJ6TZZg";</script>\n<script>\n(function(){var of')
s=re.sub(r'"fileSizes":\{[^}]*\}','"fileSizes":{"index.pck":%d,"index.wasm":%d}'%(__import__('os').path.getsize('/home/claude/boteco-simulator/build/web_demo/index.pck'),__import__('os').path.getsize('/home/claude/boteco-simulator/build/web_demo/index.wasm')),s)
r('	<body>\n','''	<body>
<style>
#abre{position:fixed;inset:0;z-index:5;background:#211c19 url(capa.jpg) center/cover;display:flex;flex-direction:column;justify-content:flex-end;align-items:center;font-family:'Trebuchet MS',Verdana,sans-serif;color:#fff4dc;text-align:center}
#abre div{background:rgba(24,12,8,.82);width:100%;padding:14px 16px 18px;box-sizing:border-box;font-size:17px;line-height:1.35}
#abre b{color:#ffc93c}
#vira{position:fixed;inset:0;z-index:6;background:#211c19;color:#fff4dc;display:none;flex-direction:column;justify-content:center;align-items:center;text-align:center;font:19px/1.4 'Trebuchet MS',Verdana,sans-serif;padding:24px;box-sizing:border-box}
#vira button{margin-top:18px;font:bold 18px 'Trebuchet MS',Verdana,sans-serif;background:#f0a030;color:#2a130a;border:0;border-bottom:5px solid #a8641a;border-radius:12px;padding:13px 20px}
#vira button+button{background:none;border:0;color:#cbb898;font-weight:normal;font-size:16px;text-decoration:underline}
#vira i{display:block;width:44px;height:76px;border:5px solid #ffc93c;border-radius:9px;margin-bottom:22px;animation:g 2.2s infinite}
@keyframes g{0%,25%{transform:rotate(0)}60%,100%{transform:rotate(90deg)}}
@media (prefers-reduced-motion:reduce){#vira i{animation:none;transform:rotate(90deg)}}
</style>
<div id="abre"><div><b id="frase">Abrindo o boteco...</b><br><span id="pct">0%</span></div></div>
<div id="vira"><i></i>Vire o celular de lado.<br>O boteco é largo.<button id="cheia">Abrir em tela cheia</button><button id="assim">Jogar assim mesmo</button></div>
<script>
(function(){var F=["Abrindo o boteco...","Limpando o balcão com o mesmo pano de sempre...","Escondendo a caderneta do fiado...","Tirando o cachorro de cima da mesa...","Botando água na pinga...","Procurando a chave 13..."],i=0,el=document.getElementById('frase');
var tm=setInterval(function(){i=(i+1)%F.length;el.textContent=F[i];},2600);
window.abrePct=function(p){document.getElementById('pct').textContent=Math.round(p*100)+'%';};
window.abreFim=function(){clearInterval(tm);document.getElementById('abre').remove();};
var v=document.getElementById('vira'),nao=false;function q(){v.style.display=(!nao&&innerHeight>innerWidth&&innerWidth<700)?'flex':'none';}
addEventListener('resize',q);q();
document.getElementById('assim').onclick=function(){nao=true;q();};
document.getElementById('cheia').onclick=function(){var d=document.documentElement,f=d.requestFullscreen||d.webkitRequestFullscreen;if(!f){nao=true;q();return;}
 try{Promise.resolve(f.call(d)).then(function(){return screen.orientation.lock('landscape');}).catch(function(){});}catch(e){}};
})();
</script>
''')
r("statusProgress.value = current;","statusProgress.value = current; if (window.abrePct) abrePct(Math.min(1, current / total));")
r("			setStatusMode('hidden');\n			const sons","			setStatusMode('hidden'); abreFim(); if (window.demoMarca) demoMarca('carregou');\n			const sons")
r("		console.error(err);","		console.error(err); if (window.abreFim && document.getElementById('abre')) abreFim();")
r("An unknown error occurred.","O boteco não abriu. Recarregue a página.")
open('index.html','w').write(s)
P
python3 - <<'P'
from PIL import Image
k=Image.open('/home/claude/boteco-simulator/game/assets/ui/title_keyart.png').convert('RGB'); print(k.size)
def cob(w,h,ky=.3):
    r=max(w/k.width,h/k.height); i=k.resize((round(k.width*r),round(k.height*r)),0); x=(i.width-w)//2; y=int((i.height-h)*ky); return i.crop((x,y,x+w,y+h))
cob(1200,630).save('thumb.jpg',quality=86); cob(1280,720).save('capa.jpg',quality=80)
P
ls -la
