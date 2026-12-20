#!/bin/bash
# Gera as duas metades do pacote do artifact. O corte TEM que cair em múltiplo de 4 (base64), senão o jogo não abre.
cd /home/claude/repo/build/web_art && python3 - <<'PY'
import base64,gzip
raw=open('index.pck','rb').read()
d=base64.b64encode(gzip.compress(raw,9)).decode()
h=(len(d)//2)//4*4
a,b=d[:h],d[h:]
open('/home/claude/artifact_web/index.pck.gz.b64.1.txt','w').write(a); open('/home/claude/artifact_web/index.pck.gz.b64.2.txt','w').write(b)
assert gzip.decompress(base64.b64decode(a)+base64.b64decode(b))==raw
print('pacote ok',len(raw))
PY
