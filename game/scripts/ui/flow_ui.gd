extends RefCounted
class_name FlowUi
## Telas do flow (22/12/2026): quadro do Mutirão, cartão de nível e cartão de melhoria do bar.
## Regra: tocável em relevo, informação plana; desenho + prêmio à vista, texto curto.

const VT := preload("res://scripts/semana/vantagens.gd")
const MT := preload("res://scripts/semana/mutirao.gd")

static func icone(id: String) -> Texture2D:
	var p := "res://assets/ui/mutirao/%s.png" % id
	return load(p) if id != "" and ResourceLoader.exists(p) else null

static func img(t: Texture2D, lado: float, pixel := true) -> TextureRect:
	var r := TextureRect.new(); r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(lado, lado); r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if pixel else CanvasItem.TEXTURE_FILTER_LINEAR
	return r

static func rosto(pid: String, lado: float) -> TextureRect:
	return img(load("res://assets/portraits/%s.png" % preload("res://scripts/actor.gd").skin(pid)), lado, false)

static func tit(t: String, fs: int, cor: Color, contorno := 4) -> Label:
	var l := UiTheme.label(t, fs, cor, contorno)
	if UiTheme.title_font() != null: l.add_theme_font_override("font", UiTheme.title_font())
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func txt(t: String, fs: int, cor: Color, larg: float) -> Label:
	var l := UiTheme.label(t, fs, cor)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(larg, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func _fundo(M) -> Control:
	var root := Control.new(); root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new(); bg.color = Color(0.06, 0.04, 0.03, 0.78); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(bg)
	M.overlay.add_child(root)
	return root

static func _entra(M, c: Control) -> void:
	await M.get_tree().process_frame
	if not is_instance_valid(c): return
	c.pivot_offset = c.size / 2; c.scale = Vector2(0.8, 0.8)
	M.create_tween().tween_property(c, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# ------------------------------------------------------------------ QUADRO DO MUTIRÃO
## Devolve "mapa" se o jogador pediu o mapa, senão "".
static func quadro(M) -> String:
	var root := _fundo(M)
	var sai := [""]; var fim := [false]
	var cc := CenterContainer.new(); cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(cc)
	var monta := func(f: Callable):
		for x in cc.get_children(): x.queue_free()
		var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); cc.add_child(v)
		v.add_child(tit("MUTIRÃO DA LATA", 24, UiTheme.YELLOW, 6))
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h)
		for pid in MT.ORDEM: h.add_child(_papel(M, pid, f))
		v.add_child(_premios())
		var b := HBoxContainer.new(); b.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_theme_constant_override("separation", 12); v.add_child(b)
		var bm := Button.new(); bm.text = "MAPA"; bm.custom_minimum_size = Vector2(110, 36); UiTheme.relevo(bm, UiTheme.B_MENU); b.add_child(bm)
		bm.pressed.connect(func(): Sfx.play("clique", -8); sai[0] = "mapa"; fim[0] = true)
		var bb := Button.new(); bb.text = "BORA!"; bb.custom_minimum_size = Vector2(150, 36); UiTheme.relevo(bb, UiTheme.B_OK); b.add_child(bb)
		bb.pressed.connect(func(): Sfx.play("clique", -8); fim[0] = true)
		return v
	var refaz := [Callable()]
	refaz[0] = func(): monta.call(refaz[0])
	_entra(M, monta.call(refaz[0]))
	if M.demo: await M.get_tree().create_timer(3.5).timeout; fim[0] = true
	while not fim[0]:
		if Input.is_action_just_pressed("ui_cancel"): break
		await M.get_tree().process_frame
	root.queue_free()
	return sai[0]

