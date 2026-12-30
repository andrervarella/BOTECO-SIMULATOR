extends RefCounted
## EXPERIÊNCIA DE VENDA (29/12/2026, pedido do André): só existe na branch experiencia/venda e só liga com a feature
## "venda" (ou --venda / ?venda=1). NADA AQUI COBRA NINGUÉM: a compra é de mentira e fica guardada só no aparelho.
## Regra da casa: comprou o jogo, a história inteira é da pessoa. Extra é coisa fechada e à parte. Nada de vantagem paga,
## moeda do jogo por dinheiro, caixa surpresa, contagem regressiva ou espera.

const ARQ := "user://boteco_venda_teste.json"
const PRODUTOS := {
	"jogo": {"nome": "O jogo completo", "preco": 19.90, "icone": "embrulho", "desc": "A semana inteira pra salvar o bar, todos os finais e jogar de novo com o seu título. Paga uma vez só."},
	"genivaldo": {"nome": "Um dia na pele do Genivaldo", "preco": 7.90, "icone": "chinelo", "desc": "Você acorda no chão do bar, de um chinelo só, com um rolo de dinheiro no bolso. O que foi que eu fiz ontem?"},
	"flip": {"nome": "Fliperama do Boteco", "preco": 7.90, "icone": "fliperama", "desc": "Todos os minigames pra jogar a hora que quiser. Nove valem recorde e desafio pros amigos. Três já são de graça."},
	"casa": {"nome": "Casa e Carro do Patrão", "preco": 9.90, "icone": "leao", "desc": "8 enfeites pra casa do Adilson e 5 pinturas pro carro. Não ajuda em nada. Só humilha o vizinho."},
	"pacote": {"nome": "Pacote Dono da Rua", "preco": 34.90, "icone": "trono", "desc": "Tudo da prateleira de uma vez."}}
const ORDEM := ["jogo", "pacote", "genivaldo", "flip", "casa"]

const ENFEITES := {      # nome, posição no pé da casa (pixels da arte), tamanho
	"leao": ["Leão de portão", Vector2(8, 5), 0.7], "anao": ["Anão do Unidos", Vector2(-62, 6), 0.62], "flamingo": ["Flamingo chique", Vector2(-88, 3), 0.7],
	"piscina": ["Piscina de mil litros", Vector2(-122, 8), 0.95], "trono": ["Trono de plástico", Vector2(74, 5), 0.68], "casinha": ["Casinha do Fiado", Vector2(116, 6), 0.9],
	"bandeirinha": ["Bandeirinha o ano todo", Vector2(-20, -62), 1.0], "parabolica": ["Parabólica com bombril", Vector2(-58, -108), 0.62]}
const PINTURAS := {"": "Bege original", "vermelho": "Vermelho boteco", "azul": "Azul piscina", "verde": "Verde Vardeci", "rosa": "Rosa Sandra Furacão", "roxo": "Roxo sofrência"}

## Minigames que dão pontos (até uns 1000) e por isso valem recorde e desafio.
const PONTUA := {"espetinho": "Espetinho com o Fiado", "goleiro": "Goleiro Genivaldo", "janela": "Olho na janela", "brasa": "Bico na brasa", "grau": "Grau com a marmita",
	"passinho": "Passinho do Rubão", "balcao": "Balcão do Osvaldo", "penalti": "Pênalti", "danca": "Baile"}
const RAPIDO := ["espetinho", "penalti"]      # acabam ao bater a meta: a rapidez desempata
const GRATIS := ["espetinho", "goleiro", "janela"]
const APELIDOS := ["O Caloteiro", "A Fofoqueira", "O Patrão", "O Pé de Cana", "A Braba", "O Enrolado", "O Sem Futuro", "A Dona do Bar"]

static var _on := -1
static func on() -> bool:
	if _on < 0:
		_on = 1 if OS.has_feature("venda") or "--venda" in OS.get_cmdline_user_args() else 0
		if OS.has_feature("web") and "venda=1" in busca(): _on = 1
	return _on == 1
static func busca() -> String:
	if not OS.has_feature("web"): return ""
	var q = JavaScriptBridge.eval("location.search")
	return q if typeof(q) == TYPE_STRING else ""

# ------------------------------------------------------------------ O QUE A PESSOA TEM (só no aparelho)
static var _d := {}
static func dados() -> Dictionary:
	if _d.is_empty():
		_d = {"tem": [], "enf": [], "pint": "", "rec": {}, "ap": 0, "geni": {}, "viu": []}
		if FileAccess.file_exists(ARQ):
			var j = JSON.parse_string(FileAccess.get_file_as_string(ARQ))
			if j is Dictionary: _d.merge(j, true)
	return _d
static func grava() -> void:
	var f := FileAccess.open(ARQ, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(dados()))
static func tem(p: String) -> bool: return p in dados()["tem"] or "pacote" in dados()["tem"]
static func compra_de_mentira(p: String) -> void:
	if not p in dados()["tem"]: dados()["tem"].append(p)
	if p in ["casa", "pacote"] and dados()["enf"].is_empty(): dados()["enf"] = ["leao", "flamingo", "bandeirinha"]
	grava()
static func zera() -> void: _d = {}; DirAccess.remove_absolute(ARQ); dados()
static func brl(p: String) -> String: return GS.brl(preco(p))
## Pacote desconta o que a pessoa já levou: ninguém paga duas vezes pela mesma coisa.
static func preco(p: String) -> float:
	var x := float(PRODUTOS[p]["preco"])
	if p == "pacote": for q in PRODUTOS: if q != "pacote" and q in dados()["tem"]: x -= float(PRODUTOS[q]["preco"])
	return x
