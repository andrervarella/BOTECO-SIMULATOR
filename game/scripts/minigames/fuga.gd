extends Control
## FUJA DO BRUTÃO (refeito em 23/12/2026 a pedido do André): esconde-esconde de lado, com todo mundo de corpo inteiro e animado.
## O Adilson corre pro seu dedo; solte (ou toque) em cima de um esconderijo e ele se esconde DE VERDADE:
## agachado atrás do freezer, deitado embaixo da mesa de sinuca, atrás dos engradados, dentro do banheiro.
## Pegue mala, chapéu e chinelo espalhados pelo bar e saia pela porta da esquerda.
## O Brutão anda com a lanterna: dentro da luz ele te vê (medidor "!"), corre atrás e, de vez em quando, avisa e revista um esconderijo.
## Esconderijo não é eterno: ficou parado demais, ele fareja. Três pegadas e acabou.

signal finished(result: Dictionary)

const BG := "res://assets/ui/minigames/fuga_bg1.png"
const CH := 176.0
const CA := 144.0
const CHAO := 356.0             # linha do pé na imagem 688x384
## esconderijo: x onde ele se enfia, nome, modo (atras/baixo/lado/dentro), pedaço do cenário que tampa ele, piada
const SPOTS := [
	{"x": 104.0, "n": "FREEZER", "m": "atras", "tampa": Rect2(34, 224, 148, 100), "topo": Vector2(118, 232), "p": "Tá gelado aqui... igual o coração da Sandra."},
	{"x": 302.0, "n": "MESA DE SINUCA", "m": "baixo", "tampa": Rect2(204, 226, 198, 48), "topo": Vector2(300, 311), "p": "Debaixo da mesa. Cheiro de giz e de chulé."},
	{"x": 540.0, "n": "ENGRADADOS", "m": "lado", "tampa": Rect2(424, 100, 116, 214), "topo": Vector2(534, 312), "p": "Atrás dos engradados. Vazio, que nem o seu bolso."},
	{"x": 616.0, "n": "BANHEIRO", "m": "dentro", "tampa": Rect2(584, 128, 62, 182), "topo": Vector2(614, 190), "p": "No banheiro do bar. Pior que apanhar."},
]
const COISAS := [["mala", "MALA"], ["chapeu", "CHAPÉU"], ["chinelo", "CHINELO"]]
const SAIDA := 14.0
const FALAS := ["CADÊ O MAGRELO DA DEDICATÓRIA?!", "Sinto cheiro de perfume barato...", "SAI DAÍ, ADILSON!", "Eu sou segurança, eu acho qualquer um!"]
const FAREJA := {"FREEZER": "Tem coisa nesse freezer...", "MESA DE SINUCA": "Deixa eu ver embaixo dessa mesa...", "ENGRADADOS": "Esse engradado tá respirando?", "BANHEIRO": "Ocupado, é? Vamo ver quem tá aí."}

var autoplay := false
var done := false
var vidas := 3
var pegos := 0
var itens := []               # {x, i, pego}
# Adilson
var ax := 302.0
var a_dir := 1.0
var a_corre := false
var escondido := 1            # índice do esconderijo ou -1
var _esc_t := 0.0             # tempo parado no mesmo esconderijo
var destino := -1.0
var quer_spot := -1
var _dedo := -99
var _so_toque := false
var _pego_t := 0.0
# Brutão
var bx := 660.0
var b_dir := -1.0
var b_est := "anda"           # anda | olha | fareja | corre | achou
var b_alvo := 500.0
var b_para := 500.0
var b_t := 0.0
var b_spot := -1
var susp := 0.0
var b_fala := ""
var b_fala_t := 99.0
## GRITAR (31/12): três gritos, um uso cada. Um distrai pouco, um chama ele e um acerta o ponto fraco: ciúme.
const GRITOS := {"truco": "TRUCO!", "rapa": "OLHA O RAPA!", "naldo": "O NALDO TÁ LIGANDO PRA SANDRA!"}
const PISTA := "Se aquele tal de Naldo ligar pra Sandra de novo..."
var gritos := ["truco", "rapa", "naldo"]
var aberto := false
var _ops := []
var _calma := 0.0
var _manso := 1.0              # depois do ciúme ele anda de coração partido
var _pistou := false
var _btn := Rect2()
var _t := 0.0
var _intro := 1.8
var _msg := ""
var _msg_t := 99.0
var _msg_cor := UiTheme.CREAM
var _est := []
var _po := []
var _shake := 0.0
var _passo_t := 0.0
var _k := 1.0
var _off := Vector2.ZERO
var _tex := {}
var _font: Font

