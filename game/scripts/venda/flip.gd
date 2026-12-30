extends Control
## FLIPERAMA DO BOTECO: minigames avulsos com recorde e desafio por link. Quem recebe o desafio joga de graça.
const V := preload("res://scripts/venda/venda.gd")
signal saiu
signal quer_loja

var M
var lista: Array = []      # vem de menus._minis(): [nome, função que cria]
var desafio := {}          # {"mk", "p", "ap", "s"} quando veio de um link
var _pag: Control
var _sort := 0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_STOP; theme = UiTheme.make()
	var bg := TextureRect.new(); bg.texture = load("res://assets/ui/title_keyart.png"); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bg)
	var e := ColorRect.new(); e.color = Color(0.07, 0.04, 0.03, 0.84); e.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); e.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(e)
	Sfx.music("bar")
	if desafio.is_empty(): _lista_tela()
	else: _recebe()

static func chave(cria: Callable) -> String:
	var m: Control = cria.call(); var k := String(m.get_script().resource_path).get_file().get_basename(); m.free(); return k

func _nova(centro := false) -> VBoxContainer:
	if _pag: _pag.queue_free()
	_pag = MarginContainer.new(); _pag.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for l in ["left", "right"]: _pag.add_theme_constant_override("margin_" + l, 18)
	for l in ["top", "bottom"]: _pag.add_theme_constant_override("margin_" + l, 10)
	add_child(_pag); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 7); _pag.add_child(v)
	if centro: v.alignment = BoxContainer.ALIGNMENT_CENTER
	return v
func _l(p: Node, t: String, fs: int, col := UiTheme.CREAM) -> Label:
	var l := UiTheme.label(t, fs, col, 4); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; p.add_child(l); return l
func _b(p: Node, t: String, cor: Color, f: Callable, w := 0) -> Button:
	var b := Button.new(); b.text = t; b.custom_minimum_size = Vector2(w, 40); UiTheme.relevo(b, cor); b.pressed.connect(func(): Sfx.play("clique", -8); f.call()); p.add_child(b); return b

func _lista_tela() -> void:
	var v := _nova(); _l(v, "FLIPERAMA DO BOTECO", 24, UiTheme.YELLOW)
	_l(v, "Bata seu recorde e mande o desafio pro grupo." if V.tem("flip") else "Três são de graça. O resto liga na vendinha do Zizico.", 14)
	var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(sc)
	var g := GridContainer.new(); g.columns = 2; g.size_flags_horizontal = Control.SIZE_EXPAND_FILL; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 8); sc.add_child(g)
	var ab := []; var fe := []
	for m in lista:
		var k := chave(m[1]); var livre: bool = V.tem("flip") or k in V.GRATIS
		(ab if livre else fe).append([m[0], m[1], k, livre])
	ab.sort_custom(func(a, b): return V.PONTUA.has(a[2]) and not V.PONTUA.has(b[2]))
	for m in ab + fe:
		var t: String = m[0]
		if not m[3]: t += "\nna vendinha"
		elif V.PONTUA.has(m[2]): t += "\nrecorde: %d" % V.recorde(m[2]) if V.recorde(m[2]) > 0 else "\nvale desafio"
		else: t += "\nsó na farra"
		var b := _b(g, t, UiTheme.B_PADRAO if m[3] else UiTheme.B_OFF, func(): _joga(m[1], m[2]) if m[3] else quer_loja.emit())
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.add_theme_font_size_override("font_size", 14); b.custom_minimum_size.y = 50
	_b(v, "Voltar", UiTheme.B_MENU, func(): saiu.emit())

func _joga(cria: Callable, k: String, s := -1) -> void:
	_sort = randi() % 100000 if s < 0 else s
	get_parent().visible = false; GS.new_game(); GS.sem_salvar = true
	GS.setf("mgv_" + k, 1)      # todo mundo joga na mesma dificuldade; a explicação aparece só na primeira vez do aparelho
	if not k in V.dados()["viu"]:
		V.dados()["viu"].append(k); V.grava()
		if M.MG_PRIMEIRA.has(k): await M._mg_primeira(k, false)
	seed(_sort); var t0 := Time.get_ticks_msec()
	var r: Dictionary = await M.run_minigame(cria.call())
	r["seg"] = (Time.get_ticks_msec() - t0) / 1000.0
	randomize(); M.touch.hide(); M.hud.hide(); M.state = "title"; get_parent().visible = true; Sfx.music("bar")
	if V.PONTUA.has(k): _placar(cria, k, V.pontos(k, r))
	else: _lista_tela()

