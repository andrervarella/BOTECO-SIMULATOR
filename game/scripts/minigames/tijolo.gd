extends Control
## Assentar tijolo no prumo: o tijolo vai e volta em cima da parede; toque pra soltar.
## O pedaço que sobra pra fora da fiada de baixo cai (com a massa). Ficou estreito demais, o tijolo despenca.
## Quanto mais alinhado, mais "no prumo". Termina quando assenta todos os tijolos ou despenca 3.

signal finished(result: Dictionary)

const TOTAL := 7
const MIN_W := 0.035          # largura mínima (fração da área) pro tijolo parar em pé

var title := ""
var bonus := 0                 # nível do aspecto: deixa o tijolo mais lento
var rows: Array = []           # [{x, w}] em fração da largura da área (0..1)
var cur_w := 0.30
var t := 0.0
var speed := 0.9
var caidos := 0
var bons := 0                  # quase perfeitos
var msg := ""
var done := false
var _font: Font
var _flash := 0.0
var _flash_col := Color.WHITE
var _cut: Array = []           # pedaços caindo: {x, w, y, vy, row}
var autoplay := false
var _bg: Texture2D
var _auto_t := 0.0

const FALAS_PERFEITO := ["No prumo, patrão! Nem o nível acha defeito!", "Isso é arte! Põe na parede do museu!", "Mestre de obra! Vou te pagar... semana que vem."]
const FALAS_OK := ["Torto, mas é estilo.", "Passa massa que ninguém vê.", "Tá bom. Pra parede do vizinho tá ótimo."]
const FALAS_CAIU := ["Caiu! O tijolo pediu demissão!", "Ó o pé! Ó o pé!", "Esse tijolo era de oito furo, tá explicado."]

func _init(p_title: String, p_bonus: int) -> void:
	title = p_title; bonus = p_bonus

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	_bg = load("res://assets/ui/cenas/obra_casa.png")
	rows = [{"x": 0.35, "w": 0.30}]          # a fiada que já tava lá
	_novo()
	msg = "Toque na tela (ou E) pra soltar o tijolo em cima da fiada!"

func _novo() -> void:
	t = randf() * 2.0
	speed = clampf(0.85 + rows.size() * 0.12 - bonus * 0.05, 0.6, 1.9)

func _pos_x() -> float:
	## posição esquerda do tijolo que balança
	var ida := 0.5 - 0.5 * cos(t * PI)
	return ida * (1.0 - cur_w)

func _process(delta: float) -> void:
	if not done:
		t += delta * speed
	_flash = maxf(0, _flash - delta * 3)
	for c in _cut:
		c["vy"] += delta * 900.0
		c["y"] += c["vy"] * delta
	_cut = _cut.filter(func(c): return c["y"] < 900)
	if autoplay and not done:
		_auto_t += delta
		var base: Dictionary = rows[-1]
		if _auto_t > 0.5 and (absf(_pos_x() - base["x"]) < 0.04 or randf() < 0.004):
			_auto_t = 0.0
			_soltar()
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_soltar()
		accept_event()

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_interact") or e.is_action_pressed("ui_accept"):
		_soltar()
		get_viewport().set_input_as_handled()

func _soltar() -> void:
	if done:
		return
	var base: Dictionary = rows[-1]
	var x := _pos_x()
	var l := maxf(x, base["x"])
	var r := minf(x + cur_w, base["x"] + base["w"])
	var w := r - l
	var lvl := rows.size()
	if w < MIN_W:
		caidos += 1
		_cut.append({"x": x, "w": cur_w, "y": 0.0, "vy": 0.0, "row": lvl})
		Sfx.play("tombo", -6)
		msg = FALAS_CAIU[randi() % FALAS_CAIU.size()]
		_flash = 1.0; _flash_col = UiTheme.RED
	else:
		if x < l: _cut.append({"x": x, "w": l - x, "y": 0.0, "vy": 0.0, "row": lvl})
		if x + cur_w > r: _cut.append({"x": r, "w": x + cur_w - r, "y": 0.0, "vy": 0.0, "row": lvl})
		var perfeito := absf(x - base["x"]) < 0.012
		if perfeito:
			w = base["w"]; l = base["x"]     # encaixe perfeito não perde nada
			bons += 1
			msg = FALAS_PERFEITO[randi() % FALAS_PERFEITO.size()]
			_flash_col = UiTheme.GREEN
			Sfx.play("chave", -2)
		else:
			msg = FALAS_OK[randi() % FALAS_OK.size()]
			_flash_col = UiTheme.YELLOW
			Sfx.play("soco_mesa", -10)
		_flash = 1.0
		rows.append({"x": l, "w": w})
		cur_w = w
	_novo()
	if rows.size() - 1 >= TOTAL or caidos >= 3:
		done = true
		var assentados := rows.size() - 1
		if caidos >= 3: msg = "Desabou a fiada! O Vardeci disse que foi o vento."
		elif bons >= 4: msg = "Parede no prumo! O Vardeci vai dizer que foi ele."
		else: msg = "Tá de pé. Torta, mas de pé."
		await get_tree().create_timer(1.2).timeout
		finished.emit({"score": assentados, "bons": bons, "caidos": caidos, "prumo": cur_w / 0.30})

