extends Control
## Conserto (21/12, gesto de girar): GIRA o dedo em volta do parafuso, no sentido do relógio, pra apertar.
## Cada parafuso precisa de 2 voltas. Girar rápido demais ESPANA a rosca (conta como erro; o Tonhão passa fita).
## Gambiarra deixa girar mais rápido sem espanar. Tentativas limitadas: cada parafuso é uma tentativa.
## Teclado: cada E/Enter dá um quarto de volta na velocidade certa.

signal finished(result: Dictionary)

var title := ""
var need := 3
var gamb := 3
var hits := 0
var tries := 0
var max_tries := 6
var t := 0.0
var speed := 1.1
var zone_c := 0.5
var zone_w := 0.2
var msg := ""
var done := false
var _font: Font
var _flash := 0.0
var _flash_col := Color.WHITE
var autoplay := false
var _auto_t := 0.0
var seq := 0
var _ult_toque := 0
var seq_t := 9.0

func _init(p_title: String, p_need: int, p_gamb: int) -> void:
	title = p_title; need = p_need; gamb = p_gamb

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = ThemeDB.fallback_font
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	zone_w = clampf(0.12 + 0.03 * gamb, 0.12, 0.32)
	_new_zone()
	msg = "Gira o dedo em volta do parafuso, no sentido do relógio!"

func _new_zone() -> void:
	zone_c = randf_range(0.2 + zone_w / 2, 0.8 - zone_w / 2)
	speed = 1.0 + hits * 0.25 + 0.12 * float(GS.f("mg_handicap", 0.0))
	giro = 0.0; _w = 0.0; _rapido = 0.0

# --- giro do parafuso ---
const VOLTAS := 2.0
var giro := 0.0          # radianos apertados no parafuso atual
var ang_vis := 0.0       # ângulo desenhado da porca
var _w := 0.0            # velocidade de giro (rad/s, suavizada)
var _rapido := 0.0       # tempo seguido girando rápido demais
var _ult_ang := 0.0
var _girando := false
var _dedo := Vector2.ZERO
var _centro := Vector2.ZERO
var _quarto := 0

## Voltas por segundo que a rosca aguenta: gambiarra dá margem; handicap (bebida/cansaço) tira.
func _limite() -> float:
	return 1.6 + 0.25 * gamb - 0.2 * float(GS.f("mg_handicap", 0.0))

## Gira o parafuso dang radianos em dt segundos (positivo = sentido do relógio = aperta).
func _girar(dang: float, dt: float) -> void:
	if done: return
	dang = clampf(dang, -1.2, 1.2)
	_w = lerpf(_w, dang / maxf(dt, 0.001), 0.35)
	giro = maxf(0.0, giro + dang)
	ang_vis += dang
	var q := int(giro / (PI / 2))
	if q > _quarto: Sfx.play("clique", -14)
	_quarto = q
	if _w / TAU > _limite():
		_rapido += dt
		if _rapido > 0.12:
			_espanou()
			return
	else:
		_rapido = maxf(0.0, _rapido - dt)
	if giro >= VOLTAS * TAU:
		_apertou()

func _apertou() -> void:
	tries += 1; hits += 1
	seq += 1; seq_t = 0.0
	if seq >= 2: Sfx.play("combo", -6)
	Sfx.play("chave", -2)
	msg = ["Apertou! Firme que nem promessa de pai!", "Isso, porra! Encaixou!", "Mão de mestre!"][randi() % 3]
	_flash = 1.0; _flash_col = UiTheme.GREEN
	_new_zone(); _quarto = 0
	_fim_se_preciso()

func _espanou() -> void:
	tries += 1
	seq = 0
	Sfx.play("soco_mesa", -6)
	msg = ["ESPANOU A ROSCA! Vai na fita crepe mesmo.", "Girou que nem pião! A rosca foi pro saco.", "Calma, Tonhão! Parafuso não é ventilador!"][randi() % 3]
	_flash = 1.0; _flash_col = UiTheme.RED
	_new_zone(); _quarto = 0
	_fim_se_preciso()

func _fim_se_preciso() -> void:
	if hits >= need or tries >= max_tries:
		done = true
		msg = "Pronto!" if hits >= need else "Na raça, mas foi."
		await get_tree().create_timer(1.0).timeout
		if is_inside_tree(): finished.emit({"score": hits, "tries": tries})

func _process(delta: float) -> void:
	if not done:
		t += delta * speed
	_flash = maxf(0, _flash - delta * 3)
	seq_t += delta
	if not _girando:
		_w = lerpf(_w, 0.0, minf(1.0, delta * 6.0))
		_rapido = maxf(0.0, _rapido - delta)
	if autoplay and not done:
		# gira na mão: quase sempre no ritmo, às vezes empolga e espana
		_auto_t += delta
		var vps := 1.0 if fmod(_auto_t, 3.0) < 2.6 else 3.5
		_girar(TAU * vps * delta, delta)
	queue_redraw()

func _pos() -> float:
	return 0.5 - 0.5 * cos(t * PI)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_girando = e.pressed
		if e.pressed:
			_dedo = e.position; _ult_ang = (_dedo - _centro).angle(); _ult_toque = Time.get_ticks_msec()
		accept_event()
	elif e is InputEventMouseMotion and _girando:
		_dedo = e.position
		var v := _dedo - _centro
		if v.length() < 18.0:
			accept_event(); return     # dedo em cima do parafuso: não dá pra ler o giro
		var a := v.angle()
		var agora := Time.get_ticks_msec()
		var dt := maxf(0.008, (agora - _ult_toque) / 1000.0)
		_ult_toque = agora
		_girar(wrapf(a - _ult_ang, -PI, PI), dt)
		_ult_ang = a
		accept_event()

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_interact") or e.is_action_pressed("ui_accept"):
		_girar(PI / 2, 0.3)
		get_viewport().set_input_as_handled()

