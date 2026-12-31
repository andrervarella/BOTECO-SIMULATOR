extends Control
## HUD compacto: retrato/nome/nível/XP, dinheiro/hora, objetivo, avisos (toasts).

var portrait: TextureRect
var name_l: Label
var lvl_l: Label
var xp_bar: ProgressBar
var title_l: Label
var money_l: Label
var poder_bar: ProgressBar      # CARA DE PAU: enche com trapalhada (donos/poderes.gd)
var _poder_st: StyleBoxFlat
var _poder_tw: Tween
var lata_box: VBoxContainer
var lata_l: Label
var lata_bar: ProgressBar
var clock_l: Label
var obj_l: Label
var obj_panel: PanelContainer
var toasts: VBoxContainer
var pause_btn: Button
signal pause_pressed
signal map_pressed
signal ficha_pressed
var _ficha_tab: Control
var _pulse := 0.0
var _xp_tw: Tween
var money_shown := -1.0   # valor que o HUD mostra agora (sobe contando até o real)
var _money_tw: Tween
var _money_pid := ""

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# --- canto superior esquerdo
	# Card do personagem: é um botão. Toque abre a FICHA (níveis, títulos, aspectos).
	var p := Button.new()
	p.position = Vector2(6, 6)
	p.focus_mode = Control.FOCUS_NONE
	var cst := UiTheme.tex("panel_gold", 12, 6, 5, 10, 7)
	var cst2 := UiTheme.tex("panel_red", 10, 6, 5, 10, 7)
	p.add_theme_stylebox_override("normal", cst)
	p.add_theme_stylebox_override("hover", cst2)
	p.add_theme_stylebox_override("pressed", cst2)
	p.pressed.connect(func(): ficha_pressed.emit())
	add_child(p)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(h)
	p.custom_minimum_size = Vector2(176, 63)
	# o cartão acompanha o nome/título (letra maior não pode vazar da moldura)
	h.minimum_size_changed.connect(func(): p.custom_minimum_size.x = maxf(176, h.get_combined_minimum_size().x + 18); p.size.x = p.custom_minimum_size.x)
	h.position = Vector2(6, 5)
	var pf := PanelContainer.new()
	var pfs := UiTheme.box(Color("6b4a33"), Color("8a5a32"), 2, 5, 1.0); pfs.set_content_margin_all(1)
	pf.add_theme_stylebox_override("panel", pfs)
	pf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(pf)
	portrait = TextureRect.new()
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pf.add_child(portrait)
	portrait.custom_minimum_size = Vector2(42, 42)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 1)
	h.add_child(v)
	var top := HBoxContainer.new()
	name_l = _tit("Adilson", 15, UiTheme.YELLOW)
	lvl_l = _tit("Nv. 1", 13, UiTheme.CREAM)
	top.add_child(name_l); top.add_child(lvl_l)
	v.add_child(top)
	title_l = UiTheme.label("", 11, UiTheme.CREAM)
	v.add_child(title_l)
	xp_bar = ProgressBar.new()
	xp_bar.custom_minimum_size = Vector2(96, 9)
	xp_bar.show_percentage = false
	xp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(xp_bar)
	poder_bar = ProgressBar.new(); poder_bar.show_percentage = false; poder_bar.custom_minimum_size = Vector2(96, 6); poder_bar.max_value = 100; poder_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_poder_st = StyleBoxFlat.new(); _poder_st.bg_color = Color("e0483a"); _poder_st.set_corner_radius_all(2)
	var pbg := StyleBoxFlat.new(); pbg.bg_color = Color(0, 0, 0, 0.55); pbg.set_corner_radius_all(2)
	poder_bar.add_theme_stylebox_override("fill", _poder_st); poder_bar.add_theme_stylebox_override("background", pbg); v.add_child(poder_bar)
	# etiqueta "FICHA" pendurada no card, para ficar claro que dá pra tocar
	var tab := PanelContainer.new()
	tab.add_theme_stylebox_override("panel", RelevoBox.novo(UiTheme.B_PADRAO, false, false, 8, 2, 8, 5, 7, 3.0))
	tab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tab.position = Vector2(112, 54)
	p.resized.connect(func(): tab.position.x = p.size.x - tab.size.x - 4)
	p.add_child(tab)
	var tl := _tit("FICHA +", 12, Color.WHITE)
	tab.add_child(tl)
	_ficha_tab = tab
	# --- canto superior direito
	var rp := PanelContainer.new()
	rp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rp.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	rp.position = Vector2(-150, 6)
	rp.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	add_child(rp)
	var rv := VBoxContainer.new(); rv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rv.add_theme_constant_override("separation", 2)
	rp.add_child(rv)
	var rh := HBoxContainer.new()
	rv.add_child(rh)
	money_l = _tit("R$ 0,00", 16, Color("8ee07f"))
	clock_l = _tit("14:00", 16, UiTheme.CREAM)
	rh.add_child(money_l); rh.add_child(clock_l)
	# meta da semana: a lata do bar (Salve o bar)
	lata_box = VBoxContainer.new(); lata_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lata_box.add_theme_constant_override("separation", 0)
	rv.add_child(lata_box)
	lata_l = _tit("SALVE O BAR", 11, UiTheme.YELLOW)
	lata_box.add_child(lata_l)
	lata_bar = ProgressBar.new(); lata_bar.show_percentage = false
	lata_bar.custom_minimum_size = Vector2(0, 7); lata_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fg := StyleBoxFlat.new(); fg.bg_color = UiTheme.GREEN
	var bgs := StyleBoxFlat.new(); bgs.bg_color = Color(0, 0, 0, 0.5)
	lata_bar.add_theme_stylebox_override("fill", fg); lata_bar.add_theme_stylebox_override("background", bgs)
	lata_box.add_child(lata_bar)
	lata_box.visible = false
	# MENU fica no alto, ao lado do cartão do personagem: no canto direito os balões de resposta
	# e os avisos cobriam o botão.
	pause_btn = Button.new()
	pause_btn.text = "MENU"
	UiTheme.relevo(pause_btn, UiTheme.B_MENU, 12, 5, 12, 9)
	pause_btn.add_theme_font_size_override("font_size", 17)
	pause_btn.custom_minimum_size = Vector2(66, 36)
	pause_btn.focus_mode = Control.FOCUS_NONE
	pause_btn.pressed.connect(func(): pause_pressed.emit())
	add_child(pause_btn)
	pause_btn.position = Vector2(p.position.x + 214, 8)
	p.resized.connect(func(): pause_btn.position = Vector2(p.position.x + p.size.x + 8, 8))
	rp.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 6)
	# --- objetivo
	# missão: painel que pisca de leve, com "!" e "MAPA"; tocar abre o mapa do bairro
	obj_panel = PanelContainer.new()
	obj_panel.position = Vector2(6, 83)
	obj_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	obj_panel.add_theme_stylebox_override("panel", RelevoBox.novo(UiTheme.B_CREME, false, false, 10, 5, 10, 9))
	obj_panel.gui_input.connect(func(e): if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed): map_pressed.emit())
	add_child(obj_panel)
	var oh := HBoxContainer.new(); oh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	oh.add_theme_constant_override("separation", 7)
	obj_panel.add_child(oh)
	obj_ic = TextureRect.new(); obj_ic.custom_minimum_size = Vector2(32, 32); obj_ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	obj_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; obj_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	obj_ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	oh.add_child(obj_ic)
	var ov := VBoxContainer.new(); ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ov.add_theme_constant_override("separation", -1)
	oh.add_child(ov)
	obj_top = HBoxContainer.new(); obj_top.mouse_filter = Control.MOUSE_FILTER_IGNORE; ov.add_child(obj_top)
	obj_head = UiTheme.label("MISSÃO", 11, Color("a82c1a"))
	if UiTheme.title_font() != null: obj_head.add_theme_font_override("font", UiTheme.title_font())
	obj_top.add_child(obj_head)
	obj_pts = _Bolinhas.new(); obj_top.add_child(obj_pts)
	obj_l = UiTheme.label("", 14, UiTheme.TINTA)
	obj_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	obj_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	obj_l.custom_minimum_size = Vector2(158, 0)
	ov.add_child(obj_l)
	obj_pr = UiTheme.label("", 12, Color("2f7a22")); obj_pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ov.add_child(obj_pr)
	# --- toasts
	toasts = VBoxContainer.new()
	toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(toasts)
	toasts.anchor_left = 0.5; toasts.anchor_right = 0.5
	toasts.offset_left = -160; toasts.offset_right = 185; toasts.offset_top = 44
	GS.changed.connect(refresh)
	GS.toast.connect(_toast)
	refresh()

