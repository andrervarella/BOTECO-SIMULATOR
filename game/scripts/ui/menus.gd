extends Control
## Título, pausa (missão, habilidades, inventário, caderneta, opções) e tela final.

var main
var layer: Control

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _clear() -> void:
	if layer:
		layer.queue_free()
	layer = null

func _dim(alpha := 0.75) -> Control:
	_clear()
	layer = Control.new()
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(layer)
	var bg := ColorRect.new(); bg.color = Color(0.08, 0.06, 0.05, alpha)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	return layer

func _btn(parent: Node, text: String, cb: Callable, w := 200, disabled := false) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(w, 34)
	b.disabled = disabled
	b.pressed.connect(func(): Sfx.play("clique", -8); cb.call())
	parent.add_child(b)
	return b

# ------------------------------------------------------------ TÍTULO
func open_title() -> void:
	var L := _dim(0.0)
	var bg := TextureRect.new()
	bg.texture = load("res://assets/props/fachada_bar.png")
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.modulate = Color(0.55, 0.45, 0.5)
	L.add_child(bg)
	var shade := ColorRect.new(); shade.color = Color(0.1, 0.06, 0.08, 0.45); shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	L.add_child(shade)
	var cc := CenterContainer.new(); cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	L.add_child(cc)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	cc.add_child(v)
	var t1 := UiTheme.label("BOTECO", 44, UiTheme.YELLOW, 8)
	t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var t2 := UiTheme.label("SIMULATOR", 26, UiTheme.RED.lightened(0.2), 7)
	t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var t3 := UiTheme.label("Só mais uma e eu vou embora!", 13, UiTheme.CREAM, 4)
	t3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t1); v.add_child(t2); v.add_child(t3)
	var sp := Control.new(); sp.custom_minimum_size = Vector2(0, 10); v.add_child(sp)
	var cont := _btn(v, "Continuar", func(): _clear(); main.continue_game(), 220, not GS.has_save())
	_btn(v, "Novo jogo", _new_game_pressed, 220)
	_btn(v, "Créditos", open_credits, 220)
	var tag := UiTheme.label("VERSÃO DE TESTE • protótipo vertical slice", 10, Color(UiTheme.CREAM, 0.7), 3)
	L.add_child(tag)
	tag.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 8)
	await get_tree().process_frame
	(cont if not cont.disabled else v.get_child(5)).grab_focus()
	Sfx.music("bar")

func _new_game_pressed() -> void:
	if GS.has_save():
		_confirm("Começar do zero? O jogo salvo será apagado.", func(): GS.delete_save(); _clear(); main.new_game())
	else:
		_clear(); main.new_game()

func _confirm(text: String, yes: Callable) -> void:
	var cc := CenterContainer.new(); cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(cc)
	var box := PanelContainer.new()
	cc.add_child(box)
	var v := VBoxContainer.new(); box.add_child(v)
	var l := UiTheme.label(text, 13); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(260, 0)
	v.add_child(l)
	var h := HBoxContainer.new(); v.add_child(h)
	_btn(h, "Sim", yes, 120)
	_btn(h, "Não", func(): cc.queue_free(), 120)

func open_credits() -> void:
	var L := _dim(0.92)
	var v := VBoxContainer.new(); v.position = Vector2(30, 20); L.add_child(v)
	for line in [
		["BOTECO SIMULATOR — protótipo", 18, UiTheme.YELLOW],
		["Direção criativa: André Varela", 12, UiTheme.CREAM],
		["Game design, código e integração: Claude (Anthropic) em Godot 4", 12, UiTheme.CREAM],
		["Sprites, cenários, música e efeitos: gerados no PixelLab", 12, UiTheme.CREAM],
		["Vozes dos personagens: desenhadas no ElevenLabs", 12, UiTheme.CREAM],
		["Personagens e falas originais. Semelhanças são inspiração, não cópia.", 11, UiTheme.BLUE],
		["Sem marcas, músicas ou falas de terceiros.", 11, UiTheme.BLUE],
	]:
		var l := UiTheme.label(line[0], line[1], line[2]); v.add_child(l)
	_btn(v, "Voltar", open_title, 160)

# ------------------------------------------------------------ PAUSA
func open_pause(page := "missao") -> void:
	if main.state != "play":
		return
	main.state = "menu"
	main.touch.release_all()
	get_tree().paused = false
	_pause_root(page)