static func _papel(M, pid: String, refaz: Callable) -> Control:
	var b := MT.bico(pid); var st := MT.estado(pid)
	var agora: bool = pid == GS.current and st == ""
	var pc := PanelContainer.new(); pc.custom_minimum_size = Vector2(176, 176)
	var s := StyleBoxFlat.new()   # papel pregado no papelão: plano (só o TROCAR é botão)
	s.bg_color = Color("f6e6c4") if st != "perdido" else Color("b9a88a")
	s.set_corner_radius_all(4); s.set_border_width_all(3)
	s.border_color = UiTheme.B_OK if st == "feito" else (UiTheme.YELLOW if agora else Color("8a6a44"))
	s.shadow_color = Color(0, 0, 0, 0.5); s.shadow_size = 4; s.set_content_margin_all(7)
	pc.add_theme_stylebox_override("panel", s)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 3); v.alignment = BoxContainer.ALIGNMENT_CENTER; pc.add_child(v)
	var h := HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h)
	h.add_child(rosto(pid, 34))
	var hv := VBoxContainer.new(); hv.add_theme_constant_override("separation", -2); h.add_child(hv)
	hv.add_child(tit(String(GS.NAMES[pid]), 15, UiTheme.TINTA, 0))
	hv.add_child(tit(MT.HORA[pid], 12, Color("a82c1a"), 0))
	var ic := img(icone(String(b.get("ic", ""))), 48); ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(ic)
	if st == "perdido": ic.modulate = Color(1, 1, 1, 0.4)
	v.add_child(txt(String(b.get("t", "Folga")), 13, UiTheme.TINTA, 158))
	match st:
		"feito": v.add_child(tit("FEITO!", 18, Color("2f7a22"), 0))
		"perdido": v.add_child(tit("FICOU PRA TRÁS", 13, Color("7a2a1c"), 0))
		_:
			if MT.pode_trocar(pid):
				var t := Button.new(); t.text = "TROCAR"; UiTheme.relevo(t, UiTheme.B_PADRAO, 10, 3, 10, 7, 7); t.add_theme_font_size_override("font_size", 13)
				t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(t)
				t.pressed.connect(func(): Sfx.play("carta", -4); MT.troca(pid); M.refresh_objective(); refaz.call())
	return pc

## Trilho de prêmios: 1, 2 e 3 bicos (o terceiro mostra a melhoria que vem).
static func _premios() -> Control:
	var pc := PanelContainer.new(); pc.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.BG, Color("5a4a3a"), 1, 8, 0.95))
	var h := HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation", 8); pc.add_child(h)
	var n := MT.feitos(); var m := MT.proxima()
	for i in 3:
		var ok: bool = i < n
		h.add_child(tit("%d" % (i + 1), 18, Color("8ee07f") if ok else UiTheme.CREAM))
		h.add_child(img(icone("lata"), 24))
		h.add_child(tit("+" + GS.brl(MT.PAGA[i]), 13, Color("8ee07f") if ok else UiTheme.CREAM))
		if i < 2: h.add_child(tit("›", 18, UiTheme.YELLOW))
	if not m.is_empty():
		h.add_child(tit("+", 18, UiTheme.YELLOW))
		h.add_child(img(icone("presente"), 26))
		h.add_child(tit(String(m[1]), 14, UiTheme.YELLOW))
	return pc

# ------------------------------------------------------------------ CARTÕES DE COMEMORAÇÃO
static func _cartao(M, faixa: String, cor: Color, titulo: String, figura: Control, corpo: Array, pe: String) -> void:
	var root := _fundo(M)
	var cc := CenterContainer.new(); cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); cc.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(cc)
	var raios := _Raios.new(); root.add_child(raios); root.move_child(raios, 1)
	var pc := PanelContainer.new(); pc.add_theme_stylebox_override("panel", UiTheme.tex("panel_gold", 12, 18, 12, 18, 14)); cc.add_child(pc)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); pc.add_child(v)
	v.add_child(tit(faixa, 14, cor))
	v.add_child(tit(titulo, 26, UiTheme.YELLOW, 6))
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h)
	h.add_child(figura)
	var cv := VBoxContainer.new(); cv.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(cv)
	for c in corpo: cv.add_child(c)
	if pe != "": v.add_child(txt(pe, 12, Color(UiTheme.CREAM, 0.75), 380))
	var b := Button.new(); b.text = "BORA!"; b.custom_minimum_size = Vector2(150, 38); b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UiTheme.relevo(b, UiTheme.B_OK); v.add_child(b)
	_entra(M, pc)
	var fim := [false]
	b.pressed.connect(func(): Sfx.play("clique", -8); fim[0] = true)
	if M.demo: await M.get_tree().create_timer(3.0).timeout; fim[0] = true
	while not fim[0]:
		if Input.is_action_just_pressed("ui_accept"): break
		await M.get_tree().process_frame
	root.queue_free()

