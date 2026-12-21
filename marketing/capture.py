import asyncio, http.server, threading, functools, os, sys
from playwright.async_api import async_playwright
ROOT='/home/claude/repo/build/web'
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self,*a): pass
threading.Thread(target=lambda: http.server.ThreadingHTTPServer(('127.0.0.1',8766),functools.partial(H,directory=ROOT)).serve_forever(),daemon=True).start()
SCENES={
 'espa': ('?cena=espauto', [('w',5000),('rec',16000)]),
 'esp': ('?cena=espetinho', [('w',6000),('rec_hold','d',2600),('rec',1800),('rec_hold','d',2200),('rec',2000)]),
 'cot': ('?cena=cotinha', [('w',9000),('rec',3000)]),
 'pen': ('?cena=pensao', [('w',9000),('rec',2500)]),
 'title': ('', [('w',9000),('rec',4500)]),
 'bike': ('?cena=bike', [('w',9000),('rec_hold','d',4000)]),
 'escolha': ('?cena=escolha', [('w',10000),('rec',3500)]),
 'fuga': ('?cena=fuga', [('w',3000),('rec',9000)]),
 'truco': ('?cena=truco', [('w',9000),('rec',4500)]),
 'fim': ('?cena=fim', [('w',11000),('rec',4000)]),
 'brasa': ('?cena=brasauto', [('w',7000),('rec',6000)]),
 'danca': ('?cena=dancauto', [('w',8000),('rec',6000)]),
 'caminho': ('?cena=caminhoauto', [('w',7000),('rec',6000)]),
 'mapa': ('?cena=mapa', [('w',9000),('rec',2500)]),
 'ze': ('?cena=zemaria', [('w',9000),('rec',3000)]),
 'oficina': ('?cena=oficina', [('w',9000),('rec',3500)]),
 'atender': ('?cena=atender', [('w',9000),('rec',4000)]),
 'sinuca': ('?cena=sinuca', [('w',9000),('rec',4000)]),
 'primas': ('?cena=primas', [('w',10000),('rec',3000)]),
 'obra': ('?cena=obra', [('w',10000),('rec',2500)]),
 'tijolo': ('?cena=tijoloauto', [('w',3500),('rec',7000)]),
 'expedito': ('?cena=expedito', [('w',10000),('rec',3000)]),
 'zebar': ('?cena=zebar', [('w',9000),('rec',3000)]),
 'conserto': ('?cena=conserto', [('w',7000),('rec_tap','Space',6000)]),
 'prefeito': ('?cena=prefeito', [('w',9000),('rec',3000)]),
 'loucogen': ('?cena=loucogen', [('w',9000),('rec',3000)]),
 'louconel': ('?cena=louconel', [('w',9000),('rec',3000)]),
 'firmino1': ('?cena=firmino1', [('w',9000),('rec',2500)]),
 'goleiro': ('?cena=goleiro', [('w',7000),('rec',6000)]),
 'penalti': ('?cena=penalti', [('w',7000),('rec',6000)]),
 'camptruco': ('?cena=camptruco', [('w',9000),('rec',3500)]),
 'vt_tico': ('?cena=vt_tico', [('w',3800),('rec',11000)]),
 'vt_dirceu': ('?cena=vt_dirceu', [('w',3800),('rec',11000)]),
 'vt_cicero': ('?cena=vt_cicero', [('w',3800),('rec',11000)]),
 'tico_d': ('?cena=tico', [('w',9000),('rec',3000)]),
 'dirceu_d': ('?cena=dirceu', [('w',9000),('rec',3000)]),
 'cicero_d': ('?cena=cicero', [('w',9000),('rec',3000)]),
 'evcamp': ('?cena=evcamp', [('w',7000),('rec',6000)]),
}
async def run(name):
    q,steps=SCENES[name]
    async with async_playwright() as p:
        b=await p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--autoplay-policy=no-user-gesture-required','--mute-audio'])
        pg=await b.new_page(viewport={'width':960,'height':540},device_scale_factor=1)
        await pg.goto('http://127.0.0.1:8766/index.html'+q)
        out=f'/home/claude/trailer/cap/{name}'
        os.makedirs(out,exist_ok=True)
        n=0
        for st in steps:
            if st[0]=='w': await pg.wait_for_timeout(st[1])
            else:
                dur=st[-1]
                if st[0]=='rec_hold': await pg.keyboard.down(st[1])
                tap=0
                t0=asyncio.get_event_loop().time()
                while asyncio.get_event_loop().time()-t0 < dur/1000:
                    await pg.screenshot(path=f'{out}/{n:04d}.jpg',type='jpeg',quality=90); n+=1
                    if st[0]=='rec_tap':
                        tap+=1
                        if tap%4==0: await pg.mouse.click(480,300)
                if st[0]=='rec_hold': await pg.keyboard.up(st[1])
        el=asyncio.get_event_loop().time()
        print(name,n,'frames')
        await b.close()
for s in sys.argv[1:]: asyncio.run(run(s))
