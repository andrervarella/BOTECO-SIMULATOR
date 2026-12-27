extends Control
## A DESCULPA DO TONHÃO (refeito em 23/12/2026 a pedido do André): acontece na oficina, com os dois em cena.
## O cliente chega cobrando. Você escolhe o que o Tonhão vai dizer, e ELE DIZ (balão + voz + gesto).
## O cliente reage na cena e o olho da desconfiança vai fechando ou abrindo.
## Enquanto o cliente encara, o Tonhão sua frio: toque na gota pra enxugar antes que ele repare.
## Cada pedaço tem credibilidade (c) e absurdo (a); absurda demais vira lenda; repetida, o cliente lembra.

signal finished(result: Dictionary)

## [pedaço da frase, credibilidade, absurdo, voz, o que o Tonhão fala]
const CULPADO := [
	["da peça", 2, 0, "dc00", "Foi culpa da peça."], ["do fornecedor de São Paulo", 2, 1, "dc01", "Foi culpa do fornecedor de São Paulo."],
	["de Santo Expedito", 1, 2, "dc02", "Foi culpa de Santo Expedito."], ["do Fiado", 0, 3, "dc03", "Foi culpa do Fiado, o cachorro."],
	["do Adilson", 2, 1, "dc04", "Foi culpa do Adilson, ué."], ["da minha sogra", 1, 2, "dc05", "Foi culpa da minha sogra."],
	["do Vardeci", 2, 1, "dc06", "Foi culpa do Vardeci."], ["do governo", 1, 1, "dc07", "Foi culpa do governo."],
	["da Petrobras", 1, 2, "dc08", "Foi culpa da Petrobras."], ["do horóscopo", 0, 3, "dc09", "Foi culpa do horóscopo."],
]
const MOTIVO := [
	["que mandou tudo errado", 2, 0, "dm00", "É que mandou tudo errado."], ["que caiu no rio", 1, 2, "dm01", "É que caiu no rio."],
	["que tá presa na alfândega", 2, 1, "dm02", "É que tá presa na alfândega."], ["que o cachorro comeu", 0, 3, "dm03", "É que o cachorro comeu."],
	["que entrou de greve", 1, 2, "dm04", "É que entrou de greve."], ["que foi pro velório do Juvêncio", 1, 2, "dm05", "É que foi pro velório do Juvêncio."],
	["que tá de quarentena", 1, 2, "dm06", "É que tá de quarentena."], ["que sumiu no apagão de quarta", 1, 2, "dm07", "É que sumiu no apagão de quarta."],
	["que a Zuleide disse que hoje não pode", 0, 3, "dm08", "É que a Zuleide disse que hoje não pode."],
	["que veio com o manual em japonês", 1, 2, "dm09", "É que veio com o manual em japonês."], ["que o Firmino sentou em cima", 0, 3, "dm10", "É que o Firmino sentou em cima."],
]
const PRAZO := [
	["amanhã cedo", 2, 0, "dp00", "Fica pronto amanhã cedo."], ["depois do jogo", 1, 1, "dp01", "Fica pronto depois do jogo."],
	["quando chover", 0, 3, "dp02", "Fica pronto quando chover."], ["segunda sem falta", 2, 0, "dp03", "Fica pronto segunda, sem falta."],
	["antes do Natal (não disse qual)", 0, 3, "dp04", "Fica pronto antes do Natal. Não disse qual."],
	["quando o Adilson me pagar", 0, 3, "dp05", "Fica pronto quando o Adilson me pagar."],
	["hoje à noite, juro", 1, 1, "dp06", "Fica pronto hoje à noite, eu juro."], ["na lua cheia", 0, 3, "dp07", "Fica pronto na lua cheia."],
]
const ROTULO := ["DE QUEM É A CULPA?", "E O QUE ACONTECEU?", "FICA PRONTO QUANDO?"]
## o cliente: cobrança, desconfia, acreditou, não colou (vozes dr0 a dr3)
const CLI := {
	"beto": ["Tonhão, cadê o meu carro?", "Hum. Tá me achando com cara de otário?", "Tá bom. Ninguém inventa um negócio desse.", "Nem minha filha de seis anos cai nessa!"],
	"gumercindo": ["Buenas, tchê. E o meu carro?", "Bah. Essa conversa tá mais torta que perna de vaqueano.", "Barbaridade! Então tá explicado, vivente.", "Mas tu tá me tirando pra guri, tchê?"],
	"nelsinho": ["Coé, Tonhão! E o carango, meu cumpadi?", "Ih, rapá... tô sentindo cheiro de caô.", "Pô, aí tu me convenceu, sangue bom.", "Caô brabo, mermão! Tu tá de sacanagem!"],
	"genivaldo": ["Tonhão... eu tenho carro?", "Peraí. Eu tô bêbado, mas não tô surdo.", "Rapaz... comigo aconteceu igualzinho.", "Mentira! Essa desculpa é minha!"],
	"firmino": ["Meu filho, e o meu carro?", "Eu tenho setenta e dois anos. Capricha mais.", "No meu tempo era igualzinho. Tá certo.", "Mentiroso! No truco eu já tinha te pego!"],
}
const PENSA := ["Hum...", "Sei...", "Aham. E aí?"]
const TX := 226.0
const CX := 452.0
const CHAO := 346.0