func _pause_root(page := "missao") -> void:
	var L := _dim(0.7)
	var h := HBoxContainer.new(); h.position = Vector2(16, 14); L.add_child(h)
	var v := VBoxContainer.new(); h.add_child(v)
	v.add_child(UiTheme.label("PAUSA", 22, UiTheme.YELLOW, 4))
	var content := PanelContainer.new()
	content.custom_minimum_size = Vector2(380, 300)
	h.add_child(content)
	var show := func(f: Callable):
		for c in content.get_children(): c.queue_free()
		content.add_child(f.call())
	_btn(v, "Voltar ao jogo", close_pause, 170)
	_btn(v, "Missão", func(): show.call(_page_missao), 170)
	_btn(v, "Ficha / Títulos", func(): show.call(_page_hab), 170)
	_btn(v, "Inventário", func(): show.call(_page_inv), 170)
	_btn(v, "Caderneta", func(): show.call(_page_fiado), 170)
	_btn(v, "Opções", func(): show.call(_page_opcoes), 170)
	_btn(v, "Salvar e sair", func(): GS.save_game(); get_tree().reload_current_scene(), 170)
	show.call(_page_hab if page == "hab" else _page_missao)
	v.get_child(1).grab_focus()

var _content: Control
func _show_page(f: Callable) -> void:
	for c in _content.get_children(): c.queue_free()
	_content.add_child(f.call())

func close_pause() -> void:
	_clear()
	main.state = "play"

func _scroll() -> Array:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var v := VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(v)
	return [sc, v]

