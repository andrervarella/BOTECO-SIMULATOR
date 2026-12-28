class_name Pc
## VERSÃO DE PC (27/12/2026): troca os textos de toque por mouse e teclado. No celular nada muda.
## Ligado sozinho em Windows/Linux/Mac; no navegador só com ?pc=1 (pra testar).

static var _on := -1
static func on() -> bool:
	if _on < 0:
		_on = 1 if (OS.has_feature("windows") or OS.has_feature("linux") or OS.has_feature("macos")) and not OS.has_feature("web") else 0
		if OS.has_feature("web") and String(JavaScriptBridge.eval("location.search")).contains("pc=1"): _on = 1
		if "--celular" in OS.get_cmdline_user_args(): _on = 0
	return _on == 1

## ?robo=1 (só na web): o jogo se joga sozinho, no ritmo normal, pra tirar foto e filmar.
static var _foto := -1
static func foto() -> bool:
	if _foto < 0: _foto = 1 if OS.has_feature("web") and String(JavaScriptBridge.eval("location.search")).contains("robo=1") else 0
	return _foto == 1

## Frases que mudam inteiras (as de dois dedos viram teclas).
const FRASE := {
	"PASSO NOVO: DESLIZE O DEDO E GIRE!": "PASSO NOVO: ARRASTE O MOUSE PRO LADO E GIRE!", "PASSO NOVO: OS DOIS POLEGARES JUNTOS!": "PASSO NOVO: AS DUAS SETAS JUNTAS!",
	"SEGURE o polegar direito pra empinar": "SEGURE ESPAÇO pra empinar. B buzina.", "POLEGARES: esquerda, direita, esquerda, direita!": "SETAS: esquerda, direita, esquerda, direita!",
	"DESLIZE PRA CIMA pra pular!": "ESPAÇO pra pular!", "DOIS POLEGARES: suba e desça cada mão": "W e S: mão esquerda. SETAS: mão direita",
	"SEGURE a carcaça com um dedo": "SEGURE ESPAÇO pra firmar a carcaça", "ARRASTE a peça com o OUTRO dedo": "ARRASTE a peça com o MOUSE",
	"Um polegar de cada lado: SEGURE os dois!": "SEGURE A e D: um braço em cada brigão!", "SEGURA o espeto com um dedo e VIRA com o outro!": "SEGURE o espeto com o mouse e vire com ESPAÇO!",
	"Não solta! SEGURA com um dedo e toca com o OUTRO pra virar.": "Não solta! SEGURE e aperte ESPAÇO pra virar.", "DOIS POLEGARES: desçam JUNTOS, régua reta": "SETA PRA BAIXO e S juntas: régua reta",
	"DOIS FUROS! Segure os DOIS polegares JUNTOS!": "DOIS FUROS! Segure A e L JUNTOS!", "BOMBEIE: polegar esquerdo pra cima e pra baixo": "BOMBEIE: W e S, ou o mouse pra cima e pra baixo",
	"GIRE O DEDO EM CÍRCULO e SOLTE com o aro em cima do bicho": "GIRE O MOUSE (botão apertado) ou SEGURE ESPAÇO, e SOLTE em cima do bicho", "DESLIZE RÁPIDO PRA PUXAR!": "ARRASTE ou bata ESPAÇO pra PUXAR!",
	"Ande com o dedo na esquerda. Perto das coisas, aperte o botão da direita.": "Ande com WASD ou as setas. Perto das coisas, aperte E ou ENTER.", "Corre atrás dele! O dedo na esquerda anda.": "Corre atrás dele! WASD ou as setas andam.",
	"Toque no lado do sapato quando ele encostar no tablado!": "Aperte a SETA do lado do sapato quando ele encostar no tablado!",
	"ele corre pro seu dedo  •  solte no esconderijo": "ele corre pra onde você clicar  •  solte no esconderijo", "TOQUE PRA SOLTAR O TIJOLO": "CLIQUE PRA SOLTAR O TIJOLO",
	"ARRASTE pra correr. Jogue o Naldo pela PORTA!": "SETAS ou mouse pra correr. Jogue o Naldo pela PORTA!",
	"ESFREGUE pros lados": "SETAS: esquerda e direita", "DESLIZE pra cima": "SETA pra cima", "DESLIZE pra baixo": "SETA pra baixo", "SEGURE parado": "SEGURE ESPAÇO", "TOQUE": "ESPAÇO",
}
## Tecla de cada botão redondo que no celular é de polegar.
const TECLA := {"TAPAR": "ESPAÇO", "BUZINA": "B", "ESQ": "SETA ESQ", "DIR": "SETA DIR", "MACACO": "W e S", "VIRA": "ESPAÇO", "SEGURE": "ESPAÇO"}
static func tecla(ci: CanvasItem, c: Vector2, k: String) -> void:
	if not on() or k == "": return
	var f := ThemeDB.fallback_font; var w := maxf(24.0, f.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 12.0); var r := Rect2(c.x - w / 2.0, c.y - 11.0, w, 20.0)
	ci.draw_rect(r.grow_individual(1.5, 1.5, 1.5, 4.5), Color("2a130a")); ci.draw_rect(r, Color("e9dcc0")); ci.draw_rect(Rect2(r.position.x, r.end.y, w, 3), Color("a8895c"))
	ci.draw_string(f, Vector2(c.x - w / 2.0 + 6.0 + maxf(0.0, (w - 12.0 - f.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x) / 2.0), c.y + 4.0), k, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("3a2012"))
