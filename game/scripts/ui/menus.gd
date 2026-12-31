extends Control
## Título, pausa (missão, habilidades, inventário, caderneta, opções) e tela final.

var main
var layer: Control

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _unhandled_key_input(ev: InputEvent) -> void:
	if ev.is_pressed() and has_meta("start_abrir"):
		var f: Callable = get_meta("start_abrir"); remove_meta("start_abrir"); f.call()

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
	b.custom_minimum_size = Vector2(w, 36)
	b.disabled = disabled
	# cor pela função: verde avança, vermelho apaga, azul volta/sai, âmbar é o comum
	if text in ["Continuar", "Voltar ao jogo", "Começar a semana", "Sim"] or (text == "Novo jogo" and not GS.has_save()): UiTheme.relevo(b, UiTheme.B_OK)
	elif text in ["Reiniciar do começo", "Não"]: UiTheme.relevo(b, UiTheme.B_PERIGO)
	elif text in ["Voltar", "Salvar e ir pro menu inicial"]: UiTheme.relevo(b, UiTheme.B_MENU)
	b.pressed.connect(func(): Sfx.play("clique", -8); cb.call())
	parent.add_child(b)
	return b

# ------------------------------------------------------------ TÍTULO
func open_title(start := false) -> void:
	var L := _dim(0.0)
	var art := "res://assets/ui/title_keyart.png"
	var bg := TextureRect.new()
	bg.texture = load(art if ResourceLoader.exists(art) else "res://assets/props/fachada_bar.png")
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	L.add_child(bg)
	_fit_title_bg(bg)
	if not get_viewport().size_changed.is_connected(_fit_title_bg.bind(bg)): get_viewport().size_changed.connect(_fit_title_bg.bind(bg))
	# escurece só a lateral direita, onde ficam os botões
	var grad := Gradient.new()
	grad.set_color(0, Color(0.08, 0.05, 0.06, 0.0)); grad.set_color(1, Color(0.08, 0.05, 0.06, 0.78))
	grad.set_offset(0, 0.62)
	var gt := GradientTexture2D.new(); gt.gradient = grad; gt.fill_from = Vector2(0, 0); gt.fill_to = Vector2(1, 0)
	var shade := TextureRect.new(); shade.texture = gt; shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	L.add_child(shade)
	var t3 := UiTheme.label("Só mais uma e eu vou embora!", 12, UiTheme.YELLOW, 4)
	t3.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t3.anchor_left = 1.0; t3.anchor_right = 1.0; t3.anchor_top = 1.0; t3.anchor_bottom = 1.0
	t3.offset_left = -172; t3.offset_right = -6; t3.offset_top = -302 if GS.demo_jogo else -342; t3.offset_bottom = -268 if GS.demo_jogo else -308
	L.add_child(t3)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	v.anchor_left = 1.0; v.anchor_right = 1.0; v.anchor_top = 1.0; v.anchor_bottom = 1.0
	v.offset_left = -164; v.offset_right = -14; v.offset_top = -264 if GS.demo_jogo else -304; v.offset_bottom = -8
	L.add_child(v)
	var cont := _btn(v, "Continuar", func(): _clear(); main.continue_game(), 150, not GS.has_save())
	var novo := _btn(v, "Novo jogo", _new_game_pressed, 150)
	_btn(v, "Opções (som)", open_options_title, 150)
	if not GS.demo_jogo:
		_btn(v, "Causo do Dia" + ("" if Causo.valeu(Causo.dia()) else " !"), func(): Causo.abre(self), 150)
		_btn(v, "Rádio do Boteco", open_radio, 150)
		_btn(v, "Minigames (teste)", open_minis, 150)
	_btn(v, "Créditos", open_credits, 150)
	if Pc.on() and not OS.has_feature("web"): _btn(v, "Sair", func(): get_tree().quit(), 150)
	var tag := UiTheme.label("DEMO" if GS.demo_jogo else "VERSÃO DE TESTE • protótipo", 9, Color(UiTheme.CREAM, 0.75), 3)
	L.add_child(tag)
	tag.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 6)
	Sfx.music("bar")
	if start:
		# tela de START: só a arte e "TOQUE PARA COMEÇAR"; o toque (ou qualquer tecla) abre o menu
		v.visible = false; t3.visible = false; shade.visible = false
		var go := UiTheme.label(Pc.t("TOQUE PARA COMEÇAR"), 18, UiTheme.YELLOW, 4)
		go.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		go.anchor_left = 0.0; go.anchor_right = 1.0; go.anchor_top = 1.0; go.anchor_bottom = 1.0
		go.offset_top = -64; go.offset_bottom = -30
		L.add_child(go)
		var tw := go.create_tween().set_loops()
		tw.tween_property(go, "modulate:a", 0.25, 0.7); tw.tween_property(go, "modulate:a", 1.0, 0.7)
		var abrir := func():
			if not is_instance_valid(go) or not go.visible: return
			go.visible = false; tw.kill()
			v.visible = true; t3.visible = true; shade.visible = true
			Sfx.play("clique")
			await get_tree().process_frame
			(cont if not cont.disabled else novo).grab_focus()
		L.gui_input.connect(func(ev: InputEvent):
			if (ev is InputEventScreenTouch or ev is InputEventMouseButton) and ev.is_pressed(): abrir.call())
		set_meta("start_abrir", abrir)
		return
	await get_tree().process_frame
	(cont if not cont.disabled else novo).grab_focus()

