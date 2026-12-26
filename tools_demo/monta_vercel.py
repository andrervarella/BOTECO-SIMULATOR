"""Demo pública na Vercel, com contador. Uso: python3 tools_demo/monta_vercel.py <pasta da demo empacotada> <pasta de saída> <endereço>
Parte da mesma demo do link do Claude (empacota_demo.sh) e troca só: arquivos em .gz puro (25% mais leves), cartão do zap e o contador."""
import base64, gzip, hashlib, json, pathlib, re, shutil, sys
E, S, URL = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]), sys.argv[3].rstrip('/') + '/'
S.mkdir(parents=True, exist_ok=True)
for f in S.iterdir():
    if f.name != '.git': shutil.rmtree(f) if f.is_dir() else f.unlink()
(S / 'v').mkdir(); nomes = {}
for n, partes in {'index.pck': ['index.pck.gz.b64.1.txt', 'index.pck.gz.b64.2.txt'], 'sons.pck': ['sons.pck.gz.b64.1.txt', 'sons.pck.gz.b64.2.txt'], 'index.wasm': ['index.wasm.gz.b64.txt']}.items():
    b = b''.join(base64.b64decode((E / p).read_text()) for p in partes); assert gzip.decompress(b)[:4] in (b'GDPC', b'\0asm'), n
    nomes[n] = f'v/{hashlib.sha256(b).hexdigest()[:10]}.{n}.gz'; (S / nomes[n]).write_bytes(b)      # nome muda quando o conteúdo muda: pode guardar no aparelho pra sempre
for f in ['index.js', 'index.audio.worklet.js', 'index.audio.position.worklet.js', 'index.icon.png', 'index.apple-touch-icon.png', 'index.png', 'capa.jpg']: shutil.copy2(E / f, S / f)
shutil.copy2(E / 'thumb.jpg', S / 'og.jpg')
h = (E / 'index.html').read_text()
def r(p, novo, flags=re.S):
    global h; h, n = re.subn(p, lambda m: novo, h, count=1, flags=flags); assert n == 1, p
r(r'<script>window\.DEMO_LINK=.*?</script>', f'''<script>window.DEMO_LINK="{URL}";
// contador anônimo (BF-DEC-046 do Fiado): cada passo vira uma "página" no painel da Vercel, uma vez por visita
window.va=window.va||function(){{(window.vaq=window.vaq||[]).push(arguments)}};
(function(){{var feitos={{}};function m(p){{if(feitos[p])return;feitos[p]=1;try{{window.va('pageview',{{path:'/'+p,route:'/'+p}});}}catch(e){{}}}}
window.demoMarca=m;if(/[?&]semconta/.test(location.search))window.va('beforeSend',function(){{return null;}}); // link?semconta: testes nossos não entram na conta
}})();</script>
<script defer src="/_vercel/insights/script.js"></script>''')
r(r'<script>\s*\(function\(\)\{var of=.*?</script>', '''<script>
(function(){var of=window.fetch.bind(window),N=%s;
function abre(n,tipo){return of(N[n]).then(function(r){if(!r.ok)throw new Error(n);return r.blob();}).then(function(b){return new Response(b.stream().pipeThrough(new DecompressionStream('gzip')),{headers:{'Content-Type':tipo}});});}
window.fetch=function(u,i){var s=(typeof u==='string')?u:((u&&u.url)||'');for(var n in N)if(new RegExp(n.replace('.','\\\\.')+'(\\\\?|$)').test(s))return abre(n,n==='index.wasm'?'application/wasm':'application/octet-stream');return of(u,i);};})();
</script>''' % json.dumps(nomes))
tit, desc = 'Que figura do bairro é você?', 'O RPG da vida real brasileira. Engana o cobrador, conserta o Del Rey e descobre quem tu é no bairro. De graça, no celular.'
r(r'<link rel="artifact-thumbnail".*?<meta name="claude:search".*?>', f'<meta name="description" content="{desc}"><meta name="theme-color" content="#211c19"><meta property="og:type" content="website"><meta property="og:url" content="{URL}"><meta property="og:title" content="{tit}"><meta property="og:description" content="{desc}"><meta property="og:image" content="{URL}og.jpg"><meta property="og:image:width" content="1200"><meta property="og:image:height" content="630"><meta property="og:locale" content="pt_BR"><meta name="twitter:card" content="summary_large_image">')
(S / 'index.html').write_text(h)
(S / 'vercel.json').write_text(json.dumps({'framework': None, 'installCommand': '', 'buildCommand': '', 'outputDirectory': '.', 'headers': [{'source': '/v/(.*)', 'headers': [{'key': 'Cache-Control', 'value': 'public, max-age=31536000, immutable'}]}, {'source': '/(.*)', 'headers': [{'key': 'X-Content-Type-Options', 'value': 'nosniff'}]}]}, indent=1))
(S / 'LEIA.md').write_text('# Demo pública do Boteco Simulator (arquivos prontos)\nGerado por `tools_demo/monta_vercel.py` na branch `prototype/vertical-slice`. Não editar aqui. Esta branch só guarda o que vai pro ar.\n')
print('total', sum(f.stat().st_size for f in S.rglob('*') if f.is_file() and '.git' not in f.parts) // 1024, 'KB', nomes)