## Modo antigo (toque no verde): guardado só pro teste de regressão antigo; o jogo usa o giro.
func _hit() -> void:
	if done:
		return
	tries += 1
	var p := _pos()
	# toque guardado ~0,1 s antes de entrar no verde e ~0,06 s depois de sair: o jogo responde como o jogador espera
	var dentro := func(tt: float) -> bool: return absf((0.5 - 0.5 * cos(tt * PI)) - zone_c) <= zone_w / 2
	if dentro.call(t) or dentro.call(t + 0.10 * speed) or dentro.call(t - 0.06 * speed):
		hits += 1
		seq += 1; seq_t = 0.0
		if seq >= 2: Sfx.play("combo", -6)
		Sfx.play("chave", -2)
		msg = ["Encaixou!", "Isso, porra!", "Mão de mestre!"][randi() % 3]
		_flash = 1.0; _flash_col = UiTheme.GREEN
		_new_zone()
	else:
		Sfx.play("soco_mesa", -8)
		seq = 0
		msg = ["Escapou a chave!", "Ai, o dedo!", "Quase... quase."][randi() % 3]
		_flash = 1.0; _flash_col = UiTheme.RED
	if hits >= need or tries >= max_tries:
		done = true
		msg = "Pronto!" if hits >= need else "Na raça, mas foi."
		await get_tree().create_timer(1.0).timeout
		if is_inside_tree(): finished.emit({"score": hits, "tries": tries})

var _bg: Texture2D
func _draw() -> void:
	var W := size.x; var H := size.y
	if _bg == null: _bg = load("res://assets/ui/minigames/motor_bg.png")
	MgUi.cover(self, _bg, W, H)
	MgUi.faixa(self, 0, 50, W)
	_text(title, Vector2(W / 2, 22), 18, UiTheme.YELLOW)
	_text("Parafusos %d/%d   •   Tentativas %d/%d   •   Gambiarra %d" % [hits, need, tries, max_tries, gamb], Vector2(W / 2, 42), 12, UiTheme.CREAM)
	var R := minf(W, H) * 0.24
	_centro = Vector2(W / 2, H * 0.53)
	var c := _centro
	# chapa de metal com o parafuso
	draw_circle(c, R * 1.32, Color(0.08, 0.06, 0.05, 0.72))
	draw_arc(c, R * 1.32, 0, TAU, 48, Color("8a7a62"), 2.0, true)
	# trilho do dedo (onde girar)
	draw_arc(c, R, 0, TAU, 64, Color(1, 1, 1, 0.12), R * 0.42, true)
	# progresso do aperto
	var prog := clampf(giro / (VOLTAS * TAU), 0.0, 1.0)
	if prog > 0.0:
		draw_arc(c, R, -PI / 2, -PI / 2 + TAU * prog, 64, Color(UiTheme.GREEN, 0.85), R * 0.18, true)
	# velocímetro da rosca: verde, amarelo perto do limite, vermelho espanando
	var vps := absf(_w) / TAU
	var risco := clampf(vps / _limite(), 0.0, 1.3)
	var cor_r := UiTheme.GREEN if risco < 0.7 else (UiTheme.YELLOW if risco < 1.0 else UiTheme.RED)
	draw_arc(c, R * 1.22, PI * 0.75, PI * 0.75 + PI * 1.5 * minf(risco, 1.0), 40, cor_r, 6.0, true)
	_text("ROSCA", c + Vector2(0, R * 1.22 + 16), 10, cor_r)
	# porca sextavada girando
	var hexa := PackedVector2Array()
	for k in 6:
		hexa.append(c + Vector2.from_angle(ang_vis + k * TAU / 6.0) * R * 0.42)
	draw_colored_polygon(hexa, Color("9aa0a6"))
	hexa.append(hexa[0])
	draw_polyline(hexa, Color("3a3f44"), 3.0, true)
	draw_circle(c, R * 0.18, Color("5c6268"))
	draw_line(c, c + Vector2.from_angle(ang_vis) * R * 0.16, Color("2a2e32"), 3.0)
	# chave de boca: vai da porca até o dedo
	var ponta := c + Vector2.from_angle(ang_vis) * R
	if _girando and (_dedo - c).length() > 18.0: ponta = _dedo
	var dir := (ponta - c).normalized()
	draw_line(c + dir * R * 0.4, ponta, Color(0, 0, 0, 0.4), 13.0)
	draw_line(c + dir * R * 0.4, ponta, Color("c0c4c8"), 10.0)
	draw_circle(ponta, 12, Color("c0c4c8"))
	# mão-guia girando quando parado
	if not _girando and not done:
		var gk := fmod(seq_t * 0.9 + giro, TAU)
		var hp := c + Vector2.from_angle(-PI / 2 + gk) * R
		draw_circle(hp, 15, Color(1, 1, 1, 0.2))
		draw_circle(hp, 7, Color(1, 1, 1, 0.5))
		var ah := c + Vector2.from_angle(-PI / 2 + gk + 0.5) * R
		draw_line(hp, ah, Color(1, 1, 1, 0.35), 3.0)
	MgUi.combo(self, Vector2(W / 2, H * 0.2), seq, seq_t)
	var col := UiTheme.CREAM.lerp(_flash_col, _flash)
	MgUi.faixa(self, H - 46, 46, W, 0.6)
	_text(msg, Vector2(W / 2, H - 26), 15, col)
	_text("GIRA O DEDO EM VOLTA • DEVAGAR E SEMPRE (rápido demais espana)", Vector2(W / 2, H - 8), 11, Color(UiTheme.CREAM, 0.7))

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.8))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
