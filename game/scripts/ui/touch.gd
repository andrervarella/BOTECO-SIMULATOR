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
	_font = ThemeDB.fallback_font

func _base() -> Vector2:
	return Vector2(54, size.y - 54)

func _btn_a() -> Vector2:
	return Vector2(size.x - 50, size.y - 52)

func _btn_b() -> Vector2:
	return Vector2(size.x - 106, size.y - 34)

func set_labels(a: String, b: String) -> void:
	if a != action_label or b != aux_label:
		action_label = a; aux_label = b
		queue_redraw()

func _input(event: InputEvent) -> void:
	if not active or not visible:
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
		if pos.distance_to(_btn_a()) < 30:
			_flash_a = 1.0; queue_redraw()
			action_pressed.emit()
			get_viewport().set_input_as_handled()
			return
		if aux_label != "" and pos.distance_to(_btn_b()) < 22:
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

func _draw() -> void:
	if not active:
		return
	var c := _base() if _stick_idx == -1 else _stick_center
	draw_circle(c, R + 4, Color(0.13, 0.11, 0.1, 0.45))
	draw_arc(c, R + 4, 0, TAU, 40, Color(UiTheme.CREAM, 0.55), 2.0, true)
	for i in 4:
		var a := i * PI / 2
		var p := c + Vector2.from_angle(a) * (R - 6)
		var tri := PackedVector2Array([p + Vector2.from_angle(a) * 5, p + Vector2.from_angle(a + 2.3) * 4, p + Vector2.from_angle(a - 2.3) * 4])
		draw_colored_polygon(tri, Color(UiTheme.CREAM, 0.5))
	draw_circle(c + _knob, 13, Color(UiTheme.YELLOW, 0.75))
	draw_arc(c + _knob, 13, 0, TAU, 30, Color(0.2, 0.12, 0.05, 0.9), 2.0, true)
	# botão AÇÃO
	var a_pos := _btn_a()
	draw_circle(a_pos, 27, Color(UiTheme.RED.darkened(0.15 - _flash_a * 0.3), 0.85))
	draw_arc(a_pos, 27, 0, TAU, 40, Color(UiTheme.CREAM, 0.9), 2.0, true)
	_center_text(action_label, a_pos, 11 if action_label.length() <= 9 else 9)
	if aux_label != "":
		var b_pos := _btn_b()
		draw_circle(b_pos, 19, Color(UiTheme.BLUE.darkened(0.25 - _flash_b * 0.3), 0.85))
		draw_arc(b_pos, 19, 0, TAU, 32, Color(UiTheme.CREAM, 0.9), 2.0, true)
		_center_text(aux_label, b_pos, 9)

func _center_text(t: String, p: Vector2, fs: int) -> void:
	var w := _font.get_string_size(t, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
	draw_string_outline(_font, p + Vector2(-w / 2, fs * 0.35), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.8))
	draw_string(_font, p + Vector2(-w / 2, fs * 0.35), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