func _init(_cfg := {}) -> void: pass

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	for q in [["bg", BG], ["a", "res://assets/ui/minigames/fuga_adilson_v2.png"], ["b", "res://assets/ui/minigames/fuga_brutao_v3.png"],
			["deitado", "res://assets/ui/minigames/fuga_deitado.png"], ["espia", "res://assets/ui/minigames/fuga_espia.png"],
			["mala", "res://assets/props/cena/mala.png"], ["chapeu", "res://assets/props/cena/chapeu.png"], ["chinelo", "res://assets/props/cena/chinelo.png"]]:
		if ResourceLoader.exists(q[1]): _tex[q[0]] = load(q[1])
	var xs := [205.0, 412.0, 566.0]
	xs.shuffle()
	gritos.shuffle()
	for i in 3: itens.append({"x": xs[i], "i": i, "pego": false})
	_avisa("Pegue suas 3 coisas e saia pela porta da ESQUERDA!", UiTheme.YELLOW, 4.0)
	Sfx.play("porta", -4)
	_bfala(FALAS[0])

func _hand() -> float: return float(GS.f("mg_handicap", 0.0))
func _avisa(t: String, c: Color, d := 2.2) -> void: _msg = Pc.t(t); _msg_cor = c; _msg_t = -d
func _bfala(t: String) -> void: b_fala = t; b_fala_t = 0.0
func _estoura(txt: String, x: float, y: float, fs: int, cor: Color, dur := 0.9) -> void:
	_est.append({"txt": txt, "p": Vector2(x, y), "fs": fs, "cor": cor, "t": 0.0, "dur": dur})
func onde_onomato() -> Vector2: return Vector2(-1, -1)

func _process(delta: float) -> void:
	var resto := minf(delta, 1.0)
	while resto > 0.0:
		var d := minf(resto, 1.0 / 60.0); _passo(d); resto -= d
	queue_redraw()

func _passo(d: float) -> void:
	_calma = maxf(0.0, _calma - d)
	_t += d; _msg_t += d; b_fala_t += d; _intro = maxf(0.0, _intro - d)
	_shake = maxf(0.0, _shake - d * 3.0)
	for e in _est: e["t"] = float(e["t"]) + d
	_est = _est.filter(func(e): return float(e["t"]) <= float(e["dur"]))
	for p in _po: p["t"] = float(p["t"]) + d
	_po = _po.filter(func(p): return float(p["t"]) < 0.5)
	if done: return
	if autoplay: _robo()
	if _pego_t > 0.0:
		_pego_t -= d
		if _pego_t <= 0.0: _solta()
		return
	if _intro > 0.0: return            # os dois largam juntos
	_adilson(d)
	if done: return
	_brutao(d)

# ------------------------------------------------------------ ADILSON
func _adilson(d: float) -> void:
	a_corre = false
	if escondido >= 0: _esc_t += d
	if destino < 0.0: return
	if escondido >= 0:
		if quer_spot == escondido or absf(destino - ax) < 18.0: destino = -1.0; quer_spot = -1; return
		escondido = -1; Sfx.play("tombo", -18)
	var vel := 205.0
	if absf(destino - ax) > 3.0:
		a_dir = signf(destino - ax); a_corre = true
		ax = move_toward(ax, destino, vel * d)
		_passo_t += d
		if _passo_t > 0.17: _passo_t = 0.0; _po.append({"p": Vector2(ax - a_dir * 10.0, CHAO), "t": 0.0})
	for it in itens:
		if not it["pego"] and absf(float(it["x"]) - ax) < 20.0:
			it["pego"] = true; pegos += 1
			Sfx.play("moedas", -8)
			_estoura("%s!" % COISAS[it["i"]][1], ax, CHAO - 150.0, 26, Color("2fb457"))
			if pegos == 3: _avisa("PEGOU TUDO! Corre pra PORTA, na esquerda!", UiTheme.GREEN, 3.0)
			else: _avisa("Falta %d." % (3 - pegos), UiTheme.CREAM)
	if pegos >= 3 and ax <= SAIDA + 14.0: _fim(true); return
	if absf(destino - ax) <= 3.0:
		if quer_spot >= 0:
			escondido = quer_spot; _esc_t = 0.0; a_corre = false
			Sfx.play("tombo", -14); _avisa(SPOTS[escondido]["p"], UiTheme.CREAM)
			# se enfiou na cara dele: não adianta
			if b_est == "corre" and absf(bx - ax) < 95.0: _pegou()
		if _dedo == -99 or quer_spot >= 0: destino = -1.0
		quer_spot = -1