func _draw() -> void:
	var W := size.x; var H := size.y
	draw_rect(Rect2(0, 0, W, H), Color(0.06, 0.05, 0.05, 0.86))
	var pw := minf(520.0, W - 40); var px := (W - pw) / 2
	var top := H * 0.12; var ph := H * 0.76
	draw_rect(Rect2(px - 10, top, pw + 20, ph), Color(UiTheme.BG, 0.98))
	if _bg:   # a obra do Vardeci ao fundo, escurecida
		var src_w := _bg.get_width() * minf(1.0, (pw + 20) / ph * _bg.get_height() / _bg.get_width())
		var src := Rect2((_bg.get_width() - src_w) / 2, 0, src_w, _bg.get_height())
		draw_texture_rect_region(_bg, Rect2(px - 10, top, pw + 20, ph), src, Color(0.42, 0.38, 0.36))
		draw_rect(Rect2(px - 10, top, pw + 20, 64), Color(0, 0, 0, 0.45))
	draw_rect(Rect2(px - 10, top, pw + 20, ph), UiTheme.YELLOW, false, 2.0)
	_text(title, Vector2(W / 2, top + 26), 18, UiTheme.YELLOW)
	var assent := rows.size() - 1
	_text("Tijolos %d/%d   •   No prumo %d   •   Caíram %d/3" % [assent, TOTAL, bons, caidos], Vector2(W / 2, top + 50), 12, UiTheme.CREAM)
	# chão de terra e área da parede
	var bh := clampf(ph * 0.07, 18.0, 30.0)
	var ground := top + ph - 70
	draw_rect(Rect2(px, ground, pw, 14), Color("6b4a2f"))
	draw_rect(Rect2(px, ground + 14, pw, 4), Color("4a3220"))
	# fiadas assentadas
	for i in rows.size():
		var rw: Dictionary = rows[i]
		var y := ground - (i + 1) * bh
		_tijolo(px + pw * rw["x"], y, pw * rw["w"], bh, i == 0)
	# pedaços caindo
	for c in _cut:
		var y2: float = ground - (c["row"] + 1) * bh + c["y"]
		_tijolo(px + pw * c["x"], y2, pw * c["w"], bh, false, 0.75)
	# tijolo que balança (e o prumo: linha com peso)
	if not done:
		var yb := ground - (rows.size() + 1) * bh - 18
		var bx := px + pw * _pos_x()
		var base: Dictionary = rows[-1]
		var lx: float = px + pw * float(base["x"])
		draw_line(Vector2(lx, top + 62), Vector2(lx, ground - rows.size() * bh), Color(UiTheme.CREAM, 0.25), 1.0)
		draw_circle(Vector2(lx, top + 66), 4, Color("9aa0a6"))
		_tijolo(bx, yb, pw * cur_w, bh, false)
	var col := UiTheme.CREAM.lerp(_flash_col, _flash)
	_text(msg, Vector2(W / 2, ground + 44), 14, col)
	_text("TOQUE EM QUALQUER LUGAR", Vector2(W / 2, top + ph - 8), 11, Color(UiTheme.CREAM, 0.6))

func _tijolo(x: float, y: float, w: float, h: float, base: bool, alpha := 1.0) -> void:
	var c := Color("b5562f") if not base else Color("8f8a80")
	c.a = alpha
	draw_rect(Rect2(x, y, w, h), c)
	draw_rect(Rect2(x, y, w, 3), Color(c.lightened(0.18), alpha))
	draw_rect(Rect2(x, y + h - 3, w, 3), Color(c.darkened(0.25), alpha))
	# furos e massa escorrendo
	if not base and w > 24:
		var n := int(w / 22)
		for k in n:
			draw_rect(Rect2(x + 8 + k * 22, y + h * 0.35, 6, h * 0.3), Color(0.25, 0.1, 0.05, 0.55 * alpha))
	draw_rect(Rect2(x, y + h - 1, w, 2), Color(0.85, 0.82, 0.74, 0.8 * alpha))
	draw_rect(Rect2(x, y, w, h), Color(0, 0, 0, 0.6 * alpha), false, 1.5)

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.8))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