func _wl(v: Node, text: String, size := 12, col := UiTheme.CREAM) -> void:
	var l := UiTheme.label(text, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(350, 0)
	v.add_child(l)

func _page_missao() -> Control:
	var r := _scroll(); var v: VBoxContainer = r[1]
	_wl(v, "Missão atual", 15, UiTheme.YELLOW)
	_wl(v, main.story.chapter_title())
	_wl(v, "Objetivo: " + main.story.objective(), 12, UiTheme.GREEN)
	_wl(v, " ")
	_wl(v, "Decisões até agora", 14, UiTheme.YELLOW)
	if GS.log_choices.is_empty():
		_wl(v, "Nenhuma ainda.")
	for e in GS.log_choices:
		_wl(v, "• %s: %s" % [e["who"], e["text"]], 11)
	_wl(v, " ")
	_wl(v, "Conquistas: " + (", ".join(GS.achievements) if not GS.achievements.is_empty() else "nenhuma"), 11, UiTheme.BLUE)
	return r[0]

func _page_hab() -> Control:
	var r := _scroll(); var v: VBoxContainer = r[1]
	var fl := GS.fama_level()
	var nxt_f: String = ("faltam %d pra \"%s\"" % [GS.FAMA_LEVELS[fl] - GS.fama, GS.FAMA_TITLES[fl]]) if fl < GS.FAMA_LEVELS.size() else "topo!"
	_wl(v, "FAMA DE MALANDRO (você, jogador): %s" % GS.fama_title(), 15, UiTheme.YELLOW)
	_wl(v, "   %d pontos — %s" % [GS.fama, nxt_f], 10, UiTheme.BLUE)
	_wl(v, "Cada escolha mexe nos aspectos. Aspecto sobe ou cai; o nível geral só sobe.", 10, UiTheme.BLUE)
	for pid in ["adilson", "tonhao", "osvaldo"]:
		var ch: Dictionary = GS.chars[pid]
		var pr := GS.xp_progress(pid)
		_wl(v, "%s — Nível %d: %s" % [GS.NAMES[pid], ch["level"], GS.title(pid)], 14, UiTheme.YELLOW if pid == GS.current else UiTheme.CREAM)
		var nxt: String = GS.TITLES[pid][mini(int(ch["level"]), 9)] if int(ch["level"]) < 10 else "—"
		_wl(v, "   %d/%d XP para \"%s\"" % [pr[0], pr[1], nxt], 10, UiTheme.BLUE)
		for a in GS.ASPECTS[pid]:
			var x: int = int(ch["asp"].get(a, 0))
			var lv := GS.asp_level(x)
			var to_next: String = ("faltam %d" % (GS.ASP_LEVELS[lv] - x)) if lv < GS.ASP_LEVELS.size() else "máximo"
			_wl(v, "   %s %d — %s (%s)" % [GS.ATTR_NAMES[a], lv, GS.asp_title(a, lv), to_next], 11)
			_wl(v, "      muda: " + GS.ASP_EFFECT.get(a, ""), 9, Color(UiTheme.CREAM, 0.6))
	return r[0]

func _page_inv() -> Control:
	var r := _scroll(); var v: VBoxContainer = r[1]
	var ch: Dictionary = GS.c()
	_wl(v, "%s — %s" % [GS.NAMES[GS.current], GS.brl(ch["money"])], 15, UiTheme.YELLOW)
	for it in ch["inv"]:
		_wl(v, "• " + it)
	return r[0]

func _page_fiado() -> Control:
	var r := _scroll(); var v: VBoxContainer = r[1]
	_wl(v, "Caderneta do Bar do Osvaldo", 15, UiTheme.YELLOW)
	for k in GS.fiado:
		if GS.fiado[k] > 0:
			_wl(v, "%s ........ %s" % [k, GS.brl(GS.fiado[k])])
	_wl(v, " ")
	_wl(v, "Só o Seu Osvaldo cobra. O valor muda só com pagamento ou acordo confirmado.", 10, UiTheme.BLUE)
	return r[0]

func _page_opcoes() -> Control:
	var r := _scroll(); var v: VBoxContainer = r[1]
	_wl(v, "Opções", 15, UiTheme.YELLOW)
	var m := CheckButton.new(); m.text = "Música e ambiente"; m.button_pressed = Sfx.music_on
	m.toggled.connect(func(b): Sfx.set_music_on(b)); v.add_child(m)
	var vx := CheckButton.new(); vx.text = "Vozes dos personagens"; vx.button_pressed = Sfx.voices_on
	vx.toggled.connect(func(b): Sfx.voices_on = b); v.add_child(vx)
	_wl(v, "Controles: analógico à esquerda, AÇÃO à direita. Teclado: WASD/setas, E ou Espaço, B = bicicleta, Esc = pausa.", 11)
	_btn(v, "Reiniciar do começo", func(): _confirm("Apagar o progresso e recomeçar?", func(): GS.delete_save(); get_tree().reload_current_scene()), 220)
	return r[0]

# ------------------------------------------------------------ FIM
func open_ending(lines: Array) -> void:
	main.state = "menu"
	var L := _dim(0.88)
	var r := _scroll(); var sc: ScrollContainer = r[0]; var v: VBoxContainer = r[1]
	sc.position = Vector2(24, 12); sc.size = Vector2(L.size.x - 48, L.size.y - 70)
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sc.offset_left = 24; sc.offset_top = 12; sc.offset_right = -24; sc.offset_bottom = -58
	L.add_child(sc)
	_wl(v, "FIM DO PRIMEIRO DIA", 22, UiTheme.YELLOW)
	_wl(v, "EU VIREI: %s" % GS.fama_title().to_upper(), 20, UiTheme.CREAM)
	_wl(v, "(Fama de Malandro: %d pontos. Tira print e manda no grupo.)" % GS.fama, 10, UiTheme.BLUE)
	for l in lines:
		_wl(v, l, 12)
	_wl(v, " ")
	for pid in ["adilson", "tonhao", "osvaldo"]:
		var ch: Dictionary = GS.chars[pid]
		_wl(v, "%s: nível %d — %s (%d XP, %s)" % [GS.NAMES[pid], ch["level"], GS.title(pid), ch["xp"], GS.brl(ch["money"])], 12, UiTheme.GREEN)
		var best := ""; var bx := -1
		for asp in ch["asp"]:
			if int(ch["asp"][asp]) > bx:
				bx = int(ch["asp"][asp]); best = asp
		_wl(v, "   No bairro é conhecido como: \"%s\"" % GS.asp_title(best, GS.asp_level(bx)), 11, UiTheme.YELLOW)
	_wl(v, "Conquistas: " + ", ".join(GS.achievements), 12, UiTheme.BLUE)
	var h := HBoxContainer.new()
	L.add_child(h)
	h.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 10)
	_btn(h, "Continuar explorando", func(): _clear(); main.state = "play"; main.refresh_objective(), 200)
	_btn(h, "Jogar de novo", func(): GS.delete_save(); get_tree().reload_current_scene(), 200)