func _visivel() -> bool: return escondido < 0

# ------------------------------------------------------------ BRUTÃO
func _nivel() -> float: return float(pegos) + _hand()
func _alcance() -> float: return 205.0

func _na_luz() -> bool:
	if not _visivel(): return false
	var dx := (ax - bx) * b_dir
	return dx > -14.0 and dx < _alcance()

func _brutao(d: float) -> void:
	b_t += d
	if b_est == "ciume":
		susp = 0.0
		if b_t > 3.4 and b_t - d <= 3.4: _bfala("Serenata?! De BREGA?! No MEU celular?!")
		if b_t > 7.5: b_est = "olha"; b_t = 0.0; _bfala("Sandra, me perdoa... CADÊ O MAGRELO?!")
		return
	if b_est != "corre":
		if _na_luz():
			var perto := absf(ax - bx) < 90.0
			susp += d * (3.0 if perto else 1.45 + 0.15 * _nivel())
			if susp >= 1.0: _viu(); return
		else: susp = maxf(0.0, susp - d * 0.8)
	match b_est:
		"anda":
			_anda_ate(b_alvo, 62.0 + 9.0 * _nivel(), d)
			if absf(bx - b_alvo) < 2.0: b_est = "olha"; b_t = 0.0
		"olha":
			if b_t > 1.15:
				_decide()
		"fareja":
			_anda_ate(b_para, 84.0 + 9.0 * _nivel(), d)
			if absf(bx - b_para) < 3.0 or b_t > 7.0: b_est = "revista"; b_t = 0.0; b_dir = signf(float(SPOTS[b_spot]["x"]) - bx + 0.01)
		"revista":
			if b_t > 0.62 and b_t - d <= 0.62:
				if escondido == b_spot: _pegou(); return
				Sfx.play("meme_grilo", -10); _bfala("Ué. Ninguém.")
			if b_t > 1.15: b_est = "anda"; _novo_rumo()
		"corre":
			if _visivel():
				_anda_ate(ax, 176.0 + 7.0 * _nivel(), d)
				if absf(ax - bx) < 26.0: _pegou(); return
				if absf(ax - bx) > 330.0: _perdeu()
			else:
				_anda_ate(ax, 130.0, d)
				if absf(ax - bx) < 80.0: _perdeu()

func _anda_ate(x: float, v: float, d: float) -> void:
	if absf(x - bx) > 1.0: b_dir = signf(x - bx)
	bx = move_toward(bx, x, v * _manso * d)

func _novo_rumo() -> void:
	# vai e volta pelo salão; nunca para em cima do Adilson
	b_alvo = randf_range(70.0, 250.0) if bx > 340.0 else randf_range(430.0, 640.0)

func _decide() -> void:
	b_t = 0.0
	var chance := 0.30 + 0.06 * _nivel() + (0.35 if _esc_t > 4.5 and escondido >= 0 else 0.0)
	if randf() < chance:
		b_spot = escondido if (escondido >= 0 and _esc_t > 3.0 and randf() < 0.65) else randi() % SPOTS.size()
		b_est = "fareja"; b_dir = signf(float(SPOTS[b_spot]["x"]) - bx) if absf(float(SPOTS[b_spot]["x"]) - bx) > 2.0 else b_dir
		b_para = clampf(float(SPOTS[b_spot]["x"]) + (34.0 if bx > float(SPOTS[b_spot]["x"]) else -34.0), 20.0, 668.0)      # onde ele para pra revistar, decidido uma vez só
		_bfala(FAREJA[SPOTS[b_spot]["n"]])
		if b_spot == escondido: _avisa("ELE VEM AÍ! Troca de esconderijo!", UiTheme.RED)
		return
	b_est = "anda"; _novo_rumo()
	if not _pistou: _pistou = true; _bfala(PISTA)
	elif randf() < 0.45: _bfala(FALAS[randi() % FALAS.size()])