var cliente := ""
var labia := 3
var autoplay := false
var fila := 0
var ofertas := []
var escolhas := []
var tempo := 0.0
var tempo_max := 6.0
var done := false
var acreditou := false
var fase := "chega"            # chega | enrola | escolhe | fala | encara | suspense | fim
var suor := 0                  # gotas que o cliente viu
var enxugou := 0
var _ft := 0.0
var _dur := 2.0
var _gotas := []               # {x, y, v}
var _a_cair := 0
var _prox_gota := 0.0
var _olho := 0.35              # desconfiança mostrada (0 = acredita, 1 = desconfia)
var _bal_t := {"txt": "", "t": 9.0}
var _bal_c := {"txt": "", "t": 9.0}
var _est := []
var _rects := []
var _zoom := 0.0
var _sobe := 0.0             # a cena sobe pra ninguém ficar atrás das opções
var _shake := 0.0
var _t := 0.0
var _k := 1.0
var _off := Vector2.ZERO
var _bg: Texture2D
var _tt: Texture2D
var _tc: Texture2D
var _font: Font
var _auto_t := 0.0
var _gagueja := false

func _init(p_cliente: String, p_labia: int) -> void:
	cliente = p_cliente; labia = p_labia

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	tempo_max = clampf(6.5 - 0.6 * float(GS.f("mg_handicap", 0.0)), 3.5, 6.5)
	_bg = load("res://assets/ui/minigames/desc_oficina.png")
	_tt = load("res://assets/ui/minigames/desc_tonhao.png")
	var c := "res://assets/ui/minigames/desc_%s.png" % cliente
	if ResourceLoader.exists(c): _tc = load(c)
	Sfx.play("porta", -8)
	_cli_fala(0)
	_vai("chega", _falou(2.2))

func onde_onomato() -> Vector2: return Vector2(-1, -1)
static func usadas() -> Array: return GS.f("desc_usadas", [])
func _vai(f: String, dur := 1.0) -> void: fase = f; _ft = 0.0; _dur = dur

## Quanto a fala que acabou de começar dura (mínimo de leitura).
func _falou(minimo: float) -> float:
	if autoplay: return 0.25
	return maxf(minimo, Sfx.voice.stream.get_length() + 0.25) if Sfx.voice.playing and Sfx.voice.stream else minimo

func _cli_fala(i: int) -> void:
	_bal_c = {"txt": CLI.get(cliente, CLI["beto"])[i], "t": 0.0}
	Sfx.say(cliente, "dr%d" % i)

func _nova_fila() -> void:
	var pool: Array = [CULPADO, MOTIVO, PRAZO][fila].duplicate()
	var hoje: int = int(GS.f("dia", 7))
	pool = pool.filter(func(c): return not ("apagão" in String(c[0]) and hoje < 4) and not ("velório" in String(c[0]) and hoje < 5))   # só cita o que já aconteceu
	pool.shuffle()
	ofertas = pool.slice(0, 3)
	tempo = tempo_max
	_vai("escolhe")

