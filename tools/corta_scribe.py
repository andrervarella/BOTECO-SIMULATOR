#!/usr/bin/env python3
"""corta_scribe.py AUDIO.mp3 TRANSCRICAO.json MANIFESTO.json PID
Corta uma gravação em lote (falas separadas por linha em branco) usando os tempos de palavra
da transcrição. Alinha o texto pedido com o transcrito (difflib), então tolera palavras trocadas.
Saída: game/assets/audio/vox/<pid>/<chave>.ogg + relatório de cada fala (texto x transcrito)."""
import json,sys,subprocess,unicodedata,difflib,os
aud,tr,man,pid=sys.argv[1:5]
def n(x): return ''.join(c for c in unicodedata.normalize('NFD',x.lower()) if c.isalnum())
d=json.load(open(tr)); T=d['transcripts'][0]
ws=[w for w in T['words'] if w.get('type')=='word' and n(w['text'])]
lines=[x for x in json.load(open(man)) if x['pid']==pid]
ptok=[]; owner=[]
for i,x in enumerate(lines):
    for t in x['text'].split():
        if n(t): ptok.append(n(t)); owner.append(i)
wt=[n(w['text']) for w in ws]
sm=difflib.SequenceMatcher(None,ptok,wt,autojunk=False)
mp={}
for a,b,size in sm.get_matching_blocks():
    for k in range(size): mp[a+k]=b+k
out=f'/home/claude/repo/game/assets/audio/vox/{pid}'; os.makedirs(out,exist_ok=True)
ok=0
for i,x in enumerate(lines):
    idx=[mp[j] for j in range(len(ptok)) if owner[j]==i and j in mp]
    tot=sum(1 for o in owner if o==i)
    if not idx: print('SEM ALINHAMENTO',x['key']); continue
    f,l=min(idx),max(idx)
    a=max(0,ws[f]['start']-0.08); b=ws[l]['end']+0.25
    if l+1<len(ws): b=min(b,ws[l+1]['start']-0.03)
    if f>0: a=max(a,ws[f-1]['end']+0.02)
    subprocess.run(['ffmpeg','-loglevel','error','-y','-ss',f'{a:.3f}','-to',f'{b:.3f}','-i',aud,'-ac','1','-ar','24000','-c:a','libvorbis','-q:a','1',f'{out}/{x["key"]}.ogg'],check=True)
    cob=len(idx)/tot
    print(f'{x["key"]:22s} {cob:4.0%} {b-a:5.1f}s |', ' '.join(w['text'] for w in ws[f:l+1])[:90])
    ok+=1
print('cortadas',ok,'de',len(lines))