## Letra de placa (grossa, com contorno) pros números e nomes do HUD.
func _tit(t: String, fs: int, cor: Color) -> Label:
	var l := UiTheme.label(t, fs, cor, 4)
	if UiTheme.title_font() != null: l.add_theme_font_override("font", UiTheme.title_font())
	l.add_theme_color_override("font_outline_color", Color("2a1608"))
	return l

func refresh() -> void:
	pause_btn.visible = not (GS.demo_jogo and GS.step.begins_with("dj_"))      # na parte corrida da demo o menu não abre
	var pid := GS.current
	var ch: Dictionary = GS.c()
	var ap: String = String(GS.f("apelido_" + pid, ""))
	name_l.text = GS.NAMES[pid]
	lvl_l.text = "Nv. %d" % ch["level"]
	title_l.text = GS.title(pid) if ap == "" else "vulgo \"%s\"" % ap.replace("\"", "")
	var pr := GS.xp_progress(pid)
	# a barra enche deslizando (nunca troca o número de uma vez); se subiu de nível, recomeça do zero
	if xp_bar.max_value != pr[1] or pr[0] < xp_bar.value:
		xp_bar.max_value = pr[1]; xp_bar.value = 0
	if _xp_tw and _xp_tw.is_valid(): _xp_tw.kill()
	_xp_tw = create_tween(); _xp_tw.tween_property(xp_bar, "value", float(pr[0]), 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var pb := Poderes.barra(pid)
	poder_bar.visible = Poderes.ativo() and (pb > 0 or GS.f("poder_ensinou", false))
	if _poder_tw and _poder_tw.is_valid(): _poder_tw.kill()
	_poder_tw = create_tween(); _poder_tw.tween_property(poder_bar, "value", float(pb), 0.5).set_ease(Tween.EASE_OUT)
	if Poderes.ativo() and pb >= Poderes.CHEIA: title_l.text = Poderes.P[pid]["n"] + " pronto!"
	_mostra_dinheiro(float(ch["money"]), pid)
	clock_l.text = GS.clock()
	if lata_box:
		var meta: float = load("res://scripts/semana/despejo.gd").META
		var v: float = float(GS.f("lata_bar", 0.0))
		lata_box.visible = GS.step == "semana"
		lata_bar.max_value = meta; lata_bar.value = minf(v, meta)
		lata_l.text = "BAR SALVO!" if v >= meta else "SALVE O BAR: %d/%d" % [int(v), int(meta)]
	var path := "res://assets/portraits/%s.png" % preload("res://scripts/actor.gd").skin(pid)
	if ResourceLoader.exists(path):
		portrait.texture = load(path)
	rp_fix()

func rp_fix() -> void:
	pass

var obj_ic: TextureRect
var obj_top: HBoxContainer
var obj_pts: Control
var obj_pr: Label

## Ações que sobram no turno, em bolinhas (cheia = ainda tem).
class _Bolinhas extends Control:
	var n := 0
	func _ready() -> void: custom_minimum_size = Vector2(44, 12); mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		for i in n:
			draw_circle(Vector2(8 + i * 12, 8), 4.6, Color("2a1608")); draw_circle(Vector2(8 + i * 12, 8), 3.2, Color("4fa83d"))

## Um objetivo por vez: desenho, frase curta e prêmio. O resto dos detalhes fica no MENU > Missão.
func set_missao(m: Dictionary) -> void:
	var t := String(m.get("t", ""))
	obj_panel.visible = t != ""
	if t == "": return
	var mudou := t != obj_l.text
	obj_head.text = String(m.get("cab", "MISSÃO"))
	obj_pts.n = int(m.get("acoes", 0)); obj_pts.visible = obj_pts.n > 0
	obj_pts.custom_minimum_size.x = 8 + 12 * obj_pts.n; obj_pts.queue_redraw()
	obj_l.text = t
	var ic: Texture2D = FlowUi.icone(String(m.get("ic", "")))
	obj_ic.texture = ic; obj_ic.visible = ic != null
	obj_pr.text = String(m.get("premio", "")); obj_pr.visible = obj_pr.text != ""
	obj_panel.reset_size.call_deferred()
	if mudou:
		var tw := create_tween()
		obj_panel.pivot_offset = Vector2(0, 20); obj_panel.scale = Vector2(1.12, 1.12)
		tw.tween_property(obj_panel, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Moedas voando do meio da tela até a lata do bar (canto direito).
func voa_moedas() -> void:
	var t: Texture2D = FlowUi.icone("moeda")
	if t == null: return
	var de := size / 2; var ate: Vector2 = lata_box.global_position + Vector2(20, 8)
	for i in 7:
		var c := TextureRect.new(); c.texture = t; c.size = Vector2(22, 22); c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c); c.position = de
		var tw := create_tween()
		tw.tween_property(c, "position", de + Vector2(randf_range(-60, 60), randf_range(-50, 20)), 0.22).set_ease(Tween.EASE_OUT)
		tw.tween_interval(i * 0.05)
		tw.tween_property(c, "position", ate, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(c.queue_free)
	var pp := create_tween(); pp.tween_interval(0.75)
	pp.tween_property(lata_box, "modulate", Color(1.8, 1.7, 0.9), 0.12); pp.tween_property(lata_box, "modulate", Color.WHITE, 0.4)

var _recent := {}
var mudo := false   # enquanto o cartão de desfecho já mostra os pontos, o aviso não repete
func _toast(text: String, kind: String) -> void:
	text = Pc.t(text)
	if mudo and kind != "money" and kind != "achv": return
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
	pc.add_theme_stylebox_override("panel", UiTheme.tex("panel", 12, 10, 6, 12, 8))
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := UiTheme.label(text, 16, col, 4)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pc.add_child(l)
	toasts.add_child(pc)
	if toasts.get_child_count() > 3:
		toasts.get_child(0).queue_free()
	pc.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(pc, "modulate:a", 1.0, 0.2)
	tw.tween_interval(2.6 if kind != "level" else 3.6)
	tw.tween_property(pc, "modulate:a", 0.0, 0.4)
	tw.tween_callback(pc.queue_free)


var obj_head: Label
func _process(d: float) -> void:
	if _ficha_tab:
		_pulse += d * 3.0
		if poder_bar and poder_bar.visible: _poder_st.bg_color = Color("e0483a").lerp(Color("ffd23a"), 0.5 + 0.5 * sin(_pulse * 2.0)) if poder_bar.value >= 99.0 else Color("e0483a")
		_ficha_tab.scale = Vector2.ONE * (1.0 + 0.06 * maxf(0.0, sin(_pulse)))


## Dinheiro nunca troca de uma vez (aprendizados 1.2 e 8.1): sobe/desce contando e, quando entra grana, o valor dá um pulinho verde.
func _mostra_dinheiro(alvo: float, pid: String) -> void:
	if money_shown < 0.0 or pid != _money_pid:   # primeira vez ou trocou de protagonista: mostra direto
		_money_pid = pid; _set_money(alvo); return
	if is_equal_approx(alvo, money_shown) and not (_money_tw and _money_tw.is_valid()): return
	if _money_tw and _money_tw.is_valid(): _money_tw.kill()
	var ganhou := alvo > money_shown
	_money_tw = create_tween()
	_money_tw.tween_method(_set_money, money_shown, alvo, clampf(absf(alvo - money_shown) / 40.0, 0.35, 0.9)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if ganhou:
		money_l.pivot_offset = money_l.size / 2
		var pop := create_tween()
		pop.tween_property(money_l, "scale", Vector2(1.35, 1.35), 0.1).set_trans(Tween.TRANS_BACK)
		pop.parallel().tween_property(money_l, "modulate", Color(1.6, 1.6, 1.0), 0.1)
		pop.tween_property(money_l, "scale", Vector2.ONE, 0.25)
		pop.parallel().tween_property(money_l, "modulate", Color.WHITE, 0.25)

func _set_money(v: float) -> void:
	money_shown = v
	money_l.text = GS.brl(v)