## chance de o cliente acreditar com o que foi dito até agora
func chance() -> float:
	var c := 0; var a := 0; var rep := 0
	for k in escolhas:
		c += int(k[1]); a += int(k[2])
		if usadas().has(String(k[0])): rep += 1
	var p := 0.15 + 0.11 * c + 0.05 * labia - 0.22 * rep - 0.07 * suor
	if escolhas.size() == 3 and a >= 7: p += 0.3          # tão absurda que só pode ser verdade
	return clampf(p, 0.05, 0.95)

func _process(delta: float) -> void:
	var d := minf(delta, 0.1)
	_t += d; _ft += d; _shake = maxf(0.0, _shake - d * 3.0)
	_bal_t["t"] = float(_bal_t["t"]) + d; _bal_c["t"] = float(_bal_c["t"]) + d
	for e in _est: e["t"] = float(e["t"]) + d
	_est = _est.filter(func(e): return float(e["t"]) <= float(e["dur"]))
	var alvo := 0.45 if escolhas.is_empty() else 1.0 - chance()
	if fase == "fim": alvo = 0.0 if acreditou else 1.0
	_olho = lerpf(_olho, alvo, 1.0 - exp(-d * 4.0))
	_zoom = lerpf(_zoom, 1.0 if fase in ["encara", "suspense"] else 0.0, 1.0 - exp(-d * 5.0))
	_sobe = lerpf(_sobe, 1.0 if fase == "escolhe" else 0.0, 1.0 - exp(-d * 9.0))
	_suor(d)
	match fase:
		"chega":
			if _ft >= _dur:
				_bal_t = {"txt": "Ô, então... sobre o seu carro...", "t": 0.0}; Sfx.say("tonhao", "dg00")
				_bal_c["t"] = 9.0
				_vai("enrola", _falou(1.6))
		"enrola":
			if _ft >= _dur: _nova_fila()
		"escolhe":
			tempo -= d
			if autoplay and _ft > 0.3: _escolhe(randi() % 3)
			elif tempo <= 0.0:
				_gagueja = true
				_escolhe(randi() % 3)
		"fala":
			if _ft >= _dur:
				if _gagueja: _gagueja = false; _diz_escolha()
				else: _reage()
		"encara":
			if _ft >= _dur and _gotas.is_empty() and _a_cair == 0:
				fila += 1
				if fila >= 3:
					_vai("suspense", 0.3 if autoplay else 1.5); Sfx.play("tumtss", -10)
				else: _nova_fila()
		"suspense":
			if _ft >= _dur: _revela()
	queue_redraw()

func _escolhe(i: int) -> void:
	if fase != "escolhe" or i >= ofertas.size(): return
	escolhas.append(ofertas[i])
	Sfx.play("clique", -6)
	if _gagueja:
		_bal_t = {"txt": "É... é... veja bem...", "t": 0.0}; Sfx.say("tonhao", "dg01")
		_vai("fala", _falou(1.5)); return
	_diz_escolha()

func _diz_escolha() -> void:
	var k: Array = escolhas[-1]
	_bal_t = {"txt": k[4], "t": 0.0}; Sfx.say("tonhao", k[3])
	_bal_c["t"] = 9.0
	_vai("fala", _falou(1.5))

func _reage() -> void:
	var k: Array = escolhas[-1]
	var rep: bool = usadas().has(String(k[0]))
	if rep:
		_bal_c = {"txt": "Essa aí você já usou...", "t": 0.0}
		_estoura("DE NOVO?!", CX, 150, 30, Color("8a4ce0")); Sfx.play("meme_scratch", -8)
	elif fila == 1: _cli_fala(1)
	else:
		_bal_c = {"txt": PENSA[randi() % PENSA.size()], "t": 0.0}
		if int(k[2]) >= 3: _estoura("OI?!", CX, 150, 34, Color("ff9a1f")); Sfx.play("meme_boing", -8)
		else: Sfx.play("meme_grilo", -14)
	_a_cair = 0 if autoplay else 1 + mini(fila, 2)
	_prox_gota = 0.25
	_vai("encara", _falou(1.4))