## Arte do título: cobre a tela inteira sem cortar a placa do logo (corta mais embaixo que em cima).
func _fit_title_bg(bg: TextureRect) -> void:
	if not is_instance_valid(bg) or bg.texture == null:
		return
	var vs: Vector2 = bg.get_viewport_rect().size
	var ts: Vector2 = bg.texture.get_size()
	var k: float = max(vs.x / ts.x, vs.y / ts.y)
	var sz := ts * k
	bg.size = sz
	bg.position = Vector2((vs.x - sz.x) * 0.5, (vs.y - sz.y) * 0.3)

const CARA := preload("res://scripts/semana/caramelo.gd")
func _new_game_pressed() -> void:
	if CARA.zerou():
		_confirm("Jogar de novo com o seu título (%s) e as conquistas, ou começar do zero?%s" % [GS.FAMA_TITLES[GS.nivel_da_fama(int(CARA.meta().get("fama", 0))) - 1], " O jogo salvo será apagado." if GS.has_save() else ""],
			func(): GS.delete_save(); _clear(); main.new_game_plus(), "Com meu título", func(): GS.delete_save(); _clear(); main.new_game(), "Do zero")
		return
	if GS.has_save():
		_confirm("Começar do zero? O jogo salvo será apagado.", func(): GS.delete_save(); _clear(); main.new_game())
	else:
		_clear(); main.new_game()

func _confirm(text: String, yes: Callable, t_sim := "Sim", outro := Callable(), t_outro := "") -> void:
	var cc := CenterContainer.new(); cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(cc)
	var box := PanelContainer.new()
	cc.add_child(box)
	var v := VBoxContainer.new(); box.add_child(v)
	var l := UiTheme.label(text, 13); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(260, 0)
	v.add_child(l)
	var h := HBoxContainer.new(); v.add_child(h)
	_btn(h, t_sim, yes, 120)
	if outro.is_valid(): _btn(h, t_outro, outro, 120)
	_btn(h, "Não" if not outro.is_valid() else "Voltar", func(): cc.queue_free(), 120)

func open_credits() -> void:
	var L := _dim(0.97)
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

# ------------------------------------------------------------ MINIGAMES SOLTOS (só na versão de teste)
## Joga qualquer minigame direto do menu. Não mexe no jogo salvo: nada aqui grava.
const MG := "res://scripts/minigames/%s.gd"
func _minis() -> Array:
	return [
		["Espetinho: rouba com o Fiado", func(): return load(MG % "espetinho").new()],
		["Espetinho: bico na brasa", func(): return load(MG % "brasa").new(8, 3)],
		["Olho na janela (Cotinha)", func(): return load(MG % "janela").new()],
		["Laço do Cícero", func(): return load(MG % "laco").new()],
		["Passinho do Rubão", func(): return load(MG % "passinho").new("adilson")],
		["Vassourada no Naldo", func(): return load(MG % "vassourada").new()],
		["Cerveja na cabeça", func(): return load(MG % "equilibra").new()],
		["Balcão do Osvaldo", func(): return load(MG % "balcao").new(3, 6)],
		["Truco", func(): return load(MG % "truco").new(6, false, "a saideira")],
		["Sinuca", func(): return load(MG % "sinuca").new("Nelsinho Caô", 0.45, 3, "a saideira")],
		["Conserto do Del Rey", func(): return load(MG % "conserto").new("Abrir o distribuidor do Del Rey", 3, 3)],
		["Pênalti", func(): return load(MG % "penalti").new(3)],
		["Goleiro Genivaldo", func(): return load(MG % "goleiro").new()],
		["Baile", func(): return load(MG % "danca").new("adilson", 3, "naldo")],
		["Fuga do Brutão", func(): return load(MG % "fuga").new()],
		["Vira paisagem (pensão)", func(): return load(MG % "pensao").new()],
		["Apartar briga", func(): return load(MG % "apartar").new("genivaldo", "nelsinho", 3)],
		["Caminho de casa", func(): return load(MG % "caminho_casa").new("osvaldo")],
		["Fuga do carnê (Expedito)", func(): return load(MG % "cobrador").new()],
		["Grau com a marmita", func(): return load(MG % "grau").new()],
		["Bandeja do samba", func(): return load(MG % "bandeja").new()],
		["Chorar a carta", func(): return load(MG % "chorar").new()],
		["Pneu na ladeira", func(): return load(MG % "pneu").new()],
		["Massa na parede (Vardeci)", func(): return load(MG % "massa").new()],
		["Bancada do Beto (celular)", func(): return load(MG % "bancada").new(3)],
		["Dobro ou nada (moeda)", func(): return load(MG % "moeda").new(5.0)],
		["Lupa no Tico", func(): return load(MG % "lupa").new(["aspirador", "colchao", "caderneta", "correntao", "som", "pizza", "cachorro"][randi() % 7], 120.0)],
		["Desculpa do Tonhão", func(): return load(MG % "desculpa").new("beto", 3)],
		["Assentar tijolo", func(): return load(MG % "tijolo").new("Assentar tijolo no prumo", 1)],
		["Bingo do Padre", func(): return load(MG % "bingo").new()],
		["Búzios", func(): return load(MG % "buzios").new()],
	]

