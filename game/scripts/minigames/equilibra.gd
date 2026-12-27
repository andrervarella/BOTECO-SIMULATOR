extends Control
## EQUILIBRA O ENGRADADO (23/12/2026): o primeiro minigame do jogo. Troca as 3 viagens a pé por ação.
## O Adilson anda sozinho até o bar com a pilha na cabeça. ARRASTE o dedo pra deixar ele embaixo da pilha,
## que nem equilibrar vassoura na mão. Pilha torta derruba garrafa; torta demais, vai tudo pro chão.
## Uma novidade por viagem: 1ª só equilíbrio; 2ª buraco e Fiado; 3ª o Genivaldo quer aliviar o peso (toque nele).

signal finished(result: Dictionary)

const POR_CAIXA := 6
const GENI := [["Deixa que eu alivio esse peso, piá! Uma só!", "en_1"], ["É só pra conferir a validade, daí... confia, piá.", "en_2"]]
const SOLTA := 30.0      # torto daqui pra cima: cai garrafa
const TOMBA := 72.0      # torto daqui pra cima: cai tudo
const ESC := 1.9         # tamanho do Adilson
const CX := 58.0         # largura do engradado na tela

var pilhas := [1, 2, 3]
var viagem := 0
var total := 0
var garrafas := 0
var autoplay := false
var foot := 0.0
var alvo := 0.0
var topo := 0.0
var vt := 0.0
var prog := 0.0
var _t := 0.0
var _down := 0.0
var _pausa := 1.2        # respiro no começo de cada viagem
var _cai := 0.0
var _ev := []            # {k: "buraco"|"fiado"|"geni", p: progresso em que acontece, feito, aviso}
var _voa := []           # garrafas voando {p, v, r, t}
var _geni := {}          # {x, t, foge}
var _fiado := -1.0
var _dedo := -1
var _d0 := 0.0
var _dx := 0.0           # onde o dedo está agora
var _a0 := 0.0
var _so_toque := false
var _msg := ""
var _msg_col := UiTheme.CREAM
var _msg_t := 0.0
var _msg_d := 1.0
var _grito := ""
var _grito_t := 0.0
var _disse := false
var _done := false
var _trem := 0.0
var _chocalho := 0.0
var _font: Font
var _bg: Texture2D
var _ad: Texture2D
var _crate: Texture2D
var _dog: Texture2D
var _gen: Texture2D
var _bur: Texture2D
var _cai_ad: Texture2D   # folha do tombo: linha 0 de barriga (pra frente), linha 1 de costas
var _caco: Texture2D
var _caixas := []        # engradados soltos no tombo {p, v, r, vr, q}
var _tras := false       # caiu de costas?
var _gar: Texture2D

func _init(p_pilhas: Array = [1, 2, 3]) -> void:
	pilhas = p_pilhas

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	_bg = load("res://assets/ui/minigames/calcada_bg.png")
	_ad = load("res://assets/ui/minigames/adilson_carrega.png")
	_crate = load("res://assets/props/cena/fx_engradado.png")
	_dog = load("res://assets/ui/minigames/fiado_sheet.png")
	_gen = load("res://assets/ui/minigames/genivaldo_bebado.png")
	_bur = load("res://assets/ui/minigames/calcada_buraco.png")
	_cai_ad = load("res://assets/ui/minigames/adilson_tombo.png")
	_caco = load("res://assets/props/cena/fx_garrafa_quebrada.png")
	_gar = load("res://assets/props/cena/fx_garrafa.png")
	for n in pilhas: total += int(n) * POR_CAIXA
	garrafas = total
	Sfx.music("equilibra")
	_nova_viagem()

func _n() -> int: return int(pilhas[mini(viagem, pilhas.size() - 1)])
func _dur() -> float: return 7.0 + 1.0 * _n()

