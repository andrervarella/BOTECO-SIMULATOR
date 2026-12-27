# Regera a lista do Álbum de Causos a partir dos desfecho("...") do código. Rodar da pasta game/scripts.
import re,glob
s=open('album.gd').read()
tit=[]
for f in sorted(glob.glob('**/*.gd',recursive=True)):
    if f=='album.gd': continue
    for m in re.finditer(r'desfecho\(\s*"([^"%]+)"',open(f).read()):
        if m.group(1) not in tit: tit.append(m.group(1))
# títulos que chegam por variável (Retornos etc.) não casam na busca acima: ficam enquanto o texto existir em algum script
antigos=re.findall(r'^\t"([^"]+)",',s[s.index('const TITULOS'):s.index('\n]',s.index('const TITULOS'))],re.M)
tudo='\n'.join(open(f).read() for f in glob.glob('**/*.gd',recursive=True) if f!='album.gd')
tit=[t for t in antigos if '"%s"'%t in tudo]+[t for t in tit if t not in antigos]
a=s.index('const TITULOS := ['); b=s.index('\n]',a)
s=s[:a]+'const TITULOS := [\n'+'\n'.join('\t"%s",'%t for t in tit)+s[b:]
open('album.gd','w').write(s); print(len(tit),'causos')