func open_minis() -> void:
	var L := _dim(0.92)
	var r := _scroll(); var sc: ScrollContainer = r[0]; var v: VBoxContainer = r[1]
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sc.offset_left = 24; sc.offset_top = 12; sc.offset_right = -24; sc.offset_bottom = -12
	L.add_child(sc)
	_wl(v, "MINIGAMES", 20, UiTheme.YELLOW)
	_wl(v, "Escolha um e jogue direto. Seu jogo salvo não muda.", 14)
	if not Sfx._extra_ok:   # no celular as músicas e vozes chegam depois do jogo abrir
		var av := UiTheme.label("Baixando músicas e vozes... espere um pouquinho pra jogar com som completo.", 15, UiTheme.ORANGE, 3)
		av.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(av)
		var tm := Timer.new(); tm.wait_time = 0.5; tm.autostart = true; av.add_child(tm)
		tm.timeout.connect(func(): if Sfx._extra_ok: av.text = "Som completo. Pode jogar!"; av.add_theme_color_override("font_color", UiTheme.GREEN); tm.stop())
	var g := GridContainer.new(); g.columns = 2
	g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 8)
	v.add_child(g)
	for m in _minis():
		var cria: Callable = m[1]
		_btn(g, m[0], func(): _joga_mini(cria), 280)
	_btn(v, "Voltar", open_title, 160)

func _joga_mini(cria: Callable) -> void:
	_clear()
	GS.new_game()   # só na memória: o jogo salvo continua no aparelho
	await main.run_minigame(cria.call())
	main.touch.hide(); main.hud.hide(); main.state = "title"
	Sfx.music("bar")
	open_minis()

# ------------------------------------------------------------ PAUSA
func open_pause(page := "missao") -> void:
	if main.state != "play":
		return
	main.state = "menu"
	main.touch.release_all()
	get_tree().paused = false
	_pause_root(page)

func _pause_root(page := "missao") -> void:
	var L := _dim(0.97)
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
	_btn(v, "Álbum de Causos", func(): show.call(_page_album), 170)
	_btn(v, "Opções", func(): show.call(_page_opcoes), 170)
	_btn(v, "Salvar e ir pro menu inicial", func(): GS.save_game(); main.volta_titulo(), 170)
	show.call(_page_hab if page == "hab" else (_page_inv if page == "inv" else _page_missao))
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
	if size < 17: size += 2   # menus com letra maior (23/12)
	var l := UiTheme.label(text, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(350, 0)
	v.add_child(l)

## Álbum de Causos: cada desfecho visto é uma figurinha. Os que faltam aparecem como "???".
func _page_album() -> Control:
	var r := _scroll(); var v: VBoxContainer = r[1]
	var vistos: Array = Album.vistos()
	_wl(v, "ÁLBUM DE CAUSOS  •  %d de %d" % [vistos.size(), Album.total()], 15, UiTheme.YELLOW)
	_wl(v, "Cada escolha tem dois desfechos. Joga de novo e escolhe diferente pra completar.", 11, UiTheme.BLUE)
	var g := GridContainer.new(); g.columns = 2
	g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 4)
	v.add_child(g)
	for t in Album.TITULOS:
		var visto: bool = t in vistos
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiTheme.tex("panel_gold" if visto else "panel", 8, 6, 4, 6, 4))
		var l := UiTheme.label(t if visto else "???", 10, UiTheme.CREAM if visto else Color(UiTheme.CREAM, 0.35))
		l.custom_minimum_size = Vector2(168, 0); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_child(l); g.add_child(card)
	return r[0]

