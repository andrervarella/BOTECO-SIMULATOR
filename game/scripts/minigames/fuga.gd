extends Control
## FUJA DO BRUTÃO: o namorado da Sandra Furacão (segurança, 1,98 m) ouviu a dedicatória na Bira FM
## e veio atrás do Adilson no bar. Quatro esconderijos; a cada rodada o Brutão fareja um deles e vai até lá.
## Toque num esconderijo para mudar de lugar antes que ele chegue. Nas últimas rodadas ele muda de ideia no meio.
## Pego = desfecho de vergonha (sem violência). Sobreviveu às rodadas = fuga do século. Desenho todo em código.

signal finished(result: Dictionary)

var SPOTS := ["Freezer", "Mesa de sinuca", "Engradados", "Banheiro"]
var hunter := "BRUTÃO"
var titulo := "FUJA DO BRUTÃO!"
var intro := "O namorado da Sandra é segurança e ouviu a rádio. Toque num esconderijo para trocar de lugar antes que ele chegue."
var hunter_cor := Color("15151a")
var PIADAS := {
	"Freezer": "Tá gelado aqui... igual o coração da Sandra.",
	"Mesa de sinuca": "Debaixo da mesa. Cheiro de giz e de chulé.",
	"Engradados": "Atrás dos engradados. Vazio, que nem o seu bolso.",
	"Banheiro": "No banheiro do bar. Pior que apanhar.",
}
var FALAS := ["CADÊ O MAGRELO DA DEDICATÓRIA?!", "Sinto cheiro de perfume barato...", "SAI DAÍ, ADILSON!", "Eu sou segurança, eu acho qualquer um!"]

var rounds := 4
var rnd := 0
var me := 0                 # esconderijo do Adilson
var target := 0             # onde o Brutão vai olhar
var fake_to := -1           # mudança de ideia no meio do caminho
var brutao_x := 0.0
var from_x := 0.0
var t := 0.0
var dur := 2.4
var phase := "intro"        # intro, walk, check, end
var msg := ""
var sub := ""
var done := false
var autoplay := false
var _auto_t := 0.0
var _font: Font
var _boxes: Array = []
var _shake := 0.0
var _por: Texture2D
var _sb: StyleBox = UiTheme.tex("btn")
var _sb_hot: StyleBox = UiTheme.tex("btn_hi")

## Mesma brincadeira com outro caçador (ex.: o sargento da pensão). cfg: hunter, titulo, intro, spots, piadas, falas, cor.
func _init(cfg := {}) -> void:
	if cfg.is_empty(): return
	hunter = cfg.get("hunter", hunter); titulo = cfg.get("titulo", titulo); intro = cfg.get("intro", intro)
	SPOTS = cfg.get("spots", SPOTS); PIADAS = cfg.get("piadas", PIADAS); FALAS = cfg.get("falas", FALAS)
	hunter_cor = cfg.get("cor", hunter_cor)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = UiTheme.title_font() if UiTheme.title_font() != null else ThemeDB.fallback_font
	if ResourceLoader.exists("res://assets/portraits/adilson.png"):
		_por = load("res://assets/portraits/adilson.png")
	await get_tree().process_frame
	_layout()
	me = randi() % SPOTS.size()
	brutao_x = size.x + 40
	msg = titulo
	sub = intro
	Sfx.play("porta", -4)
	await get_tree().create_timer(2.6).timeout
	_new_round()

func _layout() -> void:
	_boxes = []
	var W := size.x; var n := SPOTS.size()
	var bw := minf(130.0, (W - 40) / n - 10); var gap := (W - bw * n) / (n + 1)
	for i in n:
		_boxes.append(Rect2(gap + i * (bw + gap), size.y * 0.52, bw, 70))

func _cx(i: int) -> float:
	return _boxes[i].get_center().x