static func avulso() -> float:
	var s := 0.0
	for p in PRODUTOS: if p != "pacote" and not tem(p): s += float(PRODUTOS[p]["preco"])
	return s

# ------------------------------------------------------------------ CASA E CARRO
static func enfeita(casa: Node2D, quais = null) -> void:
	for c in casa.get_children(): if String(c.name).begins_with("enf_"): c.name = "x"; c.queue_free()
	if quais == null: quais = dados()["enf"] if on() and tem("casa") else []
	for e in quais:
		if not ENFEITES.has(e): continue
		var s := Sprite2D.new(); s.name = "enf_" + e; s.texture = load("res://assets/venda/%s.png" % e); s.centered = false
		s.offset = Vector2(-32, -62); s.position = ENFEITES[e][1]; s.scale = Vector2.ONE * float(ENFEITES[e][2])
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; casa.add_child(s)
static func carro_tex() -> Texture2D:
	var p: String = String(dados()["pint"]) if on() and tem("casa") else ""
	return load("res://assets/venda/carro_%s.png" % p) if p != "" and PINTURAS.has(p) else load("res://assets/props/delrey.png")

# ------------------------------------------------------------------ FLIPERAMA: PONTOS E DESAFIO
static func pontos(mk: String, r: Dictionary) -> int:
	var v := 0.0
	match mk:
		"espetinho": v = float(r.get("got", 0)) * 150.0
		"goleiro": v = float(r.get("defesas", 0)) * 150.0
		"janela": v = float(r.get("score", 0)) * 110.0 - float(r.get("pegos", 0)) * 40.0
		"brasa": v = float(r.get("served", 0)) * 60.0 + float(r.get("perfect", 0)) * 60.0 - float(r.get("burnt", 0)) * 40.0
		"grau": v = float(r.get("marmitas", 0)) * 200.0 + float(r.get("emocao", 0)) * 400.0 - float(r.get("tombos", 0)) * 50.0
		"passinho": v = float(r.get("score", 0)) * 200.0 + float(r.get("vidas", 0)) * 100.0
		"balcao": v = float(r.get("ok", 0)) * 100.0 + float(r.get("perfeitos", 0)) * 60.0
		"penalti": v = float(r.get("gols", 0)) * 200.0
		"danca": v = float(r.get("pontos", 0))
	if mk in RAPIDO and r.get("win", false): v += clampf(300.0 - 3.0 * float(r.get("seg", 100.0)), 0.0, 300.0)
	return maxi(0, int(round(v)))
static func recorde(mk: String) -> int: return int(dados()["rec"].get(mk, 0))
static func marca_recorde(mk: String, p: int) -> bool:
	if p <= recorde(mk): return false
	dados()["rec"][mk] = p; grava(); return true

## Código do desafio: minigame.pontos.apelido.sorteio (o sorteio deixa o jogo dos dois parecido).
static func codigo(mk: String, p: int, sorteio: int) -> String: return "%s.%d.%d.%d" % [mk, p, int(dados()["ap"]), sorteio]
static func le_codigo(c: String) -> Dictionary:
	var v := c.strip_edges().split(".")
	if v.size() != 4 or not PONTUA.has(v[0]): return {}
	for i in 3: if not v[i + 1].is_valid_int(): return {}
	return {"mk": v[0], "p": clampi(int(v[1]), 0, 99999), "ap": APELIDOS[posmod(int(v[2]), APELIDOS.size())], "s": absi(int(v[3])) % 100000}
static func desafio_do_link() -> Dictionary:
	var q := busca()
	return le_codigo(q.split("desafio=")[1].split("&")[0]) if "desafio=" in q else {}
static func manda_desafio(mk: String, p: int, sorteio: int) -> void:
	manda("Fiz %d pontos no %s do Boteco Simulator. DUVIDO você passar! Abre no celular, é de graça: " % [p, PONTUA[mk]], "?desafio=" + codigo(mk, p, sorteio))
## Abre o compartilhar do celular; se o navegador não deixar, copia o convite.
static func manda(txt: String, extra := "") -> void:
	if "venda=1" in busca() and not OS.has_feature("venda"): extra = "?venda=1" + extra.replace("?", "&")
	if not OS.has_feature("web"): print("CONVITE: ", txt, extra); return
	JavaScriptBridge.eval("window.__venda_ok='';(async function(t,x){var l=(window.VENDA_LINK||location.href.split('?')[0])+x;try{if(navigator.share){await navigator.share({text:t+l});window.__venda_ok='foi';return}}catch(e){if(e&&e.name==='AbortError'){window.__venda_ok='foi';return}}try{await navigator.clipboard.writeText(t+l);window.__venda_ok='copiou'}catch(e){window.__venda_ok='nao'}})(%s,%s)" % [JSON.stringify(txt), JSON.stringify(extra)], true)
static func resposta() -> String:
	if not OS.has_feature("web"): return "copiou"
	var r = JavaScriptBridge.eval("window.__venda_ok||''", true)
	return r if typeof(r) == TYPE_STRING else ""

# ------------------------------------------------------------------ FIM DA PARTE DE GRAÇA
## Chamado logo depois do aviso de despejo da terça. Só volta quando a pessoa "compra"; se ela sai, o jogo fica salvo ali.
static func trava(M) -> void:
	if not on() or tem("jogo"): return
	GS.save_game()
	if M.auto: print("TRAVA: fim da parte de graça"); compra_de_mentira("jogo"); return
	var l = load("res://scripts/venda/loja.gd").new(); l.M = M; l.modo = "acabou"
	M.touch.hide(); M.hud.hide(); M.overlay.add_child(l)
	await l.comprou
	l.queue_free(); M.touch.show(); M.hud.show(); Sfx.music("rua")