func _page_missao() -> Control:
	var r := _scroll(); var v: VBoxContainer = r[1]
	_wl(v, "Missão atual", 15, UiTheme.YELLOW)
	_wl(v, main.story.chapter_title())
	var mi: Dictionary = Mutirao.missao(main)
	_wl(v, "AGORA: %s  %s" % [mi["t"], mi["premio"]], 14, UiTheme.GREEN)
	if GS.step == "semana": _wl(v, main.story.objective(), 12)
	if Mutirao.ativo():
		for p in Mutirao.ORDEM:
			if not Mutirao.bico(p).is_empty(): _wl(v, "Mutirão, %s: %s %s" % [GS.NAMES[p], Mutirao.bico(p)["t"], {"feito": "(feito)", "perdido": "(ficou pra trás)"}.get(Mutirao.estado(p), "")], 12, UiTheme.YELLOW)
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
	Lugar.carrega()
	v.add_child(Lugar.faixa_ficha())
	var fl := GS.fama_level()
	var nxt_f: String = ("faltam %d pra \"%s\"" % [GS.FAMA_LEVELS[fl] - GS.fama, GS.FAMA_TITLES[fl]]) if fl < GS.FAMA_LEVELS.size() else "topo!"
	_wl(v, "FAMA DE MALANDRO (você, jogador): %s" % GS.fama_title(), 15, UiTheme.YELLOW)
	_wl(v, "   %d pontos — %s" % [GS.fama, nxt_f], 10, UiTheme.BLUE)
	if GS.flags.has("amizade"):
		var sem = main.story.semana
		_wl(v, "AMIZADE ADILSON & TONHÃO: %s (%d/100)" % [sem.amizade_titulo(), sem.amizade()], 13, UiTheme.ORANGE)
		_wl(v, "REI DA FOFOCA: %s (%d pontos, %d fofocas guardadas)" % [sem.fofoca_titulo_de(sem.fofoca_pts()), sem.fofoca_pts(), GS.f("fofocas", []).size()], 13, UiTheme.PURPLE)
	_wl(v, "Cada escolha mexe nos aspectos. Aspecto sobe ou cai; o nível geral só sobe.", 10, UiTheme.BLUE)
	for pid in ["adilson", "tonhao", "osvaldo"]:
		var ch: Dictionary = GS.chars[pid]
		var pr := GS.xp_progress(pid)
		_wl(v, "%s — Nível %d: %s" % [GS.NAMES[pid], ch["level"], GS.title(pid)], 14, UiTheme.YELLOW if pid == GS.current else UiTheme.CREAM)
		var nxt: String = GS.TITLES[pid][mini(int(ch["level"]), 9)] if int(ch["level"]) < 10 else "—"
		_wl(v, "   %d/%d XP para \"%s\"" % [pr[0], pr[1], nxt], 10, UiTheme.BLUE)
		for lv in range(2, int(ch["level"]) + 2):
			var vt: Array = Vantagens.do_nivel(pid, lv)
			if vt.is_empty(): continue
			var tem: bool = lv <= int(ch["level"])
			_wl(v, "   %s %s: %s" % ["LIBEROU" if tem else "PRÓXIMO (nível %d)" % lv, vt[0], vt[1]], 12, UiTheme.GREEN if tem else Color(UiTheme.CREAM, 0.7))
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
	_wl(v, "Bugigangas: até %d no corpo. Toda ajuda, toda atrapalha." % Itens.VAGAS, 11, UiTheme.BLUE)
	var av := UiTheme.label("", 14, UiTheme.ORANGE)
	for it in ch["inv"]:
		if not Itens.I.has(it): continue
		var d: Dictionary = Itens.I[it]; var on := Itens.tem(GS.current, it)
		var pc := PanelContainer.new(); pc.add_theme_stylebox_override("panel", UiTheme.tex("panel_gold" if on else "panel", 8, 6, 5, 6, 6)); v.add_child(pc)
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); pc.add_child(h)
		var ic := TextureRect.new(); ic.texture = Itens.icone(it); ic.custom_minimum_size = Vector2(46, 46); ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(ic)
		var tx := VBoxContainer.new(); tx.size_flags_horizontal = Control.SIZE_EXPAND_FILL; tx.add_theme_constant_override("separation", 0); h.add_child(tx)
		for q in [[it, 15, UiTheme.YELLOW], ["+ " + String(d["bom"]), 13, UiTheme.GREEN], ["- " + String(d["ruim"]), 13, UiTheme.RED.lightened(0.25)]]:
			var l := UiTheme.label(q[0], q[1], q[2]); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(200, 0); tx.add_child(l)
		var b := _btn(h, "Tirar" if on else "Usar", func():
			var e := Itens.alterna(GS.current, it)
			if e != "": av.text = e; Sfx.play("fracasso", -10)
			else: _pause_root("inv"), 74)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.add_child(av)
	var resto: Array = (ch["inv"] as Array).filter(func(x) -> bool: return not Itens.I.has(x))
	if not resto.is_empty(): _wl(v, "Nos bolsos: " + ", ".join(resto) + ".", 12)
	_wl(v, "DONOS DO PEDAÇO: %d de 4" % Chefes.quantos(), 15, UiTheme.YELLOW)
	for k in Chefes.C: _wl(v, "%s  %s. Ponto fraco: %s" % ["OK" if Chefes.venceu(k) else "•", String(Chefes.C[k]["n"]).capitalize() if GS.f("dono_visto_" + k, false) else "???", Chefes.C[k]["fr"] if Chefes.sabe(k) else "ninguém sabe"], 12, UiTheme.GREEN if Chefes.venceu(k) else UiTheme.CREAM)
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
	_wl(v, "Volume", 13, UiTheme.YELLOW)
	for canal in Sfx.CANAIS:
		var row := HBoxContainer.new()
		var lb := UiTheme.label(Sfx.CANAIS[canal], 12); lb.custom_minimum_size = Vector2(140, 0); row.add_child(lb)
		var sl := HSlider.new(); sl.min_value = 0; sl.max_value = 100; sl.step = 5
		sl.value = Sfx.volumes[canal] * 100.0; sl.custom_minimum_size = Vector2(170, 28)
		var pct := UiTheme.label("%d%%" % int(sl.value), 12, UiTheme.YELLOW); pct.custom_minimum_size = Vector2(44, 0)
		sl.value_changed.connect(func(x): Sfx.set_volume(canal, x / 100.0); pct.text = "%d%%" % int(x); if canal == "Efeitos": Sfx.play("clique", -4))
		row.add_child(sl); row.add_child(pct)
		v.add_child(row)
	var m := CheckButton.new(); m.text = "Música e ambiente"; m.button_pressed = Sfx.music_on
	m.toggled.connect(func(b): Sfx.set_music_on(b)); v.add_child(m)
	var vx := CheckButton.new(); vx.text = "Vozes dos personagens"; vx.button_pressed = Sfx.voices_on
	vx.toggled.connect(func(b): Sfx.voices_on = b); v.add_child(vx)
	_radio_list(v)
	_wl(v, "Controles: WASD ou setas andam, E ou ESPAÇO fala, B bicicleta, ESC menu, F11 tela cheia." if Pc.on() else "Controles: analógico à esquerda, AÇÃO à direita. Teclado: WASD/setas, E ou Espaço, B = bicicleta, Esc = pausa.", 11)
	_btn(v, "Reiniciar do começo", func(): _confirm("Apagar o progresso e recomeçar?", func(): GS.delete_save(); main.volta_titulo()), 220)
	return r[0]

