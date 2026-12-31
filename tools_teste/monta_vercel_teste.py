"""Link de TESTE do jogo inteiro na Vercel, com contador. Uso: monta_vercel_teste.py <build WebArtifact> <pasta de saída> <endereço>
Passos contados (1 vez por visita): / abriu, /carregou, /jogou, /lugar-rua, /lugar-bar, /lugar-oficina, /lugar-casa. ?semconta não conta."""
import gzip, hashlib, json, os, pathlib, re, shutil, sys
B, S, URL = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]), sys.argv[3].rstrip('/') + '/'
S.mkdir(parents=True, exist_ok=True)
for f in S.iterdir():
    if f.name != '.git': shutil.rmtree(f) if f.is_dir() else f.unlink()
(S / 'v').mkdir(); N = {}
for n in ('index.pck', 'sons.pck', 'index.wasm'):
    b = gzip.compress((B / n).read_bytes(), 9, mtime=0); N[n] = f'v/{hashlib.sha256(b).hexdigest()[:10]}.{n}.gz'; (S / N[n]).write_bytes(b); assert len(b) < 98e6
for n in ('index.js', 'index.audio.worklet.js', 'index.audio.position.worklet.js', 'index.icon.png', 'index.apple-touch-icon.png', 'index.png'): shutil.copy2(B / n, S / n)
h = (B / 'index.html').read_text()
def r(a, b):
    global h; assert h.count(a) == 1, a; h = h.replace(a, b)
h = h.replace('<html lang="en">', '<html lang="pt-BR">'); h = re.sub(r'<title>.*?</title>', '<title>[TESTE] Boteco Simulator</title>', h)
r('<head>', '''<head>
<meta name="robots" content="noindex"><meta name="description" content="Versão de TESTE do Boteco Simulator. Ainda em construção.">
<script>
window.va=window.va||function(){(window.vaq=window.vaq||[]).push(arguments)};
(function(){var f={};window.testeMarca=function(p){if(f[p])return;f[p]=1;try{window.va('pageview',{path:'/'+p,route:'/'+p});}catch(e){}};
if(/[?&]semconta/.test(location.search))window.va('beforeSend',function(){return null;});})();
(function(){var of=window.fetch.bind(window),N=%s;
function abre(n,tipo){return of(N[n]).then(function(r){if(!r.ok)throw new Error(n);return r.blob();}).then(function(b){return new Response(b.stream().pipeThrough(new DecompressionStream('gzip')),{headers:{'Content-Type':tipo}});});}
window.fetch=function(u,i){var s=(typeof u==='string')?u:((u&&u.url)||'');for(var n in N)if(new RegExp(n.replace('.','\\\\.')+'(\\\\?|$)').test(s))return abre(n,n==='index.wasm'?'application/wasm':'application/octet-stream');return of(u,i);};})();
</script>
<script defer src="/_vercel/insights/script.js"></script>
<style>#selo{position:fixed;left:50%%;bottom:4px;transform:translateX(-50%%);z-index:9;pointer-events:none;font:700 10px sans-serif;color:#fff4dc;background:rgba(140,30,24,.75);padding:2px 8px;border-radius:6px}</style>''' % json.dumps(N))
r('<canvas id="canvas">', '<div id="selo">VERSÃO DE TESTE</div>\n\t\t<canvas id="canvas">')
r("setStatusMode('hidden');\n\t\t}, displayFailureNotice", "setStatusMode('hidden');\n\t\t\ttesteMarca('carregou');\n\t\t\tfetch('sons.pck').then((r) => r.arrayBuffer()).then((b) => engine.copyToFS('/tmp/sons.pck', b));\n\t\t}, displayFailureNotice")
(S / 'index.html').write_text(h)
(S / 'vercel.json').write_text(json.dumps({'framework': None, 'installCommand': '', 'buildCommand': '', 'outputDirectory': '.', 'headers': [{'source': '/v/(.*)', 'headers': [{'key': 'Cache-Control', 'value': 'public, max-age=31536000, immutable'}]}, {'source': '/(.*)', 'headers': [{'key': 'X-Robots-Tag', 'value': 'noindex'}, {'key': 'X-Content-Type-Options', 'value': 'nosniff'}]}]}, indent=1))
(S / 'LEIA.md').write_text('# TESTE do Boteco Simulator (arquivos prontos)\nGerado por `tools_teste/monta_vercel_teste.py`. Não editar aqui.\n')
print(sum(f.stat().st_size for f in S.rglob('*') if f.is_file() and '.git' not in f.parts) // 1024, 'KB', N)