# ------------------------------------------------------------ SUOR FRIO
func _suor(d: float) -> void:
	if _a_cair > 0 and fase == "encara":
		_prox_gota -= d
		if _prox_gota <= 0.0:
			_a_cair -= 1; _prox_gota = 0.55
			_gotas.append({"x": TX + randf_range(-20.0, 26.0), "y": 212.0, "v": 30.0 + 6.0 * fila})
	for g in _gotas: g["y"] = float(g["y"]) + float(g["v"]) * d
	for g in _gotas.duplicate():
		if float(g["y"]) > 282.0:
			_gotas.erase(g); suor += 1; Sfx.play("meme_bonk", -12)
			_estoura("PLIM!", g["x"], 296, 22, Color("3f9fe0"), 0.6)

func _enxuga(g: Dictionary) -> void:
	_gotas.erase(g); enxugou += 1
	Sfx.play("desliza", -8); _estoura("SECOU!", g["x"], float(g["y"]) - 14.0, 20, Color("2fb457"), 0.5)

func _estoura(txt: String, x: float, y: float, fs: int, cor: Color, dur := 1.0) -> void:
	_est.append({"txt": txt, "p": Vector2(x, y), "fs": fs, "cor": cor, "t": 0.0, "dur": dur})

func _gui_input(e: InputEvent) -> void:
	var toque: bool = (e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)
	if not toque or done: return
	accept_event()
	if fase == "escolhe":
		if _ft < 0.15: return
		for i in _rects.size():
			if (_rects[i] as Rect2).grow(4).has_point(e.position): _escolhe(i); return
	var melhor = null; var dist := 64.0
	for g in _gotas:
		var dd: float = e.position.distance_to(_p(Vector2(g["x"], g["y"])))
		if dd < dist: dist = dd; melhor = g
	if melhor != null: _enxuga(melhor)

func _revela() -> void:
	done = true
	var p := chance()
	acreditou = randf() < p
	_vai("fim")
	Sfx.play("vitoria" if acreditou else "fracasso", -8)
	_cli_fala(2 if acreditou else 3)
	_shake = 0.0 if acreditou else 1.0
	_estoura("COLOU!" if acreditou else "NÃO COLOU!", 205, 112, 38, Color("2fb457") if acreditou else Color("ff5a3c"), 2.4)
	var lista: Array = usadas()
	for k in escolhas:
		if not lista.has(String(k[0])): lista.append(String(k[0]))
	GS.setf("desc_usadas", lista)
	var absurdo := 0
	for k in escolhas: absurdo += int(k[2])
	await get_tree().create_timer(maxf(1.3, _falou(2.4))).timeout
	if is_inside_tree():
		finished.emit({"win": acreditou, "frase": frase(), "absurdo": absurdo, "chance": p, "score": 1 if acreditou else 0})

func frase() -> String:
	if escolhas.size() < 3: return ""
	return "Foi culpa %s, %s. Fica pronto %s." % [escolhas[0][0], escolhas[1][0], escolhas[2][0]]

# ------------------------------------------------------------ DESENHO
func _p(v: Vector2) -> Vector2: return _off + v * _k