func _nova_viagem() -> void:
	prog = 0.0; foot = 0.0; alvo = 0.0; topo = 0.0; vt = 0.0; _pausa = 1.3; _down = 0.0; _geni = {}; _fiado = -1.0; _caixas = []
	var n := _n()
	_ev = []
	if n == 2: _ev = [{"k": "buraco", "p": 0.35}, {"k": "fiado", "p": 0.7}]
	elif n >= 3: _ev = [{"k": "geni", "p": 0.2}, {"k": "buraco", "p": 0.55}, {"k": "geni", "p": 0.72}]
	_fala_msg(["", "ARRASTE o dedo: fique embaixo da pilha!", "Dois agora. Olha o buraco!", "Três! E o Genivaldo tá com sede: TOQUE nele!"][mini(n, 3)], UiTheme.YELLOW, 2.6)

func _fala_msg(t: String, c: Color, s := 1.4) -> void:
	_msg = t; _msg_col = c; _msg_t = s; _msg_d = s

func _process(delta: float) -> void:
	# passos curtos: no robô (tempo acelerado) a física não pode dar salto
	var resto := minf(delta, 1.5)
	while resto > 0.0 and not _done:
		var dt := minf(resto, 1.0 / 60.0)
		_passo(dt); resto -= dt
	queue_redraw()

func _passo(d: float) -> void:
	_t += d
	_msg_t -= d; _grito_t -= d; _chocalho -= d
	_trem = maxf(0.0, _trem - d * 3.0)
	for g in _voa:
		g["v"] = (g["v"] as Vector2) + Vector2(0, 620) * d
		g["p"] = (g["p"] as Vector2) + (g["v"] as Vector2) * d
		g["r"] = float(g["r"]) + 9.0 * d
		if g.has("caco") and (g["p"] as Vector2).y > 6.0:   # chegou no chão: vira caco e fica
			g["p"] = Vector2((g["p"] as Vector2).x, 6.0); g["v"] = Vector2.ZERO; g["r"] = 0.0
			if _pausa <= 0.0 and _down <= 0.0: g["p"] -= Vector2(_folga / _dur() * d, 0)   # o caco fica pra trás com a calçada
			g["chao"] = float(g.get("chao", 0.0)) + d
	_voa = _voa.filter(func(g): return (g["p"] as Vector2).y < 60.0 and float(g.get("chao", 0.0)) < 1.6)
	if not _geni.is_empty():
		if _geni["foge"]: _geni["x"] = float(_geni["x"]) + 260.0 * d
	if _pausa > 0.0:   # respiro: o dedo pode continuar na tela, a conta recomeça de onde ele estiver
		_pausa -= d; _d0 = _dx; _a0 = foot; return
	if _down > 0.0:
		var antes := TOMBO - _down
		_down -= d
		_cai_caixas(d)
		if antes < BATE and TOMBO - _down >= BATE: _trem = 1.6; Sfx.play("tombo", -2)   # corpo no chão
		if _down <= 0.0: _caixas = []; _passa_buraco(); foot = 0.0; alvo = 0.0; topo = 0.0; vt = 0.0; _pausa = 0.5
		return
	# pé vai atrás do dedo; a pilha foge pro lado em que ela pende (vassoura na mão)
	var kv := float(Input.is_action_pressed("ui_right")) - float(Input.is_action_pressed("ui_left"))
	if kv != 0.0: alvo += kv * 230.0 * d
	if autoplay: alvo = topo + vt * 0.75
	var lim := size.x * 0.3
	alvo = clampf(alvo, -lim, lim)
	foot = move_toward(foot, alvo, 430.0 * d)
	var n := _n()
	var peso: float = [0.0, 1.4, 2.0, 2.7][mini(n, 3)] * (1.0 + 0.25 * float(GS.f("mg_handicap", 0.0)))
	vt += (topo - foot) * peso * d
	vt += (sin(_t * 1.9) * 13.0 + sin(_t * 3.7 + 1.0) * 8.0) * (0.7 + 0.2 * n) * d
	vt *= pow(0.62, d)
	topo += vt * d
	var torto := topo - foot
	if absf(torto) > SOLTA:
		_cai -= d
		if _chocalho <= 0.0: _chocalho = 0.7; Sfx.play("garrafas_balanca", -8)
		if not _disse:
			_disse = true; Sfx.say("adilson", "en_1"); _diz("Calma, calma, calma... ai, minha coluna!")
		if _cai <= 0.0: _cai = 0.55; _perde(1, signf(torto))
	else: _cai = minf(_cai + d, 0.3)
	if absf(torto) > TOMBA: _tombo(); return
	prog += d / _dur()
	for e in _ev:
		var falta: float = (float(e["p"]) - prog) * _dur()
		if e["k"] == "buraco" and not e.has("aviso") and _x_buraco(e) - foot < 190.0 and _x_buraco(e) - foot > 0.0:
			e["aviso"] = true; _fala_msg("BURACO!", UiTheme.RED, 1.1)
		if not e.has("aviso") and falta < 1.1 and e["k"] != "buraco":
			e["aviso"] = true
			match e["k"]:
				"fiado": _fala_msg("O FIADO!", UiTheme.RED, 1.1); Sfx.play("latido", -5)
				"geni":
					_geni = {"x": size.x * 0.62, "foge": false}
					_fala_msg("TOQUE NO GENIVALDO!", UiTheme.RED, 1.6)
					var fg: Array = GENI[0 if float(e["p"]) < 0.5 else 1]
					Sfx.say("genivaldo", fg[1]); _geni["fala"] = fg[0]
		if e["k"] == "buraco": falta = 0.0 if _x_buraco(e) <= foot + 6.0 else 1.0   # só quando o pé chega nele
		if not e.has("feito") and falta <= 0.0 and e["k"] != "geni":
			e["feito"] = true
			_trem = 1.0
			Sfx.play("meme_bonk" if e["k"] == "buraco" else "meme_boing", -4)
			vt += 50.0 * (1.0 if e["k"] == "buraco" else -1.0)
	if not _geni.is_empty() and not _geni["foge"]:
		_geni["x"] = move_toward(float(_geni["x"]), foot + 46.0, 128.0 * d)
		if autoplay and randf() < 1.2 * d: _espanta()
		elif absf(float(_geni["x"]) - (foot + 46.0)) < 3.0:
			_perde(3, 1.0); vt += 38.0; _geni["foge"] = true
			_fala_msg("ELE LEVOU TRÊS!", UiTheme.RED)
	if prog >= 1.0: _chegou()

