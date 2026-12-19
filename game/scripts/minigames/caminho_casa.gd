extends Control
## Achar o caminho de casa: o Genivaldo volta pra casa pela SARJETA, balançando.
## Toque na esquerda ou na direita (ou ← →) para escorar ele de volta pra sarjeta.
## Ir pro meio da rua (buzinaço), subir na calçada e trombar, cair no bueiro, no lixo ou no pinscher
## custa um tombo. Três tombos e ele dorme na rua.

signal finished(result: Dictionary)

const DIST := 100.0      # metros até o portão
const SPEED := 4.2       # metros por segundo

var who := "genivaldo"
var helper := "osvaldo"
var lives := 3
var x := 0.0             # -1..1 dentro da calçada
var vx := 0.0
var drift := 0.0
var dist := 0.0
var obs := []            # {d (metro), x (-1..1), kind}
var msg := "Mantenha o Genivaldo na SARJETA: toque esquerda / direita pra escorar!"
var msg_col := Color.WHITE
var line := "Eu tô bem... eu tô ótimo... cadê minha casa?"
var _font: Font
var _tex: Texture2D
var _bg: Texture2D
var _obj := {}
var _t := 0.0
var _stun := 0.0
var _done := false
var autoplay := false
var _push := 0.0

func _init(p_helper := "osvaldo") -> void:
	helper = p_helper

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	_tex = load("res://assets/chars/%s.png" % who)
	_bg = load("res://assets/ui/minigames/rua_noite.png")
	for k in ["bueiro", "lixo", "cone", "pinscher"]:
		_obj[k] = load("res://assets/ui/minigames/rua_%s.png" % k)
	var kinds := ["bueiro", "lixo", "cone", "pinscher", "bueiro", "cone"]
	var d := 14.0
	while d < DIST - 6:
		obs.append({"d": d, "x": randf_range(-0.55, 0.55), "kind": kinds[randi() % kinds.size()]})
		d += randf_range(8.0, 12.0)

func _process(delta: float) -> void:
	if _done:
		queue_redraw(); return
	_t += delta
	_stun = maxf(0.0, _stun - delta)
	_push = maxf(0.0, _push - delta * 4)
	# o bêbado tem vontade própria: puxa pra um lado, muda de ideia
	drift += randf_range(-1.0, 1.0) * delta * 3.2
	drift = clampf(drift, -1.1, 1.1)
	if randf() < delta * 0.6: drift = -drift * 0.8
	vx += drift * delta * 1.25
	vx *= pow(0.35, delta)
	if autoplay:
		var alvo := 0.0
		for o in obs:
			var ahead: float = o["d"] - dist
			if ahead > 0 and ahead < 8 and absf(o["x"] - x) < 0.45:
				alvo = -0.75 if o["x"] > x else 0.75
		if x < alvo - 0.15 and randf() < 0.3: _nudge(1)
		elif x > alvo + 0.15 and randf() < 0.3: _nudge(-1)
	x += vx * delta
	if _stun <= 0.0:
		dist += SPEED * delta
	# saiu da calçada
	if absf(x) > 1.05:
		_tombo("Foi parar no meio da rua! Buzinaço!" if x > 0 else "Subiu na calçada e abraçou o poste.")
		x = 0.0; vx = 0.0; drift = 0.0
	for o in obs:
		if o.get("hit", false): continue
		if absf(o["d"] - dist) < 1.1 and absf(o["x"] - x) < 0.3:
			o["hit"] = true
			var t: String = {"bueiro": "Enfiou o pé no bueiro sem tampa!", "lixo": "Caiu em cima do lixo. Chamou o saco de Neide.",
				"cone": "Brigou com o cone. O cone venceu.", "pinscher": "Tropeçou no pinscher. O pinscher venceu."}.get(o["kind"], "Tombo!")
			_tombo(t)
	if dist >= DIST or lives <= 0:
		_finish()
	queue_redraw()

func _tombo(t: String) -> void:
	lives -= 1
	_stun = 0.9
	msg = t; msg_col = UiTheme.RED
	line = ["Tô bem! Tô bem!", "Quem botou isso aí?!", "Ô Osvaldo, cê viu isso? Nem eu.", "Foi o chão que mexeu..."][randi() % 4]
	Sfx.play("tombo", -6)

func _nudge(dir: int) -> void:
	if _done: return
	vx += dir * 0.95
	drift *= 0.55
	_push = 1.0
	if randf() < 0.2:
		line = ["Num precisa empurrar, eu sei o caminho!", "Eu te amo, irmão...", "Mais uma e eu vou embora!", "Essa rua tá torta hoje."][randi() % 4]

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_nudge(-1 if e.position.x < size.x / 2 else 1); accept_event()
	elif e is InputEventScreenTouch and e.pressed:
		_nudge(-1 if e.position.x < size.x / 2 else 1); accept_event()

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_left"):
		_nudge(-1); get_viewport().set_input_as_handled()
	elif e.is_action_pressed("ui_right"):
		_nudge(1); get_viewport().set_input_as_handled()