const TROCA := [["TOQUE RÁPIDO", "CLIQUE RÁPIDO"], ["TOQUE PARA", "CLIQUE PARA"], ["TOQUE", "CLIQUE"], ["Toque", "Clique"], ["toque ", "clique "], ["O DEDO", "O MOUSE"], ["DESLIZE", "ARRASTE"], ["Deslize", "Arraste"], ["Desliza ", "Arrasta "],
	["seu dedo", "seu mouse"], ["o dedo", "o mouse"], ["toca nele", "clica nele"], ["com um mouse", "com o mouse"]]
static func t(s: String) -> String:
	if not on() or s == "": return s
	if FRASE.has(s): return FRASE[s]
	for x in TROCA: s = s.replace(x[0], x[1])
	return s

## Como se joga cada minigame no PC (o cartão "PRIMEIRA VEZ").
const COMO := {
	"sinuca": "Puxe o mouse pra TRÁS com o botão apertado, como estilingue, e SOLTE. A direção é a mira; a força certa é a faixa verde.",
	"penalti": "ARRASTE o mouse da bola pro canto do gol. Rápido, a bola sobe; em curva, ela sai com efeito.",
	"conserto": "SEGURE A pra firmar o motor no verde. L puxa a chave. Fora do verde esquenta e estoura: segure A e L juntos pra tampar os furos.",
	"brasa": "SEGURE o espeto com o mouse e aperte ESPAÇO pra virar (ou vire direto nas teclas 1 a 4). No ponto dos dois lados, arraste pro prato. O Fiado apareceu? Clique nele.",
	"fuga": "CLIQUE onde o Adilson deve ir. Solte em cima de um esconderijo pra se esconder. Pegue suas 3 coisas fora da luz e saia pela ESQUERDA.",
	"pensao": "Escolha rápido um disfarce que COMBINE com o lugar. Quando a mosca pousar no nariz, CLIQUE no verde pra não se mexer.",
	"apartar": "A e D SEGURAM os brigões, um de cada lado. Quem armar o soco, CLIQUE quando o anel ficar verde. Cadeira voando? Clique nela.",
	"balcao": "O balão mostra o pedido. Clique no isopor, na pinga, na estufa ou na churrasqueira e ARRASTE até o freguês. Garrafa: arraste pra BAIXO e solte na linha verde.",
	"cobrador": "As SETAS são as pernas: esquerda, direita, esquerda, direita. Repetiu a mesma, tropeça. ESPAÇO pula.",
	"grau": "SEGURE ESPAÇO pra empinar e SOLTE pra descer: fique no VERDE. Lombada se passa com a roda no alto. Gato na frente? B buzina.",
	"bandeja": "W e S mexem a mão esquerda; as SETAS, a direita. Deixe a bandeja reta. Apareceu a mão do Genivaldo? LEVANTE as duas.",
	"chorar": "ARRASTE o 7 pro lado, devagar, pra ver a carta de trás. Alguém espiou? SEGURE ESPAÇO pra TAPAR. Depois decida: truco ou correr.",
	"pneu": "W e S bombeiam o macaco: não deixe baixar. Gire o MOUSE em círculo pra soltar e apertar. Parafuso caiu? CLIQUE nele.",
	"massa": "PUXE o mouse pra cima e SOLTE: quanto mais longo, mais alto a massa vai. Depois passe a régua: S e SETA PRA BAIXO juntas.",
	"bancada": "SEGURE ESPAÇO pra firmar a carcaça e ARRASTE a peça com o mouse: SOLTE no encaixe quando ela ficar reta (verde).",
	"danca": "SETAS no lado do passo quando ele chegar no pé. Os outros passos aparecem um por vez.",
	"vassourada": "SETAS ou mouse pra correr com o Osvaldo. Perto do Naldo ele bate sozinho, e o Naldo voa pro lado contrário: mande ele pela PORTA antes da música acabar.",
	"janela": "SEGURE o botão do mouse pra abrir a cortina e leve o binóculo até quem tá FALANDO. Alguém olhou pra janela? SOLTE! O que você perder, a Dona Cotinha entende tudo errado.",
	"moeda": "Escolha cara ou coroa. SEGURE A pra tirar a nota da boca do Fiado, arraste o mouse pra girar a moeda e CLIQUE pra bater a mão quando o seu lado estiver de frente. Demorou demais, ela deita e é do Nelsinho.",
	"goleiro": "Leve o mouse com o botão apertado e bote a CARA do Genivaldo na frente da bola.",
	"equilibra": "Arraste o mouse, ou use A e D, pra deixar o Adilson bem embaixo da pilha. Torceu demais, cai garrafa. E garrafa quebrada sai do seu bolso.",
	"laco": "GIRE O MOUSE com o botão apertado, ou SEGURE ESPAÇO: quanto mais, mais longe vai. SOLTE com o aro em cima do bicho e bata ESPAÇO pra puxar. O Fiado não!",
	"passinho": "Guarde a ordem e repita. Limpa o vidro: esquerda e direita. Puxa a cueca: pra cima. Pisa na barata: ESPAÇO. Segura o ônibus: SEGURE ESPAÇO. Catou a moeda: pra baixo.",
}
static func como(mk: String, txt: String) -> String: return String(COMO.get(mk, t(txt))) if on() else txt
