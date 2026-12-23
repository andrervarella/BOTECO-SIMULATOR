extends Control
## APARTAR A BRIGA (21/12/2026): o Osvaldo no meio de dois brigões. Gesto próprio:
## - quem vai avançar pisca vermelho e grita; DESLIZE O DEDO pro lado dele para empurrar de volta.
## - quando os dois avançam juntos: SEGURE O DEDO no meio (abraço de urso no par).
## - de vez em quando voa uma cadeira: TOQUE nela para pegar no ar.
## Errou: o soco pega no outro (o brigômetro sobe) ou no próprio Osvaldo (pastelão garantido).
## Aguentou até o fim: os dois se acalmam e (sempre) pedem uma pra fazer as pazes.

signal finished(result: Dictionary)

const GRITO := ["VEM, SEU...!", "SEGURA EU!", "TU FALOU DA MINHA MÃE?", "ME SOLTA QUE EU RESOLVO!", "É HOJE!", "REPETE SE FOR HOMEM!"]
const ACERTO := ["Ô, ô, ô, CALMA!", "Aqui não, rapaz!", "Vai pra trás!", "Senta essa bunda!", "Respeita o balcão!"]
const LEVOU := ["O soco pegou no Osvaldo!", "O Osvaldo levou um tapa de graça!", "Sobrou pro dono do bar!"]

var pa := "naldo"
var pb := "gumercindo"
var pulso := 3
var autoplay := false
var _font: Font
var _bg: Texture2D
var _tex := {}
var _osv: Texture2D
var _t := 0.0
var rodadas := 8
var feitas := 0
var acertos := 0
var brigometro := 0.0
var levou := 0
var ataque := {}          # {"lado": -1/1/0(os dois), "t": tempo até o golpe, "tmax"}
var espera := 1.2
var empurra := [0.0, 0.0] # recuo visual de cada um
var cadeira := {}         # {"p", "v", "t"}
var cadeiras := 0
var msg := ""
var msg_t := 0.0
var golpe := {}
var _shake := 0.0
var _down := Vector2.ZERO
var _down_t := 0.0
var _segura := false
var _press := false
var done := false
var _auto_t := 0.0
var mesa := []
var reacao := ""
var reacao_t := -9.0

func _init(p_a: String, p_b: String, p_pulso: int) -> void:
	pa = p_a; pb = p_b; pulso = p_pulso

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	_bg = load(BarFundo.BG)
	mesa = BarFundo.sorteia([pa, pb, "osvaldo"], 3)
	for p in [pa, pb, "osvaldo"]:
		var path := "res://assets/chars/%s.png" % p
		if ResourceLoader.exists(path): _tex[p] = load(path)
	msg = "Deslize pro lado de quem avança! Os dois juntos: SEGURE no meio."
	msg_t = 3.0

func _janela() -> float:
	return clampf(1.15 + 0.08 * pulso - 0.12 * float(GS.f("mg_handicap", 0.0)) - 0.04 * feitas, 0.55, 1.5)