## Rádio do Boteco: lista de músicas; a escolhida toca no jogo todo até voltar pro automático.
func _radio_list(v: Node) -> void:
	_wl(v, " ")
	_wl(v, "Rádio do Boteco: escolha a música", 15, UiTheme.YELLOW)
	var group := ButtonGroup.new()
	for item in Sfx.RADIO:
		var id: String = item[0]
		var b := CheckBox.new()
		b.text = item[1]
		b.button_group = group
		b.button_pressed = Sfx.radio_pick == id
		b.add_theme_font_size_override("font_size", 13)
		b.toggled.connect(func(on): if on: Sfx.set_radio(id))
		v.add_child(b)

func open_options_title() -> void:
	var L := _dim(0.92)
	var page := _page_opcoes()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.offset_left = 24; page.offset_top = 12; page.offset_right = -24; page.offset_bottom = -12
	L.add_child(page)
	var v: VBoxContainer = page.get_child(0)
	_btn(v, "Voltar", open_title, 160)

func open_radio() -> void:
	var L := _dim(0.9)
	var r := _scroll(); var sc: ScrollContainer = r[0]; var v: VBoxContainer = r[1]
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sc.offset_left = 24; sc.offset_top = 12; sc.offset_right = -24; sc.offset_bottom = -12
	L.add_child(sc)
	_radio_list(v)
	_btn(v, "Voltar", open_title, 160)

# ------------------------------------------------------------ FIM
func open_ending(lines: Array, titulo := "FIM DO PRIMEIRO DIA") -> void:
	_last_ending = [lines, titulo]
	main.state = "menu"
	var L := _dim(0.88)
	var r := _scroll(); var sc: ScrollContainer = r[0]; var v: VBoxContainer = r[1]
	sc.position = Vector2(24, 12); sc.size = Vector2(L.size.x - 48, L.size.y - 70)
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sc.offset_left = 24; sc.offset_top = 12; sc.offset_right = -24; sc.offset_bottom = -58
	L.add_child(sc)
	_wl(v, titulo, 22, UiTheme.YELLOW)
	_wl(v, "EU VIREI: %s" % GS.fama_title().to_upper(), 20, UiTheme.CREAM)
	_wl(v, "(Fama de Malandro: %d pontos. Tira print e manda no grupo.)" % GS.fama, 10, UiTheme.BLUE)
	for l in lines:
		_wl(v, l, 12)
	_wl(v, " ")
	for pid in ["adilson", "tonhao", "osvaldo"]:
		var ch: Dictionary = GS.chars[pid]
		_wl(v, "%s: nível %d — %s (%d XP, %s)" % [GS.NAMES[pid], ch["level"], GS.title(pid), ch["xp"], GS.brl(ch["money"])], 12, UiTheme.GREEN)
		var best := ""; var bx := -1
		for asp in GS.ASPECTS.get(pid, ch["asp"].keys()):
			if int(ch["asp"].get(asp, 0)) > bx:
				bx = int(ch["asp"].get(asp, 0)); best = asp
		_wl(v, "   No bairro é conhecido como: \"%s\"" % GS.asp_title(best, GS.asp_level(bx)), 11, UiTheme.YELLOW)
	_wl(v, "Conquistas: " + ", ".join(GS.achievements), 12, UiTheme.BLUE)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	L.add_child(h)
	if GS.step == "livre":
		_btn(h, "Começar a semana", func(): _clear(); main.story.semana.comecar(), 170)
	_btn(h, "Cartão EU VIREI" if GS.f("final_nome", "") != CARA.FINAL else "Contar pro grupo", func(): open_share(), 150)
	if GS.step == "livre":
		_btn(h, "Explorar", func(): _clear(); main.state = "play"; main.refresh_objective(), 110)
	if GS.step == "fim_semana": _btn(h, "Jogar de novo", func(): GS.delete_save(); _clear(); main.new_game_plus(), 140)
	else: _btn(h, "Jogar de novo", func(): GS.delete_save(); main.volta_titulo(), 140)
	await get_tree().process_frame
	if not is_instance_valid(h): return
	h.reset_size()
	h.position = Vector2((L.size.x - h.size.x) / 2, L.size.y - h.size.y - 10)


# ------------------------------------------------------------ CARTÃO "EU VIREI" (compartilhar)
var _last_ending: Array = []