func _new_round() -> void:
	rnd += 1
	if rnd > rounds:
		_end(true); return
	phase = "walk"; t = 0.0
	dur = maxf(1.25, 2.4 - 0.3 * (rnd - 1))
	# ele quase sempre fareja onde você está: tem que trocar de lugar
	target = me if randf() < 0.75 else (me + 1 + randi() % (SPOTS.size() - 1)) % SPOTS.size()
	fake_to = -1
	if rnd >= 3 and randf() < 0.6:
		fake_to = (target + 1 + randi() % (SPOTS.size() - 1)) % SPOTS.size()
	from_x = brutao_x
	msg = "Rodada %d de %d" % [rnd, rounds]
	sub = FALAS[randi() % FALAS.size()]
	Sfx.play("tombo", -10)

func _cur_target() -> int:
	if fake_to >= 0 and t > dur * 0.5:
		return fake_to
	return target

func _process(delta: float) -> void:
	_shake = maxf(0.0, _shake - delta * 3)
	if phase == "walk":
		t += delta
		var tg := _cur_target()
		var k := clampf(t / dur, 0.0, 1.0)
		if fake_to >= 0 and t > dur * 0.5:
			if sub != "Não... ali! ALI!":
				sub = "Não... ali! ALI!"; from_x = brutao_x; Sfx.play("ooh", -8)
			k = clampf((t - dur * 0.5) / (dur * 0.5), 0.0, 1.0)
		brutao_x = lerpf(from_x, _cx(tg), k * k * (3 - 2 * k))
		if autoplay:
			_auto_t += delta
			if _auto_t > 0.4 and me == tg:
				_auto_t = 0.0
				_go((tg + 1 + randi() % (SPOTS.size() - 1)) % SPOTS.size())
		if t >= dur:
			_check()
	queue_redraw()

func _check() -> void:
	phase = "check"
	var tg := _cur_target()
	_shake = 1.0
	if tg == me:
		Sfx.play("fracasso", -2)
		msg = "ACHEI!"
		sub = "%s olhou %s e te achou." % [hunter.capitalize(), SPOTS[me].to_lower()]
		await get_tree().create_timer(1.6).timeout
		_end(false)
	else:
		Sfx.play("risada", -6)
		msg = "Ufa!"
		sub = "%s ...e ele olhou no lugar errado." % PIADAS[SPOTS[me]]
		await get_tree().create_timer(1.5).timeout
		_new_round()

func _go(i: int) -> void:
	if phase != "walk" or i == me:
		return
	me = i
	Sfx.play("tombo", -12)

func _gui_input(e: InputEvent) -> void:
	var pos := Vector2.INF
	if e is InputEventScreenTouch and e.pressed: pos = e.position
	elif e is InputEventMouseButton and e.pressed: pos = e.position
	if pos == Vector2.INF:
		return
	for i in _boxes.size():
		if (_boxes[i] as Rect2).grow(6).has_point(pos):
			_go(i)
			accept_event()
			return

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		var k: int = e.keycode
		if k >= KEY_1 and k <= KEY_4: _go(k - KEY_1)
		elif k == KEY_LEFT or k == KEY_A: _go(maxi(0, me - 1))
		elif k == KEY_RIGHT or k == KEY_D: _go(mini(SPOTS.size() - 1, me + 1))

func _end(win: bool) -> void:
	if done: return
	done = true
	phase = "end"
	finished.emit({"win": win, "rounds": rnd})