func _process(delta: float) -> void:
	_t += delta; msg_t -= delta
	_shake = maxf(0.0, _shake - delta * 3.0)
	for i in 2: empurra[i] = move_toward(empurra[i], 0.0, delta * 1.6)
	if not golpe.is_empty():
		golpe["t"] = float(golpe["t"]) + delta
		if float(golpe["t"]) > 0.6: golpe = {}
	if done:
		queue_redraw(); return
	if ataque.is_empty():
		espera -= delta
		if espera <= 0.0:
			if feitas >= rodadas:
				_fim(); return
			var r := randf()
			var lado := -1 if r < 0.42 else (1 if r < 0.84 else 0)
			if feitas < 2 and lado == 0: lado = -1     # primeiro aprende o empurrão, depois o abraço
			var tm := _janela() * (1.3 if lado == 0 else 1.0)
			ataque = {"lado": lado, "t": tm, "tmax": tm, "grito": GRITO[randi() % GRITO.size()]}
			Sfx.play("ooh" if lado == 0 else "meme_scratch", -8)
	else:
		ataque["t"] = float(ataque["t"]) - delta
		if int(ataque["lado"]) == 0 and _segura and Time.get_ticks_msec() / 1000.0 - _down_t > 0.45:
			_sucesso(0)
		elif float(ataque["t"]) <= 0.0:
			_falhou()
	# cadeira voando (de vez em quando)
	if cadeira.is_empty() and feitas >= 3 and randf() < delta * 0.18:
		var de_esq := randf() < 0.5
		cadeira = {"p": Vector2(-30 if de_esq else size.x + 30, size.y * 0.35), "v": Vector2(260 if de_esq else -260, -60), "rot": 0.0}
		Sfx.play("cadeira", -8)
	if not cadeira.is_empty():
		cadeira["v"] = Vector2(cadeira["v"]) + Vector2(0, 260) * delta
		cadeira["p"] = Vector2(cadeira["p"]) + Vector2(cadeira["v"]) * delta
		cadeira["rot"] = float(cadeira["rot"]) + delta * 8.0
		var cp: Vector2 = cadeira["p"]
		if cp.y > size.y + 40 or cp.x < -60 or cp.x > size.x + 60:
			cadeira = {}
			brigometro = minf(1.0, brigometro + 0.1)
			_msg("A cadeira quebrou no chão! O Fiado se escondeu.")
			Sfx.play("tombo", -6)
	if autoplay: _auto(delta)
	queue_redraw()

func _sucesso(lado: int) -> void:
	acertos += 1; feitas += 1
	if lado == 0: empurra = [1.0, 1.0]
	else: empurra[0 if lado < 0 else 1] = 1.0
	ataque = {}
	espera = randf_range(0.5, 1.1)
	Sfx.play("meme_bonk" if lado != 0 else "soco_mesa", -6)
	_msg(("ABRAÇO DE URSO! " if lado == 0 else "") + ACERTO[randi() % ACERTO.size()])
	brigometro = maxf(0.0, brigometro - 0.05)
	reacao = "festa"; reacao_t = _t

func _falhou() -> void:
	feitas += 1
	var lado: int = ataque["lado"]
	ataque = {}
	espera = randf_range(0.7, 1.2)
	_shake = 1.0
	reacao = "susto"; reacao_t = _t
	if randf() < 0.4:
		levou += 1
		golpe = {"p": Vector2(size.x / 2, size.y * 0.5), "t": 0.0, "txt": "POW!"}
		_msg(LEVOU[randi() % LEVOU.size()])
		Sfx.play("meme_boom", -6)
	else:
		brigometro = minf(1.0, brigometro + 0.28)
		var alvo := size.x * (0.68 if lado <= 0 else 0.32)
		golpe = {"p": Vector2(alvo, size.y * 0.5), "t": 0.0, "txt": "PLOFT!"}
		_msg("Passou! O %s acertou o %s!" % [_nome(pa if lado <= 0 else pb), _nome(pb if lado <= 0 else pa)])
		Sfx.play("tombo", -4)
	if brigometro >= 1.0: _fim()

func _nome(p: String) -> String: return String(GS.NAMES.get(p, p)).split(" ")[0]

func _msg(t: String) -> void:
	msg = t; msg_t = 1.6

func _fim() -> void:
	done = true
	var win := brigometro < 1.0 and acertos >= int(rodadas * 0.6)
	msg = ("APARTOU! Os dois se abraçaram e pediram uma pra fazer as pazes. No fiado." if win
		else "VIROU BANGUE-BANGUE! Mesa no chão, copo voando e o Fiado latindo pra todo mundo.")
	msg_t = 9.0
	Sfx.play("vitoria" if win else "fracasso", -4)
	await get_tree().create_timer(1.8).timeout
	if is_inside_tree():
		finished.emit({"win": win, "score": acertos, "ok": acertos, "levou": levou, "cadeiras": cadeiras})