func _viu() -> void:
	b_est = "corre"; b_t = 0.0; susp = 1.0
	_estoura("TE ACHEI!", bx, CHAO - 178.0, 30, Color("ff5a3c"), 1.0)
	_avisa("CORRE! Se esconde LONGE dele!", UiTheme.RED)
	Sfx.play("meme_scratch", -6)

func _perdeu() -> void:
	b_est = "olha"; b_t = 0.0; susp = 0.0
	_bfala("Ué... cadê?"); Sfx.play("meme_grilo", -8)

func _pegou() -> void:
	vidas -= 1; _pego_t = 1.9; _shake = 1.0; b_est = "achou"; b_t = 0.0; susp = 0.0
	if escondido >= 0: ax = float(SPOTS[escondido]["x"]); escondido = -1
	b_dir = signf(ax - bx) if absf(ax - bx) > 1.0 else b_dir
	bx = clampf(ax - b_dir * 46.0, 20.0, 668.0); b_dir = signf(ax - bx); a_dir = -b_dir
	destino = -1.0; quer_spot = -1
	Sfx.play("soco_mesa", -3); Input.vibrate_handheld(80)
	_estoura("PEGUEI!", (ax + bx) / 2.0, CHAO - 176.0, 40, Color("ff5a3c"), 1.3)
	_bfala(["Vem cá, dedicatória!", "Achei o poeta!", "Agora tu canta no meu ouvido!"][clampi(2 - vidas, 0, 2)])

func _solta() -> void:
	if vidas <= 0: _fim(false); return
	# escapuliu: vai parar no esconderijo mais longe
	var melhor := 0
	for i in SPOTS.size():
		if absf(float(SPOTS[i]["x"]) - bx) > absf(float(SPOTS[melhor]["x"]) - bx): melhor = i
	escondido = melhor; ax = float(SPOTS[melhor]["x"]); _esc_t = 0.0
	b_est = "olha"; b_t = 0.0
	_avisa("Escorregou na cachaça e escapuliu! Restam %d." % vidas, UiTheme.YELLOW, 2.6)
	Sfx.play("meme_boing", -4)

func _fim(win: bool) -> void:
	if done: return
	done = true
	Sfx.play("vitoria" if win else "meme_trombone", -4)
	_estoura("FUGIU!" if win else "JÁ ERA!", 344.0, 200.0, 54, Color("2fb457") if win else Color("8a4ce0"), 2.2)
	await get_tree().create_timer(2.0).timeout
	if is_inside_tree(): finished.emit({"win": win, "rounds": pegos})

func _grita(q: String) -> void:
	if not q in gritos or done or _pego_t > 0.0 or _intro > 0.0 or _calma > 0.0: return
	gritos.erase(q); aberto = false; _calma = 4.0
	match q:
		"truco": _distrai()
		"rapa":
			b_est = "anda"; susp = 0.0; b_alvo = clampf(ax, 40.0, 650.0); b_dir = signf(b_alvo - bx + 0.01)
			_bfala("Rapa? Eu SOU o rapa!"); _avisa("Ele veio na direção do grito. Sai daí!", UiTheme.RED); Sfx.play("meme_trombone", -8)
		"naldo":
			b_est = "ciume"; b_t = 0.0; susp = 0.0; _manso = 0.72; b_spot = -1; Chefes.descobriu("brutao")
			_bfala("ALÔ, SANDRA?! QUEM É NALDO?!"); _avisa("CIÚME! Corre, que ele só tem olho pro celular!", UiTheme.GREEN, 3.0)
			_estoura("PONTO FRACO!", bx, CHAO - 178.0, 32, Color("2fb457"), 1.4); Sfx.play("meme_boom", -4); Input.vibrate_handheld(60)

func _distrai() -> void:
	b_est = "anda"; susp = 0.0
	b_alvo = 640.0 if ax < 340.0 else 60.0
	b_dir = signf(b_alvo - bx)
	_bfala("QUEM GRITOU TRUCO?!"); _avisa("O Firmino gritou TRUCO! e ele olhou pro lado errado.", UiTheme.GREEN)
	Sfx.say("firmino", "t3b")