# ------------------------------------------------------------------ DESENHO
func _draw() -> void:
	var W := size.x; var H := size.y
	draw_rect(Rect2(0, 0, W, H), Color("1c1512"))
	# chão de ladrilho do bar
	for yy in range(int(H * 0.45), int(H), 16):
		for xx in range(0, int(W), 16):
			if ((xx + yy) / 16) % 2 == 0:
				draw_rect(Rect2(xx, yy, 16, 16), Color("2a211c"))
	var sh := Vector2(randf_range(-3, 3), randf_range(-2, 2)) * _shake
	draw_string(_font, Vector2(0, 30) + sh, msg, HORIZONTAL_ALIGNMENT_CENTER, W, 24, UiTheme.YELLOW)
	draw_string(ThemeDB.fallback_font, Vector2(20, 54), sub, HORIZONTAL_ALIGNMENT_CENTER, W - 40, 13, UiTheme.CREAM)
	# esconderijos
	for i in _boxes.size():
		var r: Rect2 = _boxes[i]
		var hot: bool = phase == "walk" and i == _cur_target()
		draw_style_box(_sb_hot if hot else _sb, r)
		draw_string(_font, Vector2(r.position.x, r.end.y + 16), SPOTS[i], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 13, UiTheme.CREAM)
		_icon(i, r)
		if i == me and _por:
			var pr := Rect2(r.get_center() - Vector2(18, 26), Vector2(36, 36))
			draw_texture_rect(_por, pr, false)
			draw_string(ThemeDB.fallback_font, Vector2(r.position.x, r.position.y - 4), "você", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 11, UiTheme.YELLOW)
	# Brutão: segurança enorme, óculos escuros, terno preto
	var bx := brutao_x + sh.x
	var by := H * 0.52 - 6
	draw_rect(Rect2(bx - 22, by - 52, 44, 58), hunter_cor)                  # roupa
	draw_rect(Rect2(bx - 4, by - 52, 8, 30), Color("e9e4da"))               # camisa
	draw_rect(Rect2(bx - 2, by - 50, 4, 22), Color("b01c1c"))               # gravata
	draw_circle(Vector2(bx, by - 66), 15, Color("8a5a3c"))                  # cabeça raspada
	draw_rect(Rect2(bx - 13, by - 70, 26, 7), Color("050505"))              # óculos
	draw_line(Vector2(bx - 8, by - 58), Vector2(bx + 8, by - 58), Color("3a1e10"), 2.0)  # boca brava
	draw_string(_font, Vector2(bx - 80, by - 88), hunter, HORIZONTAL_ALIGNMENT_CENTER, 160, 12, UiTheme.RED)
	if phase == "walk":
		var k := clampf(t / dur, 0.0, 1.0)
		draw_rect(Rect2(W * 0.25, H - 22, W * 0.5, 8), Color("120f0d"))
		draw_rect(Rect2(W * 0.25, H - 22, W * 0.5 * (1.0 - k), 8), UiTheme.ORANGE)

func _icon(i: int, r: Rect2) -> void:
	var c := r.get_center()
	var nome: String = SPOTS[i]
	i = {"Freezer": 0, "Mesa de sinuca": 1, "Engradados": 2, "Banheiro": 3}.get(nome, -1)
	if i == -1:
		match nome:
			"Balcão":
				draw_rect(Rect2(c.x - 34, c.y - 2, 68, 18), Color("8a5a32"))
				for k in 4: draw_rect(Rect2(c.x - 26 + k * 14, c.y - 20, 6, 18), Color("6b3a1a") if k % 2 == 0 else Color("2f6b3a"))
			"Roda de truco":
				draw_rect(Rect2(c.x - 30, c.y - 6, 60, 20), Color("2f6b3a"))
				for k in 3: draw_rect(Rect2(c.x - 18 + k * 12, c.y - 2, 9, 12), Color("f4e6cb"))
				draw_circle(Vector2(c.x + 26, c.y - 16), 7, Color("c82828"))   # boné do Firmino
			_:
				draw_rect(Rect2(c.x - 28, c.y - 4, 56, 8), UiTheme.YELLOW)
				draw_circle(Vector2(c.x - 20, c.y - 12), 6, Color("e0a88a"))
				draw_rect(Rect2(c.x - 14, c.y - 16, 34, 9), Color("e8c23a"))     # Genivaldo deitado na mesa
		return
	match i:
		0:  # freezer
			draw_rect(Rect2(c.x - 22, c.y - 22, 44, 40), Color("c8d6dc")); draw_rect(Rect2(c.x - 18, c.y - 18, 36, 14), Color("7fb3c8"))
		1:  # mesa de sinuca
			draw_rect(Rect2(c.x - 30, c.y - 8, 60, 22), Color("2f6b3a")); draw_rect(Rect2(c.x - 30, c.y - 8, 60, 22), Color("5a3a22"), false, 3.0)
		2:  # engradados
			for k in 3:
				draw_rect(Rect2(c.x - 24 + k * 16, c.y - 4 - (k % 2) * 14, 15, 14), Color("c0392b"))
		3:  # banheiro
			draw_rect(Rect2(c.x - 14, c.y - 24, 28, 44), Color("6b4a33")); draw_circle(Vector2(c.x + 8, c.y), 2, UiTheme.YELLOW)