# ------------------------------------------------------------------ entrada
func _gui_input(e: InputEvent) -> void:
	if done: return
	var p := Vector2.ZERO; var down := false; var up := false
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT):
		p = e.position; down = e.pressed; up = not e.pressed
	else:
		return
	accept_event()
	if down:
		if _press: return
		_press = true
		_down = p; _down_t = Time.get_ticks_msec() / 1000.0
		# pegar a cadeira no ar
		if not cadeira.is_empty() and p.distance_to(Vector2(cadeira["p"])) < 50.0:
			cadeira = {}; cadeiras += 1
			_msg("Pegou a cadeira no ar! O bar aplaudiu.")
			Sfx.play("meme_tada", -6)
			return
		_segura = true
	elif up:
		if not _press: return
		_press = false
		_segura = false
		var d := p - _down
		if absf(d.x) > 40.0 and not ataque.is_empty():
			var lado_sw := -1 if d.x < 0 else 1
			var lado_at: int = ataque["lado"]
			if lado_at == lado_sw: _sucesso(lado_at)
			elif lado_at != 0:
				_msg("Empurrou o lado errado! O outro ficou livre...")
				ataque["t"] = minf(float(ataque["t"]), 0.15)

func _auto(delta: float) -> void:
	_auto_t += delta
	if ataque.is_empty() or _auto_t < 0.3: return
	_auto_t = 0.0
	if randf() < 0.8:
		if int(ataque["lado"]) == 0: _sucesso(0)
		else: _sucesso(int(ataque["lado"]))