func _placar(cria: Callable, k: String, p: int) -> void:
	var antes := V.recorde(k); var novo := V.marca_recorde(k, p); var v := _nova(true)
	if not desafio.is_empty():
		var g: bool = p > int(desafio["p"])
		Sfx.play("vitoria" if g else "fracasso", -4)
		_l(v, "PASSOU!" if g else ("EMPATOU!" if p == int(desafio["p"]) else "NÃO DEU..."), 34, UiTheme.GREEN if g else UiTheme.ORANGE)
		_l(v, "Você fez %d. %s fez %d." % [p, desafio["ap"], desafio["p"]], 20)
	else:
		Sfx.play("vitoria" if novo else "meme_bonk", -4)
		_l(v, "%d PONTOS" % p, 40, UiTheme.YELLOW)
		_l(v, ("NOVO RECORDE! Antes era %d." % antes if antes > 0 else "Primeiro recorde na parede do bar.") if novo else "Seu recorde continua %d." % V.recorde(k), 17, UiTheme.GREEN if novo else UiTheme.CREAM)
	_l(v, V.PONTUA[k] + (". Quem acaba mais rápido ganha mais ponto." if k in V.RAPIDO else ""), 15, UiTheme.CREAM)
	_b(v, "Assinar como: %s  (toque pra trocar)" % V.APELIDOS[int(V.dados()["ap"])], UiTheme.B_CREME, func(): V.dados()["ap"] = (int(V.dados()["ap"]) + 1) % V.APELIDOS.size(); V.grava(); (_pag.get_child(0).get_child(3) as Button).text = "Assinar como: %s  (toque pra trocar)" % V.APELIDOS[int(V.dados()["ap"])])
	var h := HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h)
	var bz := _b(h, "MANDAR O DESAFIO" if desafio.is_empty() or p > int(desafio["p"]) else "MANDAR MESMO ASSIM", UiTheme.B_OK, func(): pass, 200)
	bz.disabled = p <= 0
	bz.pressed.connect(func():
		V.manda_desafio(k, p, _sort)
		for i in 40:
			await get_tree().create_timer(0.25).timeout
			var o := V.resposta()
			if not is_instance_valid(bz): return
			if o == "copiou": bz.text = "CONVITE COPIADO!"; return
			if o == "nao": bz.text = "Tire um print e mande!"; return
			if o == "foi": return)
	_b(h, "De novo", UiTheme.B_PADRAO, func(): _joga(cria, k, _sort if not desafio.is_empty() else -1), 110)
	var h2 := HBoxContainer.new(); h2.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h2)
	if desafio.is_empty():
		_b(h2, "Ver como o amigo recebe (teste)", UiTheme.B_MENU, func(): desafio = V.le_codigo(V.codigo(k, p, _sort)); _recebe(), 260).disabled = p <= 0
		_b(h2, "Voltar", UiTheme.B_MENU, func(): _lista_tela(), 100)
	else:
		_b(h2, "CONHECER O JOGO", UiTheme.B_MENU, func(): desafio = {}; saiu.emit(), 200)

func _recebe() -> void:
	var v := _nova(true); var cria := Callable()
	for m in lista: if chave(m[1]) == desafio["mk"]: cria = m[1]; break
	var t := TextureRect.new(); t.texture = load("res://assets/ui/logo.png"); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.custom_minimum_size = Vector2(0, 110); v.add_child(t)
	_l(v, "%s TE DESAFIOU!" % String(desafio["ap"]).to_upper(), 28, UiTheme.YELLOW)
	_l(v, "Fez %d pontos no %s e disse que você não passa." % [desafio["p"], V.PONTUA[desafio["mk"]]], 18)
	_b(v, "ACEITO! ME DÁ AQUI", UiTheme.B_OK, func(): _joga(cria, desafio["mk"], int(desafio["s"])))
	_b(v, "Hoje não", UiTheme.B_MENU, func(): desafio = {}; saiu.emit())