func _diz(t: String) -> void: _grito = t; _grito_t = 1.9

func _perde(q: int, lado: float) -> void:
	q = mini(q, garrafas)
	garrafas -= q
	for i in q:
		_voa.append({"p": Vector2(topo + lado * 24.0, -150.0 - 40.0 * _n()), "v": Vector2(lado * randf_range(60, 150), randf_range(-170, -60)), "r": randf() * TAU})
	if q > 0: Sfx.play("garrafa", -2)

const TOMBO := 2.5       # duração do tombo inteiro: cai, fica vendo estrela, levanta
const BATE := 0.62       # segundo em que o corpo encosta no chão
func _tombo() -> void:
	var torto := topo - foot
	_tras = torto < 0.0; _grito_t = 0.0
	_down = TOMBO; _trem = 0.8
	Sfx.play("garrafas_balanca", -2)
	# cada engradado voa pro lado em que a pilha pendeu, quica e se espatifa
	var lado := signf(torto) if torto != 0.0 else 1.0
	for i in _n():
		_caixas.append({"p": Vector2(foot + torto * 0.5, -MAOS_ALT - CX * 0.6 * i), "v": Vector2(lado * (95.0 + 62.0 * i), -120.0 - 45.0 * i), "r": 0.0, "vr": lado * (3.2 + i), "q": 0})
	_fala_msg(["CAIU TUDO!", "OLHA A CERVEJA!", "QUEBROU? QUEBROU."][randi() % 3], UiTheme.RED, 1.5)
	_geni = {}
	_vai_perder = 1 + _n()

## Levantou já depois do buraco: ele não pega mais ninguém por trás.
func _passa_buraco() -> void:
	for e in _ev:
		if e["k"] == "buraco" and _x_buraco(e) <= 12.0: e["feito"] = true; e["aviso"] = true