func _finish() -> void:
	_done = true
	var win := lives > 0
	msg = "Chegou! Dormiu no capacho, mas chegou." if win else "Dormiu na calçada abraçado num cone."
	msg_col = UiTheme.YELLOW if win else UiTheme.RED
	line = "Obrigado, irmão... amanhã eu pago tudo." if win else "Zzzz... mais uma... zzzz"
	Sfx.play("vitoria" if win else "meme_trombone", -6)
	await get_tree().create_timer(1.8).timeout
	finished.emit({"win": win, "lives": lives, "dist": dist})

# ------------------------------------------------------------------ DESENHO
## A rua (imagem 384x688) é mostrada em escala k e rola de baixo pra cima.
## A sarjeta fica em x≈244 da imagem; x = -1..1 do jogo vira 244 ± 45 px da imagem.
const SARJETA := 244.0
const FAIXA := 45.0

func _draw() -> void:
	var W := size.x; var H := size.y
	var k := clampf(W / 384.0, 1.0, 2.0)
	var vh := H / k                                     # altura visível, em px da imagem
	var prog := clampf(dist / DIST, 0.0, 1.0)
	var top := (688.0 - vh) * (1.0 - prog)              # linha da imagem no topo da tela
	var ox := (W - 384.0 * k) / 2.0
	draw_rect(Rect2(0, 0, W, H), Color("0e0d14"))
	if _bg:
		draw_texture_rect_region(_bg, Rect2(ox, 0, 384 * k, H), Rect2(0, top, 384, vh))
	var me_iy := top + 0.72 * vh                        # linha da imagem onde está o Genivaldo
	# o caminho certo: a sarjeta brilha de leve
	draw_rect(Rect2(ox + (SARJETA - 12) * k, 0, 24 * k, H), Color(0.5, 1.0, 0.4, 0.07))
	# obstáculos (posição em metros vira linha da imagem)
	var m2px := (688.0 - vh) / DIST
	for o in obs:
		var iy: float = me_iy - (float(o["d"]) - dist) * m2px
		var sy := (iy - top) * k
		if sy < -60 or sy > H + 60: continue
		var sx := ox + (SARJETA + float(o["x"]) * FAIXA) * k
		var tx: Texture2D = _obj.get(o["kind"])
		if tx:
			var sz := Vector2(tx.get_width(), tx.get_height()) * 0.5 * k
			draw_texture_rect(tx, Rect2(Vector2(sx, sy) - Vector2(sz.x / 2, sz.y * 0.75), sz), false, Color(1, 1, 1, 0.55) if o.get("hit", false) else Color.WHITE)
	# Genivaldo (de costas, cambaleando)
	var gx := ox + (SARJETA + x * FAIXA) * k
	var gy := 0.72 * H
	var tilt := clampf(vx * 0.35 + drift * 0.15, -0.5, 0.5)
	var sc := 0.7 * k
	if _tex:
		var fr := int(_t * 7.0) % 4 + 1 if _stun <= 0.0 else 0
		draw_set_transform(Vector2(gx, gy), tilt + (0.9 if _stun > 0.5 else 0.0), Vector2.ONE)
		draw_texture_rect_region(_tex, Rect2(-32 * sc, -60 * sc, 64 * sc, 64 * sc), Rect2(fr * 64, 2 * 64, 64, 64))
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	if _push > 0:
		_text("ESCORA!", Vector2(gx, gy - 70 * k * 0.7), 14, Color(UiTheme.YELLOW, _push))
	# avisos dos lados
	_text("CALÇADA", Vector2(ox + 180 * k, H - 70), 11, Color(UiTheme.CREAM, 0.5))
	_text("RUA (CARRO!)", Vector2(ox + 320 * k, H - 70), 11, Color(UiTheme.RED, 0.7))
	_text("SARJETA", Vector2(ox + SARJETA * k, H - 70), 12, Color(0.6, 1.0, 0.5, 0.85))
	# HUD
	draw_rect(Rect2(0, 0, W, 52), Color(0, 0, 0, 0.55))
	_text("ACHAR O CAMINHO DE CASA PELA SARJETA", Vector2(W / 2, 22), 17, UiTheme.YELLOW)
	var pw := minf(300.0, W - 160)
	draw_rect(Rect2(W / 2 - pw / 2, 32, pw, 10), Color("3a302a"))
	draw_rect(Rect2(W / 2 - pw / 2, 32, pw * clampf(dist / DIST, 0, 1), 10), UiTheme.GREEN)
	draw_rect(Rect2(W / 2 - pw / 2, 32, pw, 10), UiTheme.CREAM, false, 1.0)
	for i in 3:
		draw_circle(Vector2(W - 24 - i * 22, 26), 8, UiTheme.RED if i < lives else Color("444"))
	_text(msg, Vector2(W / 2, 80), 15, msg_col)
	_text("Genivaldo: \"%s\"" % line, Vector2(W / 2, H - 18), 13, Color("ffd9a0"))
	_text("« TOQUE AQUI", Vector2(70, H - 48), 12, Color(UiTheme.CREAM, 0.6))
	_text("TOQUE AQUI »", Vector2(W - 70, H - 48), 12, Color(UiTheme.CREAM, 0.6))

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.85))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