func _draw() -> void:
	var W := size.x; var H := size.y
	_k = maxf(W / 688.0, H / 384.0) * (1.0 + 0.10 * _zoom)
	var foco := Vector2(344.0, 384.0).lerp(Vector2(380.0, 330.0), _zoom)
	_off = Vector2(clampf(W / 2 - foco.x * _k, W - 688.0 * _k, 0.0), clampf(H - 384.0 * _k + 14.0 * _zoom, H - 384.0 * _k, 0.0))
	_off += Vector2(randf_range(-6, 6), randf_range(-4, 4)) * _shake
	_off.y -= 74.0 * _sobe
	draw_rect(Rect2(0, 0, W, H), Color("1a120c"))
	if _bg: draw_texture_rect(_bg, Rect2(_off, Vector2(688, 384) * _k), false)
	# lâmpada da oficina balançando
	for l in [Vector2(434, 74), Vector2(146, 106)]:
		draw_circle(_p(l), (26.0 + 2.0 * sin(_t * 3.0 + l.x)) * _k, Color(1.0, 0.75, 0.35, 0.10))
	# Tonhão: fala gesticulando; quando espera, coça a cabeça suando
	var qt := 0; var lt := 1
	if fase in ["fala", "enrola"]: lt = 0; qt = int(_t * 9.0) % 9
	elif fase == "fim": lt = 0 if acreditou else 1; qt = int(_t * 8.0) % 9
	else: qt = [0, 1, 2, 3, 4, 5, 6, 7, 8, 7, 6, 5, 4, 3, 2, 1][int(_t * 7.0) % 16]
	_boneco(_tt, qt, lt, TX, 1.0 + (0.012 * sin(_t * 18.0) if fase == "fala" else 0.0))
	# cliente
	var x := CX
	var lc := 0; var qc: int = [0, 1, 2, 3, 4, 5, 6, 7, 8][int(_t * (7.0 if _olho > 0.55 else 4.5)) % 9]
	if fase == "chega": x = lerpf(760.0, CX, minf(1.0, _ft / 0.9)); qc = int(_t * 9.0) % 9
	if fase == "fala": qc = 0 if int(_t * 1.5) % 2 == 0 else 1
	if fase == "suspense": qc = 0
	if fase == "fim": lc = 1 if acreditou else 2; qc = mini(int(_ft * 11.0), 8) if _ft < 0.8 else 6 + int(_t * 7.0) % 3
	_boneco(_tc, qc, lc, x, 1.0)
	for g in _gotas:
		var c := _p(Vector2(g["x"], g["y"]))
		draw_arc(c, 24.0 + 3.0 * sin(_t * 10.0), 0, TAU, 30, Color(1, 1, 1, 0.75), 3.0, true)
		for i in 2:
			var r := (11.0 - 3.0 * i); var cor := Color("1c4a7a") if i == 0 else Color("7fd0ff")
			draw_circle(c + Vector2(0, 3), r, cor)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.86, -1), c + Vector2(0, -r * 1.9), c + Vector2(r * 0.86, -1)]), cor)
	# balões
	var falando := fase in ["fala", "chega", "enrola", "encara", "suspense", "fim"]
	if _bal_t["txt"] != "" and falando and float(_bal_t["t"]) < 6.0 and fase != "fim":
		MgUi.balao(self, _limpa(_p(Vector2(TX + 6.0, 178.0)), W), _bal_t["txt"], 250.0, 18, 0, clampf(float(_bal_t["t"]) / 0.15, 0, 1), Color("2f5fa8"))
	if _bal_c["txt"] != "" and float(_bal_c["t"]) < 4.5 and not fase in ["fala", "enrola"]:
		MgUi.balao(self, _limpa(_p(Vector2(x - 6.0, 178.0)), W), _bal_c["txt"], 250.0, 17, 0, clampf(float(_bal_c["t"]) / 0.15, 0, 1), Color("a8322a"))
	_hud(W, H)
	for e in _est: MgUi.estouro(self, _p(e["p"]), e["txt"], e["fs"], e["cor"], e["t"], e["dur"])

func _limpa(v: Vector2, W: float) -> Vector2: return Vector2(clampf(v.x, 135.0, W - 250.0), maxf(v.y, 122.0))

func _boneco(tex: Texture2D, q: int, ln: int, x: float, est: float) -> void:
	if tex == null: return
	var s := 1.22 * _k
	var pe := _p(Vector2(x, CHAO))
	var o := PackedVector2Array()
	for i in 20: o.append(pe + Vector2(cos(TAU * i / 20.0) * 40.0, sin(TAU * i / 20.0) * 9.0) * _k)
	draw_colored_polygon(o, Color(0, 0, 0, 0.4))
	draw_texture_rect_region(tex, Rect2(pe.x - 80.0 * s, pe.y + 4.0 * _k - 144.0 * s * est, 160.0 * s, 144.0 * s * est), Rect2(q * 160, ln * 144, 160, 144))