static func nivel(M, pid: String, lv: int) -> void:
	var a := VT.do_nivel(pid, lv); var nx := VT.do_nivel(pid, lv + 1)
	var corpo := []
	if not a.is_empty():
		corpo = [tit("LIBEROU", 13, Color("8ee07f")), tit(String(a[0]), 20, UiTheme.CREAM, 5), txt(String(a[1]).substr(0, 1).to_upper() + String(a[1]).substr(1), 15, UiTheme.CREAM, 270)]
	var pe := "" if nx.is_empty() else "Próximo, nível %d: %s (%s)" % [lv + 1, nx[0], nx[1]]
	await _cartao(M, "%s • NÍVEL %d" % [String(GS.NAMES[pid]).to_upper(), lv], UiTheme.CREAM, String(GS.TITLES[pid][clampi(lv - 1, 0, 9)]), rosto(pid, 104), corpo, pe)

static func melhoria(M, m: Array) -> void:
	var q := String(m[2])
	var t: Texture2D = load("res://assets/props/bar_%s.png" % m[0])
	await _cartao(M, "OS TRÊS CUMPRIRAM! O BAR GANHOU:", Color("8ee07f"), String(m[1]), img(t, 128),
		[rosto(q, 48), txt(String(m[3]), 14, UiTheme.CREAM, 290)], "Cada melhoria traz +R$ 3 de freguês novo por noite. Agora são %d de %d." % [MT.n_melhorias(), MT.MELHORIAS.size()])

## Raios de luz girando atrás do cartão.
class _Raios extends Control:
	var t := 0.0
	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(d: float) -> void: t += d; queue_redraw()
	func _draw() -> void:
		var c := size / 2
		for i in 12:
			var a := t * 0.25 + i * TAU / 12.0
			draw_colored_polygon(PackedVector2Array([c, c + Vector2.from_angle(a) * size.x, c + Vector2.from_angle(a + 0.22) * size.x]), Color(1, 0.85, 0.35, 0.10))

# ------------------------------------------------------------------ BALÃO DO OBJETIVO NO MAPA
## Balão com o desenho do que fazer, em cima de quem procurar. Fora da tela, encosta na beirada e aponta.
class Balao extends Node2D:
	var tex: Texture2D
	var ponta := Vector2.DOWN      # pra onde aponta
	func _draw() -> void:
		var c := Vector2.ZERO
		var p := PackedVector2Array([c + ponta.rotated(PI / 2) * 7 + ponta * 13, c + ponta.rotated(-PI / 2) * 7 + ponta * 13, c + ponta * 27])
		draw_colored_polygon(PackedVector2Array([p[0] + Vector2(0, 2), p[1] + Vector2(0, 2), p[2] + Vector2(0, 3)]), Color("2a1608"))
		draw_circle(c + Vector2(0, 1.5), 21, Color("2a1608")); draw_circle(c, 18.5, UiTheme.YELLOW); draw_circle(c, 16, Color("fff6e0"))
		draw_colored_polygon(p, UiTheme.YELLOW)
		if tex: draw_texture_rect(tex, Rect2(-13, -13, 26, 26), false)
		else:
			var f := UiTheme.title_font()
			draw_string(f, Vector2(-4, 9), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("c8402e"))
