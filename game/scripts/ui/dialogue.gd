extends Control
## Caixa de diálogo com retrato, nome, texto com digitação e escolhas grandes (toque/teclado).

signal advanced
signal chosen(index: int)

var panel: PanelContainer
var portrait: TextureRect
var name_l: Label
var text_l: RichTextLabel
var hint_l: Label
var choices_box: GridContainer
var typing := false
var _full := ""
var _choice_mode := false
var _tw: Tween

var name_plate: PanelContainer
var port_frame: PanelContainer
var _blink := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	(func(): _solta_toque(self)).call_deferred()
	# Caixa principal: "lousa de boteco" (madeira escura, filete amarelo por dentro).
	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 6; panel.offset_right = -6
	panel.offset_top = -124; panel.offset_bottom = -4
	var st := UiTheme.tex("panel", 12, 128, 16, 16, 10)
	panel.add_theme_stylebox_override("panel", st)
	add_child(panel)
	var inner := Panel.new()
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ist := StyleBoxFlat.new(); ist.draw_center = false
	ist.border_color = Color(UiTheme.YELLOW, 0.35); ist.set_border_width_all(1); ist.set_corner_radius_all(6)
	inner.add_theme_stylebox_override("panel", ist)
	inner.queue_free()
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 2)
	panel.add_child(v)
	text_l = RichTextLabel.new()
	text_l.bbcode_enabled = true
	text_l.fit_content = true
	text_l.scroll_active = false
	text_l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_l.add_theme_font_size_override("normal_font_size", 19)
	text_l.add_theme_font_size_override("bold_font_size", 19)
	text_l.add_theme_constant_override("line_separation", 2)
	text_l.add_theme_color_override("default_color", UiTheme.CREAM)
	text_l.add_theme_constant_override("outline_size", 4)
	text_l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	text_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(text_l)
	hint_l = UiTheme.label(Pc.t("toque pra continuar  »"), 13, UiTheme.YELLOW, 3)
	hint_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(hint_l)
	# Retrato em moldura, saltando para fora da caixa (como foto de parede de bar).
	port_frame = PanelContainer.new()
	var pst := UiTheme.tex("panel_gold", 12, 5, 5, 7, 7)
	port_frame.add_theme_stylebox_override("panel", pst)
	port_frame.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	port_frame.offset_left = 14; port_frame.offset_top = -150
	port_frame.offset_right = 126; port_frame.offset_bottom = -38
	port_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(port_frame)
	var bgp := ColorRect.new(); bgp.color = Color("6b4a33"); bgp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_frame.add_child(bgp)
	portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(106, 106)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	port_frame.add_child(portrait)
	# Placa com o nome (amarela, letra escura).
	name_plate = PanelContainer.new()
	var nst := UiTheme.tex("tag", 6, 12, 2, 14, 4)
	name_plate.add_theme_stylebox_override("panel", nst)
	name_plate.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	name_plate.offset_left = 134; name_plate.offset_top = -136; name_plate.offset_bottom = -114
	name_plate.grow_vertical = Control.GROW_DIRECTION_BEGIN
	name_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(name_plate)
	name_l = UiTheme.label("", 15, UiTheme.YELLOW, 3)
	if UiTheme.title_font() != null:
		name_l.add_theme_font_override("font", UiTheme.title_font())
	name_plate.add_child(name_l)
	choices_box = GridContainer.new()
	choices_box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	choices_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	choices_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	choices_box.offset_right = -10
	choices_box.offset_bottom = -132
	choices_box.add_theme_constant_override("h_separation", 6)
	choices_box.add_theme_constant_override("v_separation", 5)
	add_child(choices_box)
	hide()

func _process(d: float) -> void:
	if visible and hint_l.visible:
		_blink += d * 4.0
		hint_l.modulate.a = 0.55 + 0.45 * sin(_blink)