const MAOS_ALT := 125.0
var _vai_perder := 0
func _cai_caixas(d: float) -> void:
	for c in _caixas:
		if int(c["q"]) >= 3: continue
		var v: Vector2 = c["v"]; v.y += 760.0 * d
		var p: Vector2 = c["p"]; p += v * d
		c["r"] = float(c["r"]) + float(c["vr"]) * d
		if p.y > -CX * 0.36 and v.y > 0.0:
			p.y = -CX * 0.36
			c["q"] = int(c["q"]) + 1
			if int(c["q"]) == 1:
				Sfx.play("caixa_quebra", -2); _trem = maxf(_trem, 1.0)
				var q := ceili(float(_vai_perder) / float(maxi(1, _caixas.filter(func(o): return int(o["q"]) == 0).size() + 1)))
				_vai_perder -= q; _quebra(q, p)
			v = Vector2(v.x * 0.45, -v.y * 0.32); c["vr"] = float(c["vr"]) * 0.4
			if int(c["q"]) >= 3: v = Vector2.ZERO; c["r"] = roundf(float(c["r"]) / (PI / 2.0)) * (PI / 2.0)
		c["v"] = v; c["p"] = p

## Garrafas que saltam do engradado quando ele bate.
func _quebra(q: int, onde: Vector2) -> void:
	q = mini(q, garrafas); garrafas -= q
	for i in q:
		_voa.append({"p": onde, "v": Vector2(randf_range(-170, 170), randf_range(-260, -130)), "r": randf() * TAU, "caco": true})
	if q > 0: Sfx.play("garrafa", -3)

func _espanta() -> void:
	if _geni.is_empty() or _geni["foge"]: return
	_geni["foge"] = true
	Sfx.play("meme_apito", -8)
	_fala_msg("XÔ, GENIVALDO!", UiTheme.GREEN, 1.0)

func _chegou() -> void:
	viagem += 1
	Sfx.play("cadeira", -4)
	if viagem < pilhas.size():
		Sfx.play("combo", -6)
		_nova_viagem()
		return
	_done = true
	var pct := float(garrafas) / float(maxi(total, 1))
	_fala_msg("ENTREGUE! %d de %d garrafas" % [garrafas, total], UiTheme.GREEN if pct >= 0.5 else UiTheme.RED, 9.0)
	Sfx.play("vitoria" if pct >= 0.5 else "meme_trombone", -5)
	await get_tree().create_timer(1.7).timeout
	finished.emit({"score": garrafas, "total": total, "pct": pct, "win": pct >= 0.5})

func _rect_geni() -> Rect2:
	if _geni.is_empty(): return Rect2()
	var p := _chao(float(_geni["x"]))
	return Rect2(p.x - 62, p.y - 170, 124, 190)

func _gui_input(e: InputEvent) -> void:
	if _done: return
	if e is InputEventScreenTouch or e is InputEventScreenDrag: _so_toque = true
	elif _so_toque: return   # o toque também chega como mouse: vale um só
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT):
		var id: int = e.index if e is InputEventScreenTouch else 0
		if e.pressed:
			if _rect_geni().has_point(e.position): _espanta()
			elif _dedo < 0: _dedo = id; _dx = e.position.x; _d0 = _dx; _a0 = foot
		elif id == _dedo: _dedo = -1; alvo = foot
		accept_event()
	elif e is InputEventScreenDrag or e is InputEventMouseMotion:
		var id2: int = e.index if e is InputEventScreenDrag else 0
		if id2 == _dedo:
			_dx = e.position.x
			if _pausa <= 0.0 and _down <= 0.0: alvo = _a0 + (_dx - _d0) * 1.25
			accept_event()

# ------------------------------------------------------------------ DESENHO
var _chao_y := 0.0
func _chao(x: float) -> Vector2: return Vector2(size.x * 0.44 + x, _chao_y)

var _folga := 400.0
## Lugar do buraco na tela, contado a partir do meio: anda junto com a calçada.
func _x_buraco(e: Dictionary) -> float: return (float(e["p"]) - prog) * _folga

