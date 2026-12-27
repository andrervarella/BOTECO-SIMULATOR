extends Control
## Controles de toque: analógico à esquerda; AÇÃO e botão auxiliar à direita. Multitoque.

signal action_pressed
signal aux_pressed

var stick := Vector2.ZERO
var action_label := "AÇÃO"
var aux_label := ""
var active := true
var _stick_idx := -1
var _stick_center := Vector2.ZERO
var _knob := Vector2.ZERO
const R := 30.0
var _font: Font
var _flash_a := 0.0
var _flash_b := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = UiTheme.title_font() if UiTheme.title_font() != null else ThemeDB.fallback_font

func _base() -> Vector2:
	return Vector2(54, size.y - 54)

## Botões mais altos: o canto de baixo à direita fica livre (no app do Claude ali tem o botão de minimizar).
func _btn_a() -> Vector2:
	return Vector2(size.x - 46, size.y - 104)

func _btn_b() -> Vector2:
	return Vector2(size.x - 104, size.y - 66)

func set_labels(a: String, b: String) -> void:
	if a != action_label or b != aux_label:
		action_label = a; aux_label = b
		queue_redraw()

func _input(event: InputEvent) -> void:
	if not active or not visible or Pc.on():      # no PC quem anda é o teclado
		return
	if event is InputEventScreenTouch:
		_touch(event.index, event.position, event.pressed)
	elif event is InputEventScreenDrag:
		if event.index == _stick_idx:
			_drag(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not DisplayServer.is_touchscreen_available():
		_touch(99, event.position, event.pressed)
	elif event is InputEventMouseMotion and _stick_idx == 99 and not DisplayServer.is_touchscreen_available():
		_drag(event.position)

func _touch(idx: int, pos: Vector2, pressed: bool) -> void:
	if pressed:
		if pos.distance_to(_btn_a()) < 34:
			_flash_a = 1.0; queue_redraw()
			action_pressed.emit()
			get_viewport().set_input_as_handled()
			return
		if aux_label != "" and pos.distance_to(_btn_b()) < 25:
			_flash_b = 1.0; queue_redraw()
			aux_pressed.emit()
			get_viewport().set_input_as_handled()
			return
		if pos.x < size.x * 0.42 and pos.y > size.y * 0.35 and _stick_idx == -1:
			_stick_idx = idx
			_stick_center = pos if pos.distance_to(_base()) > R * 1.6 else _base()
			_drag(pos)
			get_viewport().set_input_as_handled()
	else:
		if idx == _stick_idx:
			_stick_idx = -1
			stick = Vector2.ZERO
			_knob = Vector2.ZERO
			queue_redraw()

func _drag(pos: Vector2) -> void:
	var d := pos - _stick_center
	if d.length() > R:
		d = d.normalized() * R
	_knob = d
	stick = d / R
	if stick.length() < 0.2:
		stick = Vector2.ZERO
	queue_redraw()

func release_all() -> void:
	_stick_idx = -1; stick = Vector2.ZERO; _knob = Vector2.ZERO; queue_redraw()

func _process(delta: float) -> void:
	if _flash_a > 0 or _flash_b > 0:
		_flash_a = maxf(0, _flash_a - delta * 5); _flash_b = maxf(0, _flash_b - delta * 5)
		queue_redraw()

## Tampinha de cerveja: borda serrilhada, anel interno e brilho. Estética do boteco.
func _cap(p: Vector2, r: float, col: Color, flash: float) -> void:
	var teeth := 21
	var pts := PackedVector2Array()
	for i in teeth * 2:
		var ang := TAU * i / (teeth * 2)
		pts.append(p + Vector2.from_angle(ang) * (r if i % 2 == 0 else r - 3.2))
	# relevo: sombra no chão, "degrau" escuro embaixo e a face em cima (apertou, a face desce)
	draw_colored_polygon(_offset(pts, Vector2(0, 6)), Color(0, 0, 0, 0.35))
	draw_colored_polygon(_offset(pts, Vector2(0, 4)), col.darkened(0.6))
	p += Vector2(0, 3.0 * flash); pts = _offset(pts, Vector2(0, 3.0 * flash))
	var base := col.lightened(0.06 + flash * 0.15)
	draw_colored_polygon(pts, base)
	pts.append(pts[0])
	draw_polyline(pts, base.darkened(0.45), 1.5, true)
	draw_circle(p, r - 6, base.lightened(0.08))
	draw_arc(p, r - 6, 0, TAU, 40, base.darkened(0.35), 1.5, true)
	draw_arc(p, r - 9, PI * 1.05, PI * 1.6, 16, Color(1, 1, 1, 0.45), 2.0, true)   # brilho
	draw_arc(p, r - 2, 0, TAU, 48, Color(UiTheme.CREAM, 0.35 + flash * 0.5), 1.0, true)

func _offset(pts: PackedVector2Array, o: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q in pts: out.append(q + o)
	return out

## PC: em vez dos botões, as teclas que valem agora, no rodapé.
func _teclas_pc() -> void:
	var L := [["WASD", "ANDAR"], ["E", action_label]]
	if aux_label != "": L.append(["B", aux_label])
	L.append(["ESC", "MENU"]); var x := size.x - 12.0
	for i in range(L.size() - 1, -1, -1):
		var fs := 11; var wt := _font.get_string_size(L[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x; var wk := maxf(20.0, _font.get_string_size(L[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 10.0)
		x -= wt; var y := size.y - 24.0; draw_string_outline(_font, Vector2(x, y + 14), L[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0.16, 0.05, 0.03, 0.95)); draw_string(_font, Vector2(x, y + 14), L[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiTheme.CREAM)
		x -= wk + 5.0; draw_rect(Rect2(x - 1, y - 1, wk + 2, 22), Color("2a130a")); draw_rect(Rect2(x, y, wk, 17), Color("e9dcc0")); draw_rect(Rect2(x, y + 17, wk, 3), Color("a8895c"))
		draw_string(_font, Vector2(x + (wk - _font.get_string_size(L[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x) / 2.0, y + 13), L[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("3a2012")); x -= 12.0

func _draw() -> void:
	if not active:
		return
	if Pc.on(): _teclas_pc(); return
	# analógico: bolacha de chopp
	var c := _base() if _stick_idx == -1 else _stick_center
	var sc := PackedVector2Array()
	for i in 48:
		var ang := TAU * i / 48
		sc.append(c + Vector2.from_angle(ang) * (R + 6 + (1.5 if i % 2 == 0 else 0.0)))
	draw_colored_polygon(sc, Color("e9dcc0", 0.55))
	draw_arc(c, R + 1, 0, TAU, 48, Color("8a5a32", 0.7), 2.0, true)
	draw_arc(c, R - 5, 0, TAU, 48, Color("8a5a32", 0.4), 1.0, true)
	for i in 4:
		var a := i * PI / 2
		var p := c + Vector2.from_angle(a) * (R - 10)
		var tri := PackedVector2Array([p + Vector2.from_angle(a) * 5, p + Vector2.from_angle(a + 2.3) * 4, p + Vector2.from_angle(a - 2.3) * 4])
		draw_colored_polygon(tri, Color("6b4a33", 0.8))
	_cap(c + _knob, 14, UiTheme.YELLOW, 0.0)
	# botão AÇÃO: tampinha vermelha
	var a_pos := _btn_a()
	_cap(a_pos, 30, Color("c8402e"), _flash_a)
	_center_text(action_label, a_pos + Vector2(0, 3.0 * _flash_a), 15 if action_label.length() <= 6 else 12)
	if aux_label != "":
		var b_pos := _btn_b()
		_cap(b_pos, 21, Color("2f78a8"), _flash_b)
		_center_text(aux_label, b_pos + Vector2(0, 3.0 * _flash_b), 12)

func _center_text(t: String, p: Vector2, fs: int) -> void:
	while fs > 9 and _font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > 52.0: fs -= 1
	var w := _font.get_string_size(t, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
	draw_string_outline(_font, p + Vector2(-w / 2, fs * 0.35), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0.16, 0.05, 0.03, 0.95))
	draw_string(_font, p + Vector2(-w / 2, fs * 0.35), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
