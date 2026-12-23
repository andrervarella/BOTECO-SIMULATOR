# página local: baixa sons.pck depois que o jogo abriu e entrega pro Godot
p='/home/claude/boteco-simulator/build/web_art/index.html'; s=open(p).read()
if 'sons.pck' not in s:
    s=s.replace("setStatusMode('hidden');\n\t\t}, displayFailureNotice","setStatusMode('hidden');\n\t\t\tfetch('sons.pck').then((r) => r.arrayBuffer()).then((b) => engine.copyToFS('/tmp/sons.pck', b));\n\t\t}, displayFailureNotice"); assert 'sons.pck' in s; open(p,'w').write(s)