## Monta o cartão em coordenadas 1080x1350 (fundo do lote 01). Só usa dados reais da partida.
func _share_compose() -> Control:
	var root := Control.new()
	root.theme = UiTheme.make()
	root.size = Vector2(1080, 1350)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := TextureRect.new()
	bg.texture = load("res://assets/ui/share/card_eu_virei_feed.jpg")
	bg.size = Vector2(1080, 1350); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	root.add_child(bg)
	var box := VBoxContainer.new()
	box.position = Vector2(120, 270); box.size = Vector2(840, 690)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	root.add_child(box)
	var mk := func(t: String, fs: int, col: Color) -> void:
		var l := Label.new(); l.text = t
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(840, 0)
		l.add_theme_font_size_override("font_size", fs)
		l.add_theme_color_override("font_color", col)
		l.add_theme_constant_override("outline_size", 10)
		l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		box.add_child(l)
	if GS.f("final_nome", "") == CARA.FINAL:
		mk.call("EU DESCOBRI O", 58, UiTheme.CREAM); mk.call("FINAL SECRETO", 96, UiTheme.YELLOW); mk.call("DO BOTECO SIMULATOR", 58, UiTheme.CREAM)
		var f := TextureRect.new(); var at := AtlasTexture.new(); at.atlas = load("res://assets/chars/fiado.png"); at.region = Rect2(0, 0, 48, 48)
		f.texture = at; f.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		f.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; f.custom_minimum_size = Vector2(840, 250); box.add_child(f)
		mk.call("Não conto qual é. Só digo: respeita o caramelo.", 36, UiTheme.CREAM)
		return root
	mk.call("EU VIREI", 58, UiTheme.CREAM)
	mk.call(GS.fama_title().to_upper(), 92, UiTheme.YELLOW)
	var fin: String = GS.f("final_nome", "")
	if fin != "": mk.call("Final: " + fin, 44, UiTheme.GREEN)
	var sem = main.story.semana
	var linhas: Array = sem.stats_share() if GS.flags.has("dia") else [
		"Adilson: %s" % GS.title("adilson"), "Tonhão: %s" % GS.title("tonhao"), "Seu Osvaldo: %s" % GS.title("osvaldo")]
	for l in linhas: mk.call(l, 36, UiTheme.CREAM)
	if Lugar.visto > 0: mk.call("Lugar no bar: %s (%s de boteco)" % [Lugar.status(), Lugar.tempo()], 36, UiTheme.YELLOW)
	mk.call("BOTECO SIMULATOR", 40, UiTheme.ORANGE)
	return root

func open_share() -> void:
	var L := _dim(0.97)
	var card := _share_compose()
	var sc := minf(L.size.y * 0.92 / 1350.0, 0.3)
	card.scale = Vector2(sc, sc)
	card.position = Vector2(24, (L.size.y - 1350 * sc) / 2)
	L.add_child(card)
	var v := VBoxContainer.new()
	v.position = Vector2(24 + 1080 * sc + 24, L.size.y * 0.22)
	v.add_theme_constant_override("separation", 10)
	L.add_child(v)
	_wl(v, "Seu cartão pra mandar no grupo!", 14, UiTheme.YELLOW)
	_wl(v, "Salve a imagem e compartilhe.", 11)
	_btn(v, "Salvar imagem", func(): _save_share(), 200)
	_btn(v, "Voltar", func(): open_ending(_last_ending[0], _last_ending[1]) if _last_ending.size() == 2 else _clear(), 200)

func _save_share() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1080, 1350)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	vp.add_child(_share_compose())
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	vp.queue_free()
	var buf := img.save_png_to_buffer()
	var nome := "eu-virei-boteco-simulator.png" if GS.f("final_nome", "") != CARA.FINAL else "eu-descobri-o-final-secreto.png"
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(buf, nome, "image/png")
		GS.toast.emit("Imagem baixada! Procure em Downloads.", "level")
		return
	var dir := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	var path := (dir + "/" + nome) if dir != "" else ("user://" + nome)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		path = "user://" + nome
		f = FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_buffer(buf); f.close()
		GS.toast.emit("Imagem salva em: " + path, "level")
	else:
		GS.toast.emit("Não consegui salvar a imagem neste aparelho. Tire um print da tela.", "loss")

# ------------------------------------------------------------------ MANDA NO ZAP (cartão da cilada do Zé Maria)
## Cartão 1080x1350 com a cilada: o que o Zé perguntou, o que você respondeu e como acabou.
func _zap_compose(c: Dictionary, me: String, r: String) -> Control:
	var root := Control.new()
	root.theme = UiTheme.make()
	root.size = Vector2(1080, 1350)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := TextureRect.new()
	bg.texture = load("res://assets/ui/cenas/zemaria_cilada.png")
	bg.size = Vector2(1080, 1350); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.modulate = Color(0.45, 0.4, 0.38)
	root.add_child(bg)
	var caiu := r == "cair"
	var box := VBoxContainer.new()
	box.position = Vector2(60, 60); box.size = Vector2(960, 1230)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 22)
	root.add_child(box)
	var mk := func(t: String, fs: int, col: Color) -> void:
		var l := Label.new(); l.text = t
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(960, 0)
		l.add_theme_font_size_override("font_size", fs)
		l.add_theme_color_override("font_color", col)
		l.add_theme_constant_override("outline_size", 14)
		l.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02, 0.95))
		box.add_child(l)
	mk.call("CAÍ NA DO ZÉ MARIA!" if caiu else "QUEBREI O ZÉ MARIA!", 92, UiTheme.RED if caiu else UiTheme.GREEN)
	var pr := TextureRect.new()
	pr.texture = load("res://assets/portraits/zemaria.png")
	pr.custom_minimum_size = Vector2(300, 300); pr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(pr)
	mk.call("ZÉ MARIA: \"%s\"" % c["s"], 46, UiTheme.CREAM)
	mk.call("%s: \"%s\"" % [GS.NAMES.get(me, me).to_upper(), c[r]], 46, UiTheme.YELLOW)
	if caiu: mk.call("ZÉ MARIA: \"%s\"" % c["p"], 50, UiTheme.ORANGE)
	else: mk.call("O bar inteiro aplaudiu. O Zé ficou sem resposta.", 44, UiTheme.GREEN)
	mk.call("E você, ia cair?", 44, UiTheme.CREAM)
	var lg := TextureRect.new()
	lg.texture = load("res://assets/ui/logo.png")
	lg.custom_minimum_size = Vector2(420, 170); lg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lg.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(lg)
	return root

