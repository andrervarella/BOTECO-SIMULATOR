extends Control
## HUD compacto: retrato/nome/nível/XP, dinheiro/hora, objetivo, avisos (toasts).

var portrait: TextureRect
var name_l: Label
var lvl_l: Label
var xp_bar: ProgressBar
var money_l: Label
var clock_l: Label
var obj_l: Label
var obj_panel: PanelContainer
var toasts: VBoxContainer
var pause_btn: Button
signal pause_pressed

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# --- canto superior esquerdo
	var p := PanelContainer.new()
	p.position = Vector2(6, 6)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)
	var h := HBoxContainer.new()
	p.add_child(h)
	portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(36, 36)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	h.add_child(portrait)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 1)
	h.add_child(v)
	var top := HBoxContainer.new()
	name_l = UiTheme.label("Adilson", 13, UiTheme.YELLOW)
	lvl_l = UiTheme.label("Nv. 1", 11)
	top.add_child(name_l); top.add_child(lvl_l)
	v.add_child(top)
	xp_bar = ProgressBar.new()
	xp_bar.custom_minimum_size = Vector2(96, 7)
	xp_bar.show_percentage = false
	v.add_child(xp_bar)
	# --- canto superior direito
	var rp := PanelContainer.new()
	rp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rp.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	rp.position = Vector2(-150, 6)
	rp.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	add_child(rp)
	var rh := HBoxContainer.new()
	rp.add_child(rh)
	money_l = UiTheme.label("R$ 0,00", 13, UiTheme.GREEN)
	clock_l = UiTheme.label("14:00", 13)
	rh.add_child(money_l); rh.add_child(clock_l)
	pause_btn = Button.new()
	pause_btn.text = "II"
	pause_btn.custom_minimum_size = Vector2(30, 26)
	pause_btn.focus_mode = Control.FOCUS_NONE
	pause_btn.pressed.connect(func(): pause_pressed.emit())
	rh.add_child(pause_btn)
	rp.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 6)
	# --- objetivo
	obj_panel = PanelContainer.new()
	obj_panel.position = Vector2(6, 54)
	obj_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	obj_panel.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.BG, UiTheme.YELLOW, 1, 5, 0.8))
	add_child(obj_panel)
	obj_l = UiTheme.label("", 11)
	obj_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	obj_l.custom_minimum_size = Vector2(190, 0)
	obj_panel.add_child(obj_l)
	# --- toasts
	toasts = VBoxContainer.new()
	toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(toasts)
	toasts.anchor_left = 0.5; toasts.anchor_right = 0.5
	toasts.offset_left = -140; toasts.offset_right = 140; toasts.offset_top = 44
	GS.changed.connect(refresh)
	GS.toast.connect(_toast)
	refresh()

func refresh() -> void:
	var pid := GS.current
	var ch: Dictionary = GS.c()
	name_l.text = GS.NAMES[pid]
	lvl_l.text = "Nv. %d" % ch["level"]
	var pr := GS.xp_progress(pid)
	xp_bar.max_value = pr[1]; xp_bar.value = pr[0]
	money_l.text = GS.brl(ch["money"])
	clock_l.text = GS.clock()
	var path := "res://assets/portraits/%s.png" % pid
	if ResourceLoader.exists(path):
		portrait.texture = load(path)
	rp_fix()

func rp_fix() -> void:
	pass

func set_objective(t: String) -> void:
	obj_l.text = "» " + t if t != "" else ""
	obj_panel.visible = t != ""
	if t != "":
		var tw := create_tween()
		obj_panel.modulate = Color(1.6, 1.5, 1.0)
		tw.tween_property(obj_panel, "modulate", Color.WHITE, 0.6)

var _recent := {}
func _toast(text: String, kind: String) -> void:
	var now := Time.get_ticks_msec()
	if _recent.get(text, 0) > now - 800:
		return
	_recent[text] = now
	var col := UiTheme.CREAM
	match kind:
		"xp": col = UiTheme.BLUE; Sfx.play("xp", -6)
		"level": col = UiTheme.YELLOW; Sfx.play("levelup")
		"money": col = UiTheme.GREEN; Sfx.play("moedas", -6)
		"loss": col = UiTheme.RED
		"achv": col = UiTheme.YELLOW; Sfx.play("levelup", -4)
		"rep": col = UiTheme.GREEN
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.BG, col, 2, 8))
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := UiTheme.label(text, 12, col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pc.add_child(l)
	toasts.add_child(pc)
	if toasts.get_child_count() > 4:
		toasts.get_child(0).queue_free()
	pc.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(pc, "modulate:a", 1.0, 0.2)
	tw.tween_interval(2.6 if kind != "level" else 3.6)
	tw.tween_property(pc, "modulate:a", 0.0, 0.4)
	tw.tween_callback(pc.queue_free)