func _robo() -> void:
	if destino >= 0.0 or _pego_t > 0.0 or _intro > 0.0: return
	if b_est == "corre" and _calma <= 0.0 and not gritos.is_empty(): _grita(gritos[0])
	var alvo := SAIDA
	if pegos < 3:
		alvo = 9999.0
		for it in itens:
			if not it["pego"] and absf(float(it["x"]) - ax) < absf(alvo - ax): alvo = it["x"]
	var seguro: bool = (alvo - bx) * b_dir < -40.0 and (ax - bx) * b_dir < -20.0
	if escondido >= 0:
		if seguro or (b_est == "fareja" and b_spot == escondido) or _esc_t > 9.0: destino = alvo
	else:
		if seguro and b_est != "corre": destino = alvo; return
		var m := 0; var nota := -9999.0
		for i in SPOTS.size():
			var n := absf(float(SPOTS[i]["x"]) - bx) - 1.2 * absf(float(SPOTS[i]["x"]) - ax)
			if n > nota: nota = n; m = i
		quer_spot = m; destino = SPOTS[m]["x"]

# ------------------------------------------------------------ TOQUE
func _spot_perto(p: Vector2) -> int:
	var x := (p.x - _off.x) / _k
	for i in SPOTS.size():
		var r: Rect2 = SPOTS[i]["tampa"]
		if x >= r.position.x - 8.0 and x <= r.end.x + 14.0 and p.y < _off.y + 338.0 * _k: return i
	return -1

func _mira(p: Vector2) -> void:
	quer_spot = _spot_perto(p)
	destino = float(SPOTS[quer_spot]["x"]) if quer_spot >= 0 else clampf((p.x - _off.x) / _k, SAIDA, 670.0)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch or e is InputEventScreenDrag: _so_toque = true
	elif _so_toque: return
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT):
		var id: int = e.index if e is InputEventScreenTouch else 0
		accept_event()
		if e.pressed:
			if aberto:
				for o in _ops:
					if (o[1] as Rect2).grow(3).has_point(e.position): _grita(o[0]); return
				aberto = false; return
			if _btn.grow(8).has_point(e.position): aberto = _calma <= 0.0 and not gritos.is_empty(); return
			_dedo = id; _mira(e.position)       # sempre vale o último dedo que encostou
		elif id == _dedo:
			_dedo = -99
	elif e is InputEventScreenDrag or e is InputEventMouseMotion:
		var id2: int = e.index if e is InputEventScreenDrag else 0
		if id2 == _dedo: _mira(e.position); accept_event()

# ------------------------------------------------------------ DESENHO
func _p(v: Vector2) -> Vector2: return _off + v * _k