func manda_zap(c: Dictionary, me: String, r: String) -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1080, 1350)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	vp.add_child(_zap_compose(c, me, r))
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	vp.queue_free()
	var buf := img.save_jpg_to_buffer(0.88)
	var nome := "cilada-ze-maria.jpg"
	if OS.has_feature("web"):
		var pode: bool = JavaScriptBridge.eval("!!(navigator.canShare && navigator.share)", true)
		if pode:
			var b64 := Marshalls.raw_to_base64(buf)
			JavaScriptBridge.eval("""(function(b){try{var s=atob(b);var u=new Uint8Array(s.length);for(var i=0;i<s.length;i++)u[i]=s.charCodeAt(i);
var f=new File([u],'%s',{type:'image/jpeg'});var d={files:[f],text:'Olha a cilada do Zé Maria! Boteco Simulator'};
if(navigator.canShare(d)){navigator.share(d).catch(function(){});}else{throw 0;}}catch(e){var a=document.createElement('a');a.href='data:image/jpeg;base64,'+b;a.download='%s';a.click();}})('%s')""" % [nome, nome, b64], true)
			GS.toast.emit("Escolha o WhatsApp e manda pro grupo!", "level")
			return
		JavaScriptBridge.download_buffer(buf, nome, "image/jpeg")
		GS.toast.emit("Imagem baixada! Manda no grupo do zap.", "level")
		return
	var dir := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	var path := (dir + "/" + nome) if dir != "" else ("user://" + nome)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		path = "user://" + nome
		f = FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_buffer(buf); f.close()
		GS.toast.emit("Imagem salva em Imagens. Manda no grupo do zap!", "level")
	else:
		GS.toast.emit("Não consegui salvar a imagem neste aparelho. Tire um print da tela.", "loss")


# ------------------------------------------------------------------ FIM DA DEMO: que figura do bairro é você?
const Demo := preload("res://scripts/demo.gd")

func _demo_txt(p: Control, t: String, r: Rect2, fs: int, col: Color, out := 6) -> Label:
	var l := UiTheme.label(t, fs, col, out)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.position = r.position; l.size = r.size; l.add_theme_font_size_override("font_size", fs)
	p.add_child(l); return l

