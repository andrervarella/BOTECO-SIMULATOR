extends Control
## Búzios da Dona Zuleide: ela joga as conchas e elas "falam" numa ordem.
## Repita a ordem tocando nas conchas. 3 rodadas (3, 4 e 5 conchas). Um erro por rodada repete a rodada uma vez.

signal finished(result: Dictionary)

const CORES := [Color("e9d9b8"), Color("c9a777"), Color("f0c9b0"), Color("b9c7a8")]
var seq: Array = []
var pos := 0
var rodada := 0
var fase := "mostra"    # mostra | joga | fim
var t := 0.0
var show_i := -1
var aceso := -1
var aceso_t := 0.0
var erros := 0
var msg := "Olha as conchas falando, meu filho..."
var msg_col := Color.WHITE
var done := false
var autoplay := false
var _auto_t := 0.0
var _font: Font

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = ThemeDB.fallback_font
	_nova()

func _nova() -> void:
	seq = []
	for i in 3 + rodada: seq.append(randi() % 4)
	pos = 0; fase = "mostra"; t = -0.6; show_i = -1
	msg = "Rodada %d de 3. Olha a ordem das conchas..." % (rodada + 1); msg_col = Color.WHITE

func _passo() -> float:
	return maxf(0.42, 0.72 - 0.06 * rodada - 0.04 * float(GS.f("mg_handicap", 0.0)))

func _process(delta: float) -> void:
	aceso_t = maxf(0.0, aceso_t - delta)
	if done: return
	if fase == "mostra":
		t += delta
		if t >= _passo():
			t = 0.0; show_i += 1
			if show_i >= seq.size():
				fase = "joga"; aceso = -1
				msg = "Sua vez: repita a ordem!"; msg_col = UiTheme.YELLOW
			else:
				aceso = int(seq[show_i]); aceso_t = _passo() * 0.7
				Sfx.play("carta", -8)
	elif fase == "joga" and autoplay:
		_auto_t += delta
		if _auto_t > 0.45:
			_auto_t = 0.0; _toque(int(seq[pos]))
	queue_redraw()

func _concha(i: int) -> Vector2:
	var W := size.x; var H := size.y
	var r := minf(H * 0.23, 150.0)
	var c := Vector2(W / 2, H * 0.5)
	return c + [Vector2(-r, -r * 0.42), Vector2(r, -r * 0.42), Vector2(-r * 0.55, r * 0.5), Vector2(r * 0.55, r * 0.5)][i]

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and fase == "joga" and not done:
		var best := -1; var bd := 1e9
		for i in 4:
			var d: float = _concha(i).distance_to(e.position)
			if d < bd: bd = d; best = i
		if bd < 90.0: _toque(best)
		accept_event()

func _toque(i: int) -> void:
	aceso = i; aceso_t = 0.25
	if i == int(seq[pos]):
		Sfx.play("carta", -6)
		pos += 1
		if pos >= seq.size():
			rodada += 1; erros = 0
			if rodada >= 3:
				_fim(true); return
			msg = "Isso! As conchas gostaram de você."; msg_col = UiTheme.GREEN
			fase = "espera"
			await get_tree().create_timer(0.9).timeout
			_nova()
	else:
		Sfx.play("fracasso", -10)
		erros += 1
		if erros >= 2:
			_fim(false); return
		msg = "Errou! A Dona Zuleide suspira e joga de novo..."; msg_col = UiTheme.RED
		fase = "espera"
		await get_tree().create_timer(1.0).timeout
		_nova()

func _fim(win: bool) -> void:
	done = true; fase = "fim"
	msg = "As conchas abriram o caminho!" if win else "As conchas viraram de costas pra você."
	msg_col = UiTheme.GREEN if win else UiTheme.RED
	queue_redraw()
	await get_tree().create_timer(1.5).timeout
	finished.emit({"win": win, "score": rodada})

func _draw() -> void:
	var W := size.x; var H := size.y
	draw_rect(Rect2(0, 0, W, H), Color("2a1a22"))
	# a toalha de renda e a peneira
	var c := Vector2(W / 2, H * 0.5)
	var R := minf(H * 0.42, 260.0)
	draw_circle(c, R * 1.25, Color("f4e6cb"))
	for i in 24: draw_circle(c + Vector2.from_angle(TAU * i / 24.0) * R * 1.25, R * 0.09, Color("f4e6cb"))
	draw_circle(c, R, Color("a8703c"))
	draw_arc(c, R, 0, TAU, 48, Color("6a4220"), 6.0, true)
	for i in 7: draw_line(c + Vector2(-R, 0).rotated(i * 0.45 - 1.35) * 0.96, c + Vector2(R, 0).rotated(i * 0.45 - 1.35) * 0.96, Color(0.4, 0.25, 0.12, 0.35), 2.0)
	for i in 4:
		var p := _concha(i)
		var on := (aceso == i and aceso_t > 0.0)
		var col: Color = CORES[i].lightened(0.35) if on else CORES[i].darkened(0.12)
		var sc := 1.18 if on else 1.0
		draw_set_transform(p, [0.3, -0.4, 0.8, -0.7][i], Vector2(1.25, 0.85) * sc)
		draw_circle(Vector2(2, 4), 34, Color(0, 0, 0, 0.35))
		draw_circle(Vector2.ZERO, 34, col)
		draw_arc(Vector2.ZERO, 34, 0, TAU, 28, Color("5a3a20"), 3.0, true)
		draw_line(Vector2(-24, 0), Vector2(24, 0), Color("5a3a20"), 4.0)
		for k in 7: draw_line(Vector2(-18 + k * 6, -5), Vector2(-18 + k * 6, 5), Color("5a3a20"), 2.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if on: draw_arc(p, 52, 0, TAU, 32, Color(UiTheme.YELLOW, 0.8), 4.0, true)
	MgUi.faixa(self, 0, 46, W)
	_text("OS BÚZIOS DA DONA ZULEIDE", Vector2(W / 2, 20), 16, UiTheme.YELLOW)
	_text("Rodada %d/3  •  %d de %d" % [mini(rodada + 1, 3), pos, seq.size()], Vector2(W / 2, 38), 11, UiTheme.CREAM)
	MgUi.faixa(self, H - 42, 42, W, 0.6)
	_text(msg, Vector2(W / 2, H - 18), 15, msg_col)

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.8))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
