extends Control
## Conserto por timing: ponteiro vai e volta; toque quando estiver na faixa verde.
## Gambiarra aumenta a faixa. Erros não zeram o progresso; há tentativas limitadas.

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
	msg = "Toque na tela (ou E) quando o ponteiro estiver no verde!"

func _new_zone() -> void:
	zone_c = randf_range(0.2 + zone_w / 2, 0.8 - zone_w / 2)
	speed = 1.0 + hits * 0.25 + 0.12 * float(GS.f("mg_handicap", 0.0))

func _process(delta: float) -> void:
	if not done:
		t += delta * speed
	_flash = maxf(0, _flash - delta * 3)
	seq_t += delta
	if autoplay and not done:
		_auto_t += delta
		if _auto_t > 0.4 and (absf(_pos() - zone_c) < zone_w / 2 or randf() < 0.01):
			_auto_t = 0.0
			_hit()
	queue_redraw()

func _pos() -> float:
	return 0.5 - 0.5 * cos(t * PI)

func _gui_input(e: InputEvent) -> void:
	var toque: bool = (e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)
	if toque:
		# o mesmo toque pode chegar como toque e como mouse emulado: conta uma vez só
		var agora := Time.get_ticks_msec()
		if agora - _ult_toque < 120: accept_event(); return
		_ult_toque = agora
		_hit()
		accept_event()

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_interact") or e.is_action_pressed("ui_accept"):
		_hit()
		get_viewport().set_input_as_handled()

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
	var pw := minf(520.0, W - 40); var px := (W - pw) / 2
	MgUi.faixa(self, 0, 50, W)
	_text(title, Vector2(W / 2, 22), 18, UiTheme.YELLOW)
	_text("Acertos %d/%d   •   Tentativas %d/%d   •   Gambiarra %d" % [hits, need, tries, max_tries, gamb], Vector2(W / 2, 42), 12, UiTheme.CREAM)
	var by := H * 0.2 + 18; var bh := 26.0
	# o "timing" do distribuidor: plaqueta de metal sobre o motor
	draw_rect(Rect2(px - 14, by - 22, pw + 28, bh + 44), Color(0.08, 0.06, 0.05, 0.78))
	draw_rect(Rect2(px - 14, by - 22, pw + 28, bh + 44), Color("8a7a62"), false, 2.0)
	for q in [Vector2(px - 8, by - 16), Vector2(px + pw + 8, by - 16), Vector2(px - 8, by + bh + 16), Vector2(px + pw + 8, by + bh + 16)]:
		draw_circle(q, 3, Color("b8a888"))
	draw_rect(Rect2(px, by, pw, bh), Color("3a302a"))
	draw_rect(Rect2(px + pw * (zone_c - zone_w / 2), by, pw * zone_w, bh), UiTheme.GREEN)
	draw_rect(Rect2(px + pw * (zone_c - zone_w / 6), by, pw * zone_w / 3, bh), UiTheme.GREEN.lightened(0.25))
	draw_rect(Rect2(px, by, pw, bh), UiTheme.CREAM, false, 2.0)
	var nx := px + pw * _pos()
	draw_rect(Rect2(nx - 3, by - 10, 6, bh + 20), UiTheme.YELLOW)
	draw_colored_polygon(PackedVector2Array([Vector2(nx - 8, by - 14), Vector2(nx + 8, by - 14), Vector2(nx, by - 4)]), UiTheme.YELLOW)
	MgUi.combo(self, Vector2(W / 2, H * 0.55), seq, seq_t)
	var col := UiTheme.CREAM.lerp(_flash_col, _flash)
	MgUi.faixa(self, H - 46, 46, W, 0.6)
	_text(msg, Vector2(W / 2, H - 26), 15, col)
	_text("TOQUE EM QUALQUER LUGAR", Vector2(W / 2, H - 8), 11, Color(UiTheme.CREAM, 0.7))

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.8))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