func _demo_img(p: Control, path: String, r: Rect2, mode := TextureRect.STRETCH_KEEP_ASPECT_CENTERED, nitido := true) -> TextureRect:
	var t := TextureRect.new(); t.texture = load(path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = mode
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if nitido else CanvasItem.TEXTURE_FILTER_LINEAR
	t.position = r.position; t.size = r.size; t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(t); return t

func open_demo_fim() -> void:
	main.state = "menu"; main.hud.hide(); main.touch.hide()
	Sfx.music("bar")
	# primeiro a pergunta, depois a resposta
	var perg := _dim(0.97)
	var pl := _demo_txt(perg, "E você? Que figura do bairro é você?", Rect2(0, 0, 10, 10), 30, UiTheme.YELLOW, 8)
	pl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Sfx.say("narrador", "dj_quem")
	await get_tree().create_timer(3.2).timeout
	var f: String = Demo.figura(); var d: Array = Demo.FIGURAS[f]
	var L := _dim(0.0)
	var W: float = L.size.x if L.size.x > 10 else L.get_viewport_rect().size.x
	var H: float = L.size.y if L.size.y > 10 else L.get_viewport_rect().size.y
	_demo_img(L, "res://assets/ui/title_keyart.png", Rect2(0, 0, W, H), TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	var esc := ColorRect.new(); esc.color = Color(0.07, 0.04, 0.03, 0.86); esc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); esc.mouse_filter = Control.MOUSE_FILTER_IGNORE; L.add_child(esc)
	var ph := H - 78.0; var pw := minf(ph * 0.92, W * 0.36)
	var q := PanelContainer.new(); q.add_theme_stylebox_override("panel", UiTheme.box(Color("a8322a"), UiTheme.YELLOW, 4, 10, 1.0)); q.position = Vector2(18, 14); q.size = Vector2(pw, ph); L.add_child(q)
	var rt := _demo_img(L, "res://assets/portraits/%s.png" % f, Rect2(22, 18, pw - 8, ph - 8), TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	rt.clip_contents = true
	var x := pw + 34.0; var lw := W - x - 16.0
	_demo_txt(L, "NO MEU GRUPO, EU SOU", Rect2(x, 12, lw, 22), 17, UiTheme.CREAM)
	_demo_txt(L, d[0], Rect2(x, 32, lw, 56), 44 if String(d[0]).length() < 13 else 36, UiTheme.YELLOW, 9)
	_demo_txt(L, "\"%s\"" % d[1], Rect2(x, 90, lw, 26), 19, UiTheme.ORANGE)
	_demo_txt(L, d[2], Rect2(x, 116, lw, 46), 17, UiTheme.CREAM)
	var nm: Array = Demo.numeros()
	for i in nm.size(): _demo_txt(L, nm[i], Rect2(x + (i % 2) * lw / 2.0, 168 + (i / 2) * 26, lw / 2.0, 24), 15, UiTheme.GREEN)
	var av := _demo_txt(L, "O bar fecha no domingo? A história continua: siga @_avgames no Instagram", Rect2(x, 222, lw, 40), 15, Color.WHITE)
	var b1 := _btn(L, "MANDAR PRO GRUPO", func(): Demo.marca("compartilhou"); manda_demo(av), 240); b1.position = Vector2(x + (lw - 240 - 170) / 2.0, H - 54)
	var b2 := _btn(L, "Jogar de novo", func(): Demo.marca("de-novo"); GS.delete_save(); _clear(); main.new_game(), 160); b2.position = Vector2(x + (lw - 240 - 170) / 2.0 + 250, H - 54)
	_demo_txt(L, "Tire um print e marque quem é o Tonhão", Rect2(18, H - 58, pw, 44), 14, UiTheme.CREAM)
	rt.pivot_offset = rt.size / 2.0; rt.scale = Vector2(0.6, 0.6)
	var tw := rt.create_tween(); tw.tween_property(rt, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK)
	Sfx.play("vitoria", -4)

## Cartão 1080x1350 pra mandar no grupo.
func _demo_cartao() -> Control:
	var f: String = Demo.figura(); var d: Array = Demo.FIGURAS[f]
	var root := Control.new(); root.theme = UiTheme.make(); root.size = Vector2(1080, 1350)
	_demo_img(root, "res://assets/ui/title_keyart.png", Rect2(0, 0, 1080, 1350), TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	var esc := ColorRect.new(); esc.color = Color(0.07, 0.04, 0.03, 0.84); esc.size = Vector2(1080, 1350); root.add_child(esc)
	_demo_txt(root, "NO MEU GRUPO, EU SOU", Rect2(40, 40, 1000, 70), 54, UiTheme.CREAM, 14)
	_demo_txt(root, d[0], Rect2(20, 110, 1040, 150), 128 if String(d[0]).length() < 13 else 108, UiTheme.YELLOW, 24)
	var q := Panel.new(); q.add_theme_stylebox_override("panel", UiTheme.box(Color("a8322a"), UiTheme.YELLOW, 10, 26, 1.0)); q.position = Vector2(240, 290); q.size = Vector2(600, 560); root.add_child(q)
	_demo_img(root, "res://assets/portraits/%s.png" % f, Rect2(262, 306, 556, 532))
	_demo_txt(root, "\"%s\"" % d[1], Rect2(40, 866, 1000, 80), 56, UiTheme.ORANGE, 14)
	_demo_txt(root, d[2], Rect2(70, 946, 940, 110), 42, UiTheme.CREAM, 12)
	var nm: Array = Demo.numeros()
	for i in nm.size(): _demo_txt(root, nm[i], Rect2(40 + (i % 2) * 500, 1066 + (i / 2) * 54, 500, 50), 36, UiTheme.GREEN, 10)
	_demo_txt(root, "E você, é quem?", Rect2(40, 1180, 1000, 70), 58, Color.WHITE, 14)
	_demo_txt(root, "BOTECO SIMULATOR, puro suco do Brasil. Joga de graça no celular.", Rect2(40, 1256, 1000, 70), 32, UiTheme.YELLOW, 10)
	return root

func manda_demo(aviso: Label) -> void:
	var d: Array = Demo.FIGURAS[Demo.figura()]
	var vp := SubViewport.new(); vp.size = Vector2i(1080, 1350); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp); vp.add_child(_demo_cartao())
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image(); vp.queue_free()
	if not OS.has_feature("web"): img.save_jpg("user://demo-cartao.jpg", 0.88); return
	var txt := "No meu grupo eu sou %s. E você, que figura do bairro é? Joga aqui, é de graça e abre no celular: " % String(d[0])
	# 1º compartilhar do celular com imagem e link; 2º só texto e link; 3º copia o convite
	JavaScriptBridge.eval("window.__demo_ok='';(async function(b,t){var link=window.DEMO_LINK||location.href.split('?')[0];try{var s=atob(b),u=new Uint8Array(s.length);for(var i=0;i<s.length;i++)u[i]=s.charCodeAt(i);var f=new File([u],'boteco-simulator.jpg',{type:'image/jpeg'});if(navigator.canShare&&navigator.canShare({files:[f],text:t+link})){await navigator.share({files:[f],text:t+link});window.__demo_ok='foi';return;}}catch(e){if(e&&e.name==='AbortError'){window.__demo_ok='foi';return;}}try{await navigator.share({text:t,url:link});window.__demo_ok='foi';return;}catch(e){if(e&&e.name==='AbortError'){window.__demo_ok='foi';return;}}try{await navigator.clipboard.writeText(t+link);window.__demo_ok='copiou';}catch(e){try{var a=document.createElement('textarea');a.value=t+link;document.body.appendChild(a);a.select();window.__demo_ok=document.execCommand('copy')?'copiou':'nao';a.remove();}catch(z){window.__demo_ok='nao';}}})('%s','%s')" % [Marshalls.raw_to_base64(img.save_jpg_to_buffer(0.86)), txt.replace("'", "")], true)
	for i in 40:
		await get_tree().create_timer(0.25).timeout
		var r := String(JavaScriptBridge.eval("window.__demo_ok", true))
		if r == "copiou": aviso.text = "CONVITE COPIADO! Cole no grupo e mande junto o print desta tela."; return
		if r == "nao": aviso.text = "Tire um print desta tela e mande no grupo com o link do jogo."; return
		if r == "foi": return