func _draw() -> void:
	var W := size.x; var H := size.y
	_chao_y = H - 58.0
	var tr := Vector2(randf_range(-4, 4), randf_range(-3, 3)) * minf(_trem, 1.0) if _trem > 0.0 else Vector2.ZERO
	draw_set_transform(tr, 0, Vector2.ONE)
	var k := maxf(H / 336.0, W * 1.45 / 792.0)
	var folga := 792.0 * k - W
	var pan := folga * clampf(prog, 0.0, 1.0)
	if _bg: draw_texture_rect(_bg, Rect2(-pan, H - 336.0 * k, 792.0 * k, 336.0 * k), false)
	_folga = folga
	for e in _ev:
		var dx: float = (float(e["p"]) - prog) * _dur()
		if e["k"] == "buraco" and _bur:   # colado na calçada desde o começo da viagem: entra pela direita e sai pela esquerda
			var c := _chao(_x_buraco(e))
			if c.x > -80.0 and c.x < W + 80.0:
				draw_texture_rect(_bur, Rect2(c.x - 63, c.y - 78, 126, 100.5), false)
		elif e["k"] == "fiado" and e.has("aviso") and _dog and dx > -1.2:
			var cx := _chao(foot + dx * 330.0)
			var fr := int(_t * 14.0) % 6
			draw_texture_rect_region(_dog, Rect2(cx.x - 62, cx.y - 88, 124, 124), Rect2(fr * 96, 96, 96, 96))
	if not _geni.is_empty() and _gen:
		var gp := _chao(float(_geni["x"]))
		var g8 := int(_t * (14.0 if _geni["foge"] else 8.0)) % 8
		draw_circle(gp + Vector2(0, 2), 26, Color(0, 0, 0, 0.18))
		draw_texture_rect_region(_gen, Rect2(gp.x - 72, gp.y - 142, 144, 144), Rect2(g8 * 128, 0, 128, 128))
		if not _geni["foge"]:
			MgUi.balao(self, gp + Vector2(20, -176), String(_geni.get("fala", "")), 210.0, 14)
			MgUi.cap(self, gp + Vector2(0, -62), 22, Color("b03a2a"), 0.0, fposmod(_t * 1.6, 1.0), "hand", "")
	_adilson()
	for g in _voa:
		var pg := _chao(0) + (g["p"] as Vector2)
		draw_set_transform(pg + tr, float(g["r"]), Vector2.ONE)
		if g.has("chao") and _caco: draw_texture_rect(_caco, Rect2(-20, -26, 40, 40), false, Color(1, 1, 1, clampf((1.6 - float(g["chao"])) * 3.0, 0.0, 1.0)))
		elif _gar: draw_texture_rect(_gar, Rect2(-20, -20, 40, 40), false)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# HUD
	MgUi.faixa(self, 0, 46, W, 0.6)
	_text("LEVA A CERVEJA PRO BAR", Vector2(W * 0.5, 20), 17, UiTheme.YELLOW)
	_text("Viagem %d de %d" % [mini(viagem + 1, pilhas.size()), pilhas.size()], Vector2(76, 30), 15, UiTheme.CREAM)
	_text("Garrafas: %d/%d" % [garrafas, total], Vector2(W - 88, 30), 15, UiTheme.CREAM if garrafas > total * 0.5 else UiTheme.RED)
	var pw := W * 0.34
	draw_rect(Rect2(W / 2 - pw / 2, 28, pw, 9), Color("3a302a"))
	draw_rect(Rect2(W / 2 - pw / 2, 28, pw * clampf(prog, 0, 1), 9), UiTheme.GREEN)
	draw_rect(Rect2(W / 2 - pw / 2, 28, pw, 9), UiTheme.CREAM, false, 1.0)
	if _msg_t > 0.0 and _msg != "":
		if _msg.length() <= 16: MgUi.estouro(self, Vector2(W / 2, 98), _msg, 30, Color("ff5a3c") if _msg_col == UiTheme.RED else Color("2fb457"), _msg_d - _msg_t, _msg_d)
		else: _text(_msg, Vector2(W / 2, 74), 20, Color("ff8468") if _msg_col == UiTheme.RED else _msg_col)
	if _grito_t > 0.0: MgUi.balao(self, _chao(foot) + Vector2(-70, -92), _grito, 190.0, 14)
	# pista do dedo: trilho com a tampinha andando no lugar do pé
	var ty := H - 20.0
	draw_line(Vector2(W * 0.14, ty), Vector2(W * 0.74, ty), Color(0, 0, 0, 0.45), 8.0)
	draw_line(Vector2(W * 0.14, ty), Vector2(W * 0.74, ty), Color(UiTheme.CREAM, 0.5), 2.0)
	MgUi.cap(self, Vector2(_chao(foot).x, ty - 2), 15, Color("2f78a8"), 1.0 if _dedo >= 0 else 0.0, 0.0 if _dedo >= 0 else fposmod(_t * 1.2, 1.0))