var _bgv: Vivo.Fundo
func _draw() -> void:
	var W := size.x; var H := size.y
	_k = maxf(W / 688.0, H / 384.0)
	_off = Vector2((W - 688.0 * _k) / 2.0, H - 384.0 * _k)
	_btn = Rect2(12, 54, 140, 40)
	var sh := Vector2(randf_range(-5, 5), randf_range(-3, 3)) * _shake
	draw_set_transform(sh)
	if _bgv == null and _tex.has("bg"): _bgv = Vivo.fundo(self, _tex["bg"], "fuga1", Color(1.12, 1.08, 1.04))
	if _bgv: _bgv.poe(_off + sh, _k)
	Vivo.poeira(self, Rect2(110, 90, 420, 210), _k, _off, _t); Vivo.mosca(self, _k, _off, Vector2(600, 190), _t)
	var rx := fposmod(_t * 60.0, 1500.0)      # barata atravessando o chão
	if rx < 690.0: draw_circle(_off + Vector2(rx, 352 + 3.0 * sin(_t * 9.0)) * _k, 3.0 * _k, Color("3a1c10")); draw_line(_off + Vector2(rx + 2, 351) * _k, _off + Vector2(rx + 8, 347 + sin(_t * 30.0) * 2.0) * _k, Color("3a1c10"), _k)
	# porta da rua (saída): acende quando pegou tudo
	var pr := Rect2(_p(Vector2(0, 150)), Vector2(20, 206) * _k)
	if pegos >= 3: draw_rect(pr, Color(1.0, 0.85, 0.4, 0.35 + 0.25 * sin(_t * 7.0)))
	# esconderijos que o dedo pode usar
	for i in SPOTS.size():
		if quer_spot == i and escondido < 0: MgUi.glow_rect(self, _r(SPOTS[i]["tampa"]), UiTheme.YELLOW, _t)
		elif b_est in ["fareja", "revista"] and b_spot == i: MgUi.glow_rect(self, _r(SPOTS[i]["tampa"]), UiTheme.RED, _t)
	if escondido >= 0: _escondido()
	for it in itens:
		if not it["pego"]: _coisa(it)
	_lanterna()
	for p in _po: draw_circle(_p(p["p"]) + Vector2(0, -4), (4.0 + 12.0 * float(p["t"])) * _k, Color(0.8, 0.72, 0.6, 0.4 * (1.0 - float(p["t"]) * 2.0)))
	if escondido < 0 and not (done and pegos >= 3 and vidas > 0): _corpo_adilson()
	_corpo_brutao()
	draw_set_transform(Vector2.ZERO)
	# falas e avisos
	if b_fala_t < 2.8: MgUi.balao(self, _p(Vector2(clampf(bx + b_dir * 8.0, 70, 620), CHAO - 168.0)), b_fala, 210.0, 15, 0, clampf(b_fala_t / 0.16, 0, 1), Color("a8322a"))
	if susp > 0.02 and b_est != "corre" and b_est != "achou":
		var c := _p(Vector2(bx, CHAO - 182.0)) if b_fala_t >= 2.8 else _p(Vector2(bx - b_dir * 60.0, CHAO - 130.0))
		draw_circle(c, 17, Color("2a130a")); draw_arc(c, 13, -PI / 2, -PI / 2 + TAU * susp, 30, Color("ffcf3a").lerp(Color("ff3a1f"), susp), 6.0, true)
		_text("!", c + Vector2(0, 7), 20, Color.WHITE)
	_hud(W, H)
	for e in _est: MgUi.estouro(self, _p(e["p"]), e["txt"], e["fs"], e["cor"], e["t"], e["dur"])

func _r(r: Rect2) -> Rect2: return Rect2(_p(r.position), r.size * _k)

## Escondido de verdade: desenha o Adilson e, por cima, o pedaço do cenário que fica na frente dele.
func _escondido() -> void:
	var s: Dictionary = SPOTS[escondido]
	var topo: Vector2 = s["topo"]
	var medo := 1.0 if (b_est in ["fareja", "revista"] and b_spot == escondido) or absf(bx - ax) < 70.0 else 0.0
	var tr := Vector2(sin(_t * 46.0) * 0.8 * medo, 0)
	match s["m"]:
		"atras":   # só a cabeça e os dedos por cima do freezer; com ele perto, abaixa
			var sobe := lerpf(58.0, 34.0, medo) + 2.0 * sin(_t * 3.0)
			if _tex.has("espia"): draw_texture_rect_region(_tex["espia"], Rect2(_p(topo + tr + Vector2(-56, -sobe)), Vector2(112, sobe + 10.0) * _k), Rect2(8, 0, 112, sobe + 10.0))
			_tampa(Rect2(36, 232, 146, 60))
		"baixo":   # deitado no chão, embaixo do tampo e atrás das pernas da mesa
			if _tex.has("deitado"): draw_texture_rect(_tex["deitado"], Rect2(_p(topo + tr + Vector2(-66, -41)), Vector2(132, 53) * _k), false, Color(0.72, 0.70, 0.74))
			_tampa(Rect2(204, 224, 198, 51)); _tampa(Rect2(219, 262, 21, 55)); _tampa(Rect2(367, 262, 21, 55))
		"lado":    # de pé atrás da pilha, espiando pela beirada
			var esp := 24.0 if medo < 0.5 else 12.0
			var q := 1 + int(_t * 4.0) % 5
			draw_texture_rect_region(_tex["a"], Rect2(_p(topo + tr + Vector2(-CH * 0.55 + esp - 12.0, -CA * 1.05)), Vector2(CH, CA) * 1.05 * _k), Rect2(q * CH, CA, CH, CA), Color(0.85, 0.82, 0.8))
			_tampa(Rect2(424, 100, 115, 210))
		"dentro":  # porta encostada: fresta escura e dois olhos
			var f := _r(Rect2(588, 134, 15, 176))
			draw_rect(f, Color("0c0806")); draw_rect(f, Color("2a1a10"), false, 2.0)
			if fmod(_t, 2.6) > 0.16:
				for i in 2:
					var o := _p(Vector2(592.0 + i * 7.0, 184.0)) + tr
					draw_circle(o, 3.4 * _k, Color.WHITE); draw_circle(o + Vector2(signf(bx - 595.0) * 1.2, 0) * _k, 1.6 * _k, Color.BLACK)
	_etiqueta(_p(Vector2(clampf(topo.x, 60, 628), (topo.y - 74.0) if s["m"] == "atras" else (150.0 if s["m"] == "lado" else (216.0 if s["m"] == "baixo" else 120.0)))), "ELE VEM AÍ!" if medo > 0.5 and b_est in ["fareja", "revista"] else "VOCÊ", UiTheme.RED if medo > 0.5 else UiTheme.YELLOW)