func show_line(pid: String, who: String, text: String) -> void:
	show()
	_choice_mode = false
	for c in choices_box.get_children(): c.queue_free()
	var path := "res://assets/portraits/%s.png" % preload("res://scripts/actor.gd").skin(pid)
	port_frame.visible = pid != "" and ResourceLoader.exists(path)
	if port_frame.visible:
		var emo := Emocao.de(pid, text)
		portrait.texture = load(Emocao.arte(pid, emo) if emo != "" else path)
		Emocao.mexe(self, emo)
	var st: StyleBox = panel.get_theme_stylebox("panel")
	st.content_margin_left = 128 if port_frame.visible else 16
	name_l.text = who
	name_plate.visible = who != ""
	name_plate.offset_left = 134 if port_frame.visible else 16
	_full = text
	text_l.text = text
	_cabe(text, st.content_margin_left)
	text_l.visible_ratio = 0.0
	typing = true
	hint_l.visible = false
	if _tw: _tw.kill()
	_tw = create_tween()
	_tw.tween_property(text_l, "visible_ratio", 1.0, clampf(text.length() * 0.022, 0.25, 2.2))
	_tw.tween_callback(func(): typing = false; hint_l.visible = true)

## Texto comprido diminui um pouco pra caber inteiro na caixa (antes a última linha saía da tela).
func _cabe(text: String, esq: float) -> void:
	var larg: float = get_viewport().get_visible_rect().size.x - 12.0 - esq - 18.0
	var f: Font = text_l.get_theme_font("normal_font")
	var fs := 19
	while fs > 13:
		var h: float = f.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, larg, fs).y
		h += 2.0 * (h / f.get_height(fs) - 1.0)
		if h <= 78.0: break
		fs -= 1
	text_l.add_theme_font_size_override("normal_font_size", fs)
	text_l.add_theme_font_size_override("bold_font_size", fs)

func show_choices(opts: Array) -> void:
	_choice_mode = true
	hint_l.visible = false
	if _tw: _tw.kill()
	text_l.visible_ratio = 1.0; typing = false
	for c in choices_box.get_children(): c.queue_free()
	# muitas opções: duas colunas e botões mais baixos, pra lista nunca passar do topo da tela
	var muitas: bool = opts.size() > 4
	var larg_tela: float = get_viewport().get_visible_rect().size.x
	choices_box.columns = 2 if muitas else 1
	var larg: float = clampf((larg_tela - 40.0) / 2.0, 250.0, 360.0) if muitas else 340.0
	for i in opts.size():
		var o: Dictionary = opts[i]
		var b := Button.new()
		var tag: String = o.get("tag", "")
		# Todas as opções com o MESMO visual: nada entrega qual é a "boa".
		b.text = ("%s! %s" % [tag.trim_suffix("!"), o["t"]]) if tag != "" else o["t"]
		b.custom_minimum_size = Vector2(larg, 34 if muitas else 40)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.focus_mode = Control.FOCUS_ALL
		b.add_theme_font_size_override("font_size", 14 if muitas else 16)
		if muitas: UiTheme.btn_styles(b, 10, 4, 10, 5)
		else: UiTheme.btn_styles(b, 14, 7, 14, 9)
		if o.get("disabled", false):
			b.disabled = true
		var idx := i
		b.pressed.connect(func(): _pick(idx))
		choices_box.add_child(b)
	await get_tree().process_frame
	# quatro opções compridas passavam do topo da tela: aperta letra e margem até caber
	for fs in [15, 14, 13]:
		var alt: float = float(choices_box.get_theme_constant("v_separation")) * maxi(0, opts.size() - 1)
		for b in choices_box.get_children():
			if not b.is_queued_for_deletion(): alt += b.get_combined_minimum_size().y
		if muitas or alt <= panel.global_position.y - 6.0: break
		for b in choices_box.get_children():
			if b.is_queued_for_deletion(): continue
			b.custom_minimum_size.x = 400.0; b.custom_minimum_size.y = 34
			b.add_theme_font_size_override("font_size", fs); UiTheme.btn_styles(b, 12, 4, 12, 5)
		await get_tree().process_frame
	# Foco só no teclado: no celular nenhuma opção aparece "destacada" de cara.
	if choices_box.get_child_count() > 0 and not DisplayServer.is_touchscreen_available():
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

## A caixa inteira deixa o toque passar: Pc.t("toque pra continuar") vale em cima dela também (antes só valia fora).
func _solta_toque(n: Node) -> void:
	if n is Control and not (n is BaseButton): (n as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in n.get_children(): _solta_toque(c)

func tap() -> void:
	if typing:
		if _tw: _tw.kill()
		text_l.visible_ratio = 1.0
		typing = false
		hint_l.visible = true
	else:
		advanced.emit()