## O olho da desconfiança: quanto mais desconfia, mais ele se aperta e fica vermelho.
func _olhao(c: Vector2) -> void:
	var d := _olho
	var abre := lerpf(25.0, 4.0, clampf((d - 0.15) / 0.75, 0.0, 1.0))
	if fmod(_t, 3.1) < 0.12: abre = 1.5
	var L := 40.0
	draw_circle(c, 48, Color("1a0e08")); draw_circle(c, 45, Color("e8c9a0").lerp(Color("e07a5a"), d))
	var pts := PackedVector2Array()
	for i in 17: pts.append(c + Vector2(-L + 2.0 * L * i / 16.0, -abre * sin(PI * i / 16.0)))
	for i in 15: pts.append(c + Vector2(L - 2.0 * L * (i + 1) / 16.0, abre * sin(PI * (i + 1) / 16.0)))
	draw_colored_polygon(pts, Color("fff8ec").lerp(Color("ffd0c0"), d))
	var olha := -9.0 if fase in ["fala", "encara", "suspense"] else 9.0 * sin(_t * 1.3)
	var ri := minf(13.0, abre)
	draw_circle(c + Vector2(olha, 0), ri, Color("3a7a4a").lerp(Color("b02a1a"), d)); draw_circle(c + Vector2(olha, 0), ri * 0.5, Color.BLACK)
	draw_circle(c + Vector2(olha - 3, -ri * 0.4), 2.2, Color.WHITE)
	pts.append(pts[0]); draw_polyline(pts, Color("1a0e08"), 3.5, true)
	draw_line(c + Vector2(-34, -30 + 12.0 * d), c + Vector2(30, -33 + 4.0 * d + 6.0 * (1.0 - d)), Color("3a2012"), 7.0, true)      # sobrancelha
	_text("DESCONFIA" if d > 0.62 else ("ACREDITA" if d < 0.38 else "EM DÚVIDA"), c + Vector2(0, 62), 14, Color("ff8a6a") if d > 0.62 else (Color("8ae89a") if d < 0.38 else UiTheme.YELLOW))

func _hud(W: float, H: float) -> void:
	MgUi.faixa(self, 0, 30, W, 0.7)
	_text("A DESCULPA DO TONHÃO", Vector2(W / 2, 21), 18, UiTheme.YELLOW)
	_olhao(Vector2(W - 60, 88))
	_rects.clear()
	if fase == "escolhe":
		var bw := minf(262.0, (W - 40) / 3.0); var y := H - 84.0
		draw_rect(Rect2(0, y - 34, W, H - y + 34), Color(0.10, 0.07, 0.05, 0.96))
		_text(ROTULO[fila], Vector2(W / 2, y - 14), 18, UiTheme.YELLOW)
		draw_rect(Rect2(0, y - 38, W * clampf(tempo / tempo_max, 0, 1), 5), UiTheme.YELLOW if tempo > 2.0 else UiTheme.RED)
		for i in ofertas.size():
			var r := Rect2((W - 3.0 * bw - 16.0) / 2.0 + i * (bw + 8.0), y, bw, 70)
			_rects.append(r)
			RelevoBox.novo(UiTheme.B_CREME).draw(get_canvas_item(), r)
			_wrap("\"" + String(ofertas[i][4]) + "\"", r.grow_individual(-10, -4, -10, -10), 17, Color("2a1a10"))
	elif not _gotas.is_empty():
		_text("ENXUGA O SUOR! Toque na gota antes que ele veja.", Vector2(W / 2, H - 14), 17, Color("aee4ff"))

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	s = Pc.t(s)
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, 0.9))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _wrap(s: String, r: Rect2, fs: int, col: Color) -> void:
	var linhas := []; var cur := ""
	for w in s.split(" "):
		var tst := (cur + " " + w).strip_edges()
		if _font.get_string_size(tst, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.x and cur != "": linhas.append(cur); cur = w
		else: cur = tst
	if cur != "": linhas.append(cur)
	var y := r.position.y + (r.size.y - linhas.size() * (fs + 4)) / 2.0 + fs
	for l in linhas:
		var w2 := _font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(_font, Vector2(r.position.x + (r.size.x - w2) / 2.0, y), l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col); y += fs + 4