func _tampa(r: Rect2) -> void:
	if _tex.has("bg"): draw_texture_rect_region(_tex["bg"], _r(r), r, Color(1.12, 1.08, 1.04))

func _coisa(it: Dictionary) -> void:
	var k: String = COISAS[it["i"]][0]
	if not _tex.has(k): return
	var t: Texture2D = _tex[k]
	var s := 40.0 / float(maxi(t.get_width(), t.get_height()))
	var sz := t.get_size() * s * _k
	var c := _p(Vector2(it["x"], CHAO + 4.0))
	draw_set_transform(c, 0, Vector2(1, 0.3)); draw_circle(Vector2.ZERO, 20 * _k, Color(0, 0, 0, 0.35)); draw_set_transform(Vector2.ZERO)
	var pul := 1.0 + 0.06 * sin(_t * 5.0)
	draw_arc(c + Vector2(0, -sz.y * 0.5), 27.0 * _k * pul, 0, TAU, 30, Color(UiTheme.YELLOW, 0.75), 2.5, true)
	draw_texture_rect(t, Rect2(c - Vector2(sz.x / 2, sz.y), sz), false)

func _lanterna() -> void:
	if _pego_t > 0.0 or done or b_est == "ciume": return
	var o := _p(Vector2(bx + b_dir * 48.0, CHAO - 62.0 if b_est != "revista" else CHAO - 40.0))
	var al := (_alcance() - 48.0) * _k
	var cor := Color(1.0, 0.92, 0.55).lerp(Color(1.0, 0.35, 0.2), susp if b_est != "corre" else 1.0)
	for i in 3:
		var ab := (26.0 + 24.0 * i) * _k
		draw_colored_polygon(PackedVector2Array([o + Vector2(0, -3), o + Vector2(b_dir * al, -ab), o + Vector2(b_dir * al, minf(ab, 70.0 * _k)), o + Vector2(0, 3)]), Color(cor, 0.12))

func _corpo_adilson() -> void:
	var esc := 1.08 * _k
	var pe := _p(Vector2(ax, CHAO))
	var ln := 0; var q := 0
	if _pego_t > 0.0: ln = 2; q = mini(int((1.9 - _pego_t) * 11.0), 8) if _pego_t > 1.2 else 4 + int(_t * 14.0) % 3
	elif a_corre: q = 1 + int(_t * 15.0) % 8
	else: ln = 1; q = [0, 1, 0, 6][int(_t * 3.0) % 4]
	_sombra(pe, 24.0)
	draw_set_transform(pe, 0.07 * a_dir if a_corre else 0.0, Vector2(a_dir, 1))
	draw_texture_rect_region(_tex["a"], Rect2(-CH * esc / 2, -(CA - 3.0) * esc, CH * esc, CA * esc), Rect2(q * CH, ln * CA, CH, CA))
	draw_set_transform(Vector2.ZERO)

func _corpo_brutao() -> void:
	var esc := 1.32 * _k
	var pe := _p(Vector2(bx, CHAO + 6.0))
	var ln := 0; var q := 0
	var anda := b_est in ["anda", "fareja", "corre"] and _intro <= 0.0
	if anda: q = 1 + int(_t * (15.0 if b_est == "corre" else 8.0)) % 8
	elif b_est == "revista": ln = 1; q = clampi(int(b_t / 1.15 * 9.0), 0, 8)
	elif b_est == "olha": ln = 1; q = [0, 1, 2, 2, 1, 0, 8, 8][clampi(int(b_t / 1.15 * 8.0), 0, 7)]
	elif b_est == "achou": ln = 1; q = 8
	elif b_est == "ciume": ln = 1; q = 3 + int(_t * 6.0) % 3
	_sombra(pe, 36.0)
	draw_set_transform(pe, 0.08 * b_dir if b_est == "corre" else 0.0, Vector2(b_dir, 1))
	draw_texture_rect_region(_tex["b"], Rect2(-CH * esc / 2, -(CA - 3.0) * esc, CH * esc, CA * esc), Rect2(q * CH, ln * CA, CH, CA))
	draw_set_transform(Vector2.ZERO)

