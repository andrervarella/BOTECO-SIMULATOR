# Regera a lista do Álbum de Causos a partir dos desfecho("...") do código. Rodar da pasta game/scripts.
import re,glob
s=open('album.gd').read()
tit=[]
for f in sorted(glob.glob('**/*.gd',recursive=True)):
    if f=='album.gd': continue
    for m in re.finditer(r'desfecho\(\s*"([^"%]+)"',open(f).read()):
        if m.group(1) not in tit: tit.append(m.group(1))
a=s.index('const TITULOS := ['); b=s.index('\n]',a)
s=s[:a]+'const TITULOS := [\n'+'\n'.join('\t"%s",'%t for t in tit)+s[b:]
open('album.gd','w').write(s); print(len(tit),'causos')
