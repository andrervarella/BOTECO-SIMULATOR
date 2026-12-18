extends Control
## Caixa de diálogo com retrato, nome, texto com digitação e escolhas grandes (toque/teclado).

signal advanced
signal chosen(index: int)

var panel: PanelContainer
var portrait: TextureRect
var name_l: Label
var text_l: RichTextLabel
var hint_l: Label
var choices_box: VBoxContainer
var typing := false
var _full := ""
var _choice_mode := false
var _tw: Tween

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 8; panel.offset_right = -8
	panel.offset_top = -92; panel.offset_bottom = -6
	panel.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.BG, UiTheme.CREAM, 2, 8, 0.96))
	add_child(panel)
	var h := HBoxContainer.new()
	panel.add_child(h)
	portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(72, 72)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	h.add_child(portrait)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 2)
	h.add_child(v)
	name_l = UiTheme.label("", 14, UiTheme.YELLOW)
	v.add_child(name_l)
	text_l = RichTextLabel.new()
	text_l.bbcode_enabled = true
	text_l.fit_content = true
	text_l.scroll_active = false
	text_l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_l.add_theme_font_size_override("normal_font_size", 14)
	text_l.add_theme_font_size_override("bold_font_size", 14)
	text_l.add_theme_color_override("default_color", UiTheme.CREAM)
	text_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(text_l)
	hint_l = UiTheme.label("toque »", 10, Color(UiTheme.CREAM, 0.6))
	hint_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(hint_l)
	choices_box = VBoxContainer.new()
	choices_box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	choices_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	choices_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	choices_box.offset_right = -12
	choices_box.offset_bottom = -98
	choices_box.add_theme_constant_override("separation", 5)
	add_child(choices_box)
	hide()

func show_line(pid: String, who: String, text: String) -> void:
	show()
	_choice_mode = false
	for c in choices_box.get_children(): c.queue_free()
	var path := "res://assets/portraits/%s.png" % pid
	portrait.visible = pid != "" and ResourceLoader.exists(path)
	if portrait.visible:
		portrait.texture = load(path)
	name_l.text = who
	name_l.visible = who != ""
	_full = text
	text_l.text = text
	text_l.visible_ratio = 0.0
	typing = true
	hint_l.visible = false
	if _tw: _tw.kill()
	_tw = create_tween()
	_tw.tween_property(text_l, "visible_ratio", 1.0, clampf(text.length() * 0.022, 0.25, 2.2))
	_tw.tween_callback(func(): typing = false; hint_l.visible = true)

func show_choices(opts: Array) -> void:
	_choice_mode = true
	hint_l.visible = false
	if _tw: _tw.kill()
	text_l.visible_ratio = 1.0; typing = false
	for c in choices_box.get_children(): c.queue_free()
	for i in opts.size():
		var o: Dictionary = opts[i]
		var b := Button.new()
		var tag: String = o.get("tag", "")
		b.text = ("%s  %s" % [tag, o["t"]]).strip_edges() if tag != "" else o["t"]
		b.custom_minimum_size = Vector2(280, 34)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_ALL
		if tag != "":
			var col := UiTheme.tag_color(tag)
			b.add_theme_stylebox_override("normal", UiTheme.box(Color(col.darkened(0.6)), col, 2, 6))
			b.add_theme_stylebox_override("hover", UiTheme.box(Color(col.darkened(0.45)), UiTheme.YELLOW, 2, 6))
			b.add_theme_color_override("font_color", Color.WHITE)
		if o.get("disabled", false):
			b.disabled = true
		var idx := i
		b.pressed.connect(func(): _pick(idx))
		choices_box.add_child(b)
	await get_tree().process_frame
	if choices_box.get_child_count() > 0:
		choices_box.get_child(0).grab_focus()

func _pick(i: int) -> void:
	if not _choice_mode:
		return
	_choice_mode = false
	Sfx.play("clique", -8)
	for c in choices_box.get_children(): c.queue_free()
	chosen.emit(i)

func close() -> void:
	hide()
	for c in choices_box.get_children(): c.queue_free()

func _gui_input(_e) -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	if not visible or _choice_mode:
		return
	var press := false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		press = true
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_interact"):
		press = true
	if press:
		get_viewport().set_input_as_handled()
		tap()

func tap() -> void:
	if typing:
		if _tw: _tw.kill()
		text_l.visible_ratio = 1.0
		typing = false
		hint_l.visible = true
	else:
		advanced.emit()