# ------------------------------------------------------------------ desenho
func _draw() -> void:
	var W := size.x; var H := size.y
	var sh := Vector2(randf_range(-5, 5), randf_range(-4, 4)) * _shake
	draw_set_transform(sh)
	if _bg:
		var kk: Array = MgUi.cover(self, _bg, W, H, Color(0.7, 0.65, 0.6))
		BarFundo.desenha(self, kk[0], kk[1], _t, mesa, reacao, _t - reacao_t)
	draw_rect(Rect2(0, 0, W, H), Color(0.1, 0.02, 0.0, 0.25 + 0.2 * brigometro))
	var chao := H * 0.86
	var sc := clampf(H / 165.0, 1.8, 3.0)
	var cell := 64.0
	var walk := int(_t * 8.0) % 5
	for i in 2:
		var pid: String = pa if i == 0 else pb
		var dir := 1.0 if i == 0 else -1.0
		var avanca := 0.0
		var vermelho := 0.0
		if not ataque.is_empty() and (int(ataque["lado"]) == 0 or (int(ataque["lado"]) < 0) == (i == 0)):
			var fr: float = 1.0 - float(ataque["t"]) / float(ataque["tmax"])
			avanca = fr * 0.22
			vermelho = 0.5 + 0.5 * sin(_t * 30.0)
		var x: float = W * (0.5 - dir * (0.27 - avanca * 0.8 + 0.1 * float(empurra[i])))
		var tex: Texture2D = _tex.get(pid)
		var row := 1 if i == 0 else 3
		var r := Rect2(x - cell * sc / 2, chao - cell * sc, cell * sc, cell * sc)
		draw_circle(Vector2(x, chao - 4), 20 * sc * 0.5, Color(0, 0, 0, 0.35))
		if tex: draw_texture_rect_region(tex, r, Rect2(walk * cell if avanca > 0.02 else 0.0, row * cell, cell, cell), Color(1, 1.0 - 0.5 * vermelho, 1.0 - 0.5 * vermelho))
		if vermelho > 0.0 and not ataque.is_empty():
			_balao(Vector2(x, r.position.y + 6), String(ataque["grito"]))
			var seta := "<<<" if i == 0 else ">>>"
			if int(ataque["lado"]) != 0: _text(("DESLIZA " + seta) if i == 0 else (seta + " DESLIZA"), Vector2(x, chao + 16), 13, UiTheme.YELLOW)
	# o Osvaldo no meio
	if _osv == null: _osv = _tex.get("osvaldo")
	var ro := Rect2(W / 2 - cell * sc / 2, chao - cell * sc, cell * sc, cell * sc)
	if _osv: draw_texture_rect_region(_osv, ro, Rect2(0, 0, cell, cell))
	if not ataque.is_empty() and int(ataque["lado"]) == 0:
		var fr2: float = clampf((Time.get_ticks_msec() / 1000.0 - _down_t) / 0.45, 0, 1) if _segura else 0.0
		var rc := Vector2(W / 2, chao - cell * sc * 0.35)
		draw_arc(rc, 30, -PI / 2, -PI / 2 + TAU * fr2, 32, UiTheme.GREEN, 6.0)
		draw_arc(rc, 30 + 6 * sin(_t * 10), 0, TAU, 32, Color(UiTheme.YELLOW, 0.7), 2.0)
		_text("SEGURA NO MEIO!", Vector2(W / 2, chao - cell * sc - 8), 16, UiTheme.YELLOW)
	# cadeira voando
	if not cadeira.is_empty():
		var cp: Vector2 = cadeira["p"]
		draw_set_transform(cp + sh, float(cadeira["rot"]))
		draw_rect(Rect2(-14, -14, 28, 6), Color("c0392b"))
		draw_rect(Rect2(-14, -14, 6, 30), Color("c0392b"))
		draw_rect(Rect2(8, -8, 6, 24), Color("c0392b"))
		draw_set_transform(sh)
		_text("TOCA!", cp + Vector2(0, -24), 11, UiTheme.YELLOW)
	if not golpe.is_empty():
		var tt: float = golpe["t"]
		var k := 1.0 + tt * 1.5
		_estrela(Vector2(golpe["p"]), 30 * k, Color(1, 0.85, 0.2, 1.0 - tt))
		_text(String(golpe["txt"]), Vector2(golpe["p"]) + Vector2(0, 6), int(22 * k), Color(0.8, 0.1, 0.1, 1.0 - tt))
	draw_set_transform(Vector2.ZERO)
	# HUD
	MgUi.faixa(self, 0, 44, W)
	_text("APARTA A BRIGA: %s x %s" % [_nome(pa).to_upper(), _nome(pb).to_upper()], Vector2(W / 2, 18), 15, UiTheme.YELLOW)
	var bw := minf(260.0, W * 0.4); var bx := W / 2 - bw / 2
	draw_rect(Rect2(bx, 26, bw, 9), Color("3a302a"))
	draw_rect(Rect2(bx, 26, bw * brigometro, 9), UiTheme.GREEN.lerp(UiTheme.RED, brigometro))
	draw_rect(Rect2(bx, 26, bw, 9), UiTheme.CREAM, false, 1.0)
	_text("BRIGÔMETRO", Vector2(bx - 54, 35), 10, UiTheme.CREAM)
	_text("%d/%d" % [feitas, rodadas], Vector2(bx + bw + 26, 35), 10, UiTheme.CREAM)
	if msg_t > 0.0:
		var mw := _font.get_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 24
		draw_rect(Rect2(W / 2 - mw / 2, 50, mw, 24), Color(0.06, 0.04, 0.03, 0.85))
		_text(msg, Vector2(W / 2, 67), 13, UiTheme.CREAM)

func _estrela(c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 16:
		var a := TAU * i / 16.0
		pts.append(c + Vector2.from_angle(a) * (r if i % 2 == 0 else r * 0.5))
	draw_colored_polygon(pts, col)

func _balao(ponta: Vector2, t: String) -> void:
	var w := _font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 16
	var r := Rect2(ponta.x - w / 2, ponta.y - 32, w, 22)
	draw_rect(r, Color("fff2e0"))
	draw_rect(r, Color("b02a1a"), false, 2.0)
	draw_string(_font, r.position + Vector2(8, 16), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("8a1a10"))

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.85))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