func _sombra(pe: Vector2, r: float) -> void:
	draw_set_transform(pe, 0, Vector2(1, 0.26)); draw_circle(Vector2.ZERO, r * _k, Color(0, 0, 0, 0.42)); draw_set_transform(Vector2.ZERO)

func _hud(W: float, H: float) -> void:
	MgUi.faixa(self, 0, 46, W, 0.72)
	_text("FUJA DO BRUTÃO!", Vector2(W * 0.5, 21), 19, UiTheme.YELLOW)
	_text("ele corre pro seu dedo  •  solte no esconderijo", Vector2(W * 0.5, 40), 14, UiTheme.CREAM)
	for i in 3:
		var c := Vector2(30 + i * 40, 24)
		var k: String = COISAS[i][0]
		var tem := false
		for it in itens:
			if it["i"] == i: tem = it["pego"]
		draw_circle(c, 17, Color("2a130a")); draw_circle(c, 15, Color("2f8f46") if tem else Color("5a4a3a"))
		if _tex.has(k):
			var t: Texture2D = _tex[k]; var s := 22.0 / float(maxi(t.get_width(), t.get_height()))
			draw_texture_rect(t, Rect2(c - t.get_size() * s / 2.0, t.get_size() * s), false, Color.WHITE if tem else Color(0.35, 0.3, 0.28))
	for i in 3:
		var c2 := Vector2(W - 26 - i * 28, 24)
		draw_circle(c2, 11, Color("2a130a")); draw_circle(c2, 9, Color("e0483a") if i < vidas else Color("4a3a30"))
	_ops = []
	if aberto and not done:
		for i in gritos.size():
			var ro := Rect2(12, 54 + i * 44, 306, 39); _ops.append([gritos[i], ro])
			UiTheme.desenha_botao(self, ro, GRITOS[gritos[i]], UiTheme.B_PADRAO, 15)
	else: UiTheme.desenha_botao(self, _btn, "GRITAR (%d)" % gritos.size() if not gritos.is_empty() else "sem voz", UiTheme.B_PERIGO, 16, gritos.is_empty() or _calma > 0.0)
	if _msg_t < 0.0:
		var fs := MgUi.cabe(_msg, W - 60, 17)
		var w := _font.get_string_size(_msg, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var st := StyleBoxFlat.new(); st.bg_color = Color(0.12, 0.07, 0.04, 0.86); st.set_corner_radius_all(12); st.border_color = _msg_cor; st.set_border_width_all(2)
		draw_style_box(st, Rect2(W / 2 - w / 2 - 14, H - 34, w + 28, 28))
		draw_string(_font, Vector2(W / 2 - w / 2, H - 14), _msg, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _msg_cor.lightened(0.25))
	if pegos >= 3 and not done:
		var sx := 34.0 + 8.0 * sin(_t * 7.0); var sy := H * 0.62
		draw_colored_polygon(PackedVector2Array([Vector2(sx - 24, sy), Vector2(sx + 6, sy - 22), Vector2(sx + 6, sy + 22)]), Color("2fb457"))
		_text("SAÍDA", Vector2(46, sy + 44), 17, UiTheme.GREEN.lightened(0.3))

func _etiqueta(c: Vector2, t: String, cor: Color) -> void:
	var w := _font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	draw_rect(Rect2(c.x - w / 2 - 7, c.y - 11, w + 14, 21), Color(0.05, 0.03, 0.02, 0.8)); draw_rect(Rect2(c.x - w / 2 - 7, c.y - 11, w + 14, 21), Color(cor, 0.8), false, 1.5)
	draw_string(_font, Vector2(c.x - w / 2, c.y + 5), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, cor)

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	s = Pc.t(s)
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, 0.9))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