func _adilson() -> void:
	var p := _chao(foot)
	var fw := 92.0
	if _down > 0.0:
		var tt := TOMBO - _down
		var q := 0
		if tt < 0.9: q = int(tt / 0.9 * 15.0)
		elif _down > 0.6: q = 14
		else: q = int(_down / 0.6 * 14.0)       # levanta: a queda de trás pra frente
		q = clampi(q, 0 if tt >= 0.9 else 2, 14)
		if tt >= 0.9 and q < 5: q = 5            # termina em pé, sem engradado na cabeça
		draw_circle(p + Vector2(0, 2), 30, Color(0, 0, 0, 0.18))
		if _cai_ad: draw_texture_rect_region(_cai_ad, Rect2(p.x - 58 * ESC, p.y - 120 * ESC, 128 * ESC, 128 * ESC), Rect2(q * 128, 128 if _tras else 0, 128, 128))
		if tt > 0.9 and _down > 0.6:
			var cab := p + (Vector2(-34, -34) if _tras else Vector2(62, -40))
			for i in 4:
				var a := _t * 5.0 + i * TAU / 4.0
				_estrela(cab + Vector2(cos(a) * 26, sin(a) * 9 - 14), 7.0)
		for c in _caixas:
			draw_set_transform(_chao(0) + (c["p"] as Vector2), float(c["r"]), Vector2.ONE)
			if _crate: draw_texture_rect(_crate, Rect2(-CX / 2, -CX / 2, CX, CX), false)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		return
	draw_circle(p + Vector2(0, 2), 24, Color(0, 0, 0, 0.22))
	var fr := int(_t * 9.0) % 8 if _pausa <= 0.0 else 0
	var pes: float = PES
	if _ad: draw_texture_rect_region(_ad, Rect2(p.x - 46 * ESC, p.y - pes * ESC, fw * ESC, fw * ESC), Rect2(fr * fw, 0, fw, fw))
	var torto := topo - foot
	var base := p + Vector2(MAOS.x, MAOS.y) * ESC
	var ang := clampf(torto / (75.0 if _n() == 1 else 130.0), -0.7, 0.7)
	for i in _n():   # cada andar da pilha escorrega um pouco mais que o de baixo
		var f := float(i + 1) / float(_n())
		var c := base + Vector2(torto * (0.14 + 0.62 * float(i) / float(maxi(_n() - 1, 1))), -CX * 0.375 - CX * 0.6 * i)
		draw_set_transform(c, ang * (0.5 + 0.5 * f) + (sin(_t * 26.0) * 0.03 if absf(torto) > SOLTA else 0.0), Vector2.ONE)
		if _crate: draw_texture_rect(_crate, Rect2(-CX / 2, -CX / 2, CX, CX), false)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

func onde_onomato() -> Vector2: return _chao(foot) + Vector2(150, -95)

func _estrela(c: Vector2, r: float) -> void:
	var pts := PackedVector2Array()
	for i in 10: pts.append(c + Vector2.from_angle(TAU * i / 10.0 - PI / 2) * (r if i % 2 == 0 else r * 0.45))
	draw_colored_polygon(pts, Color("ffd93b"))
	pts.append(pts[0]); draw_polyline(pts, Color("3a2012"), 1.5, true)

const PES := 78.0                  # linha do pé dentro do quadro de 92
const MAOS := Vector2(0, -54)      # palmas das mãos, medidas a partir do pé

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	s = Pc.t(s)
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0, 0, 0, 0.9))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
