extends Node
## Cena principal: mapas, jogador, NPCs, câmera, HUD, diálogos, trocas de protagonista e menus.

const Actor := preload("res://scripts/actor.gd")
const StoryScript := preload("res://scripts/story.gd")
const Menus := preload("res://scripts/ui/menus.gd")
const MO := preload("res://scripts/semana/momentos.gd")
const TR := preload("res://scripts/semana/trilha.gd")

var world: Node2D
var map_id := ""
var map_data := {}
var player: CharacterBody2D
var npcs := {}
var camera: Camera2D
var tint: CanvasModulate
var ui: CanvasLayer
var hud: Control
var dlg: Control
var touch: Control
var overlay: Control      # minigames e cartões
var fader: ColorRect
var prompt: Label
var story
var menus
var state := "title"      # title | play | busy | menu
var near_id := ""
var on_bike := false
var in_car := false
var carrying := ""
var _exit_cool := 0.0
var auto := false            # teste automático (sem toque)
var demo := false            # gravação de trailer: avança falas sozinho, no tempo da voz
var demo_picks: Array = []   # escolhas pré-definidas para a gravação
var demo_walk := Vector2.ZERO
var demo_zoom := 1.0
var demo_cilada := ""
var demo_prefer := ""   # gravação: escolhe a opção com esse id, se existir
var demo_goto: Array = []   # gravação: anda até esses NPCs/lugares e interage
var auto_choice: Callable    # (opts) -> índice

var _root_ui: Control
func _fit_ui() -> void:
	_root_ui.position = Vector2.ZERO
	_root_ui.size = get_viewport().get_visible_rect().size

func _ready() -> void:
	UiTheme.liga_fonte()
	randomize()
	world = Node2D.new(); world.name = "World"; add_child(world)
	tint = CanvasModulate.new(); add_child(tint)
	camera = Camera2D.new(); camera.position_smoothing_enabled = true; camera.position_smoothing_speed = 7.0
	add_child(camera)
	ui = CanvasLayer.new(); ui.layer = 10; add_child(ui)
	var root_ui := Control.new(); root_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_ui.theme = UiTheme.make(); root_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root_ui)
	_root_ui = root_ui
	_fit_ui()
	get_viewport().size_changed.connect(_fit_ui)
	hud = preload("res://scripts/ui/hud.gd").new(); root_ui.add_child(hud)
	touch = preload("res://scripts/ui/touch.gd").new(); root_ui.add_child(touch)
	dlg = preload("res://scripts/ui/dialogue.gd").new(); root_ui.add_child(dlg)
	overlay = Control.new(); overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ui.add_child(overlay)
	prompt = UiTheme.label("", 14, UiTheme.YELLOW, 4)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.custom_minimum_size = Vector2(120, 0)
	world.add_child(prompt)
	fader = ColorRect.new(); fader.color = Color(0, 0, 0, 0); fader.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fader.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ui.add_child(fader)
	menus = Menus.new(); menus.main = self; root_ui.add_child(menus)
	GS.level_up.connect(_level_banner)
	Sfx.onomato.connect(_onomato)
	GS.fama_up.connect(func(t):
		if hud.mudo: _fama_espera = t   # a faixa espera o cartão sair da tela
		else: _banner("FAMA DE MALANDRO SUBIU!", t))
	touch.action_pressed.connect(_on_action)
	touch.aux_pressed.connect(_on_aux)
	hud.pause_pressed.connect(func(): if state == "play": menus.open_pause())
	hud.map_pressed.connect(func():
		if state != "play": return
		if Mutirao.ativo() and not Mutirao.hoje().is_empty(): mostra_mutirao()
		else: open_map())
	hud.ficha_pressed.connect(func(): if state == "play": menus.open_pause("hab"))
	var relogio := Lugar.Relogio.new(); relogio.M = self; add_child(relogio)   # tempo de boteco (Meu Lugar no Bar)
	story = StoryScript.new(); story.M = self
	story.semana = story.SemanaScript.new(); story.semana.M = self; story.semana.S = story
	hud.hide(); touch.hide()
	GS.demo_jogo = OS.has_feature("demo") or "--demo-jogo" in OS.get_cmdline_user_args()
	if OS.has_feature("web") and String(JavaScriptBridge.eval("location.search")).contains("demojogo"): GS.demo_jogo = true
	var demo_cena := ""
	for a in OS.get_cmdline_user_args():
		if a == "--demo": demo = true; GS.demo = true
		if a.begins_with("--cena="): demo_cena = a.split("=")[1]
		if a == "--robo":   # cena de teste rodada pelo robô: escolhe ao acaso, sem esperar toque
			auto = true
			auto_choice = func(o: Array) -> int: return randi() % o.size()
		if a.begins_with("--picks="):
			for x in a.split("=")[1].split(","): demo_picks.append(int(x))
		if a.begins_with("--zoom="):
			demo_zoom = float(a.split("=")[1])
		if a.begins_with("--prefer="): demo_prefer = a.split("=")[1]
		if a.begins_with("--cilada="): demo_cilada = a.split("=")[1]
		if a.begins_with("--goto="):
			demo_goto = Array(a.split("=")[1].split(","))
		if a.begins_with("--walk="):
			var w := a.split("=")[1].split(","); demo_walk = Vector2(float(w[0]), float(w[1]))
	if demo_cena != "":
		if demo_cena == "novo": new_game()
		else: _debug_scene(demo_cena)
		return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--autotest"):
			auto = true
			add_child(load("res://tests/autoplay.gd").new())
			return
	if OS.has_feature("web"):
		var q = JavaScriptBridge.eval("location.search")
		if typeof(q) == TYPE_STRING and q.contains("cena="):
			_debug_scene(q.split("cena=")[1].split("&")[0])
			return
	if OS.has_feature("web") and not GS.demo_jogo:      # link só dos minigames: abre direto na lista (28/12)
		var so = JavaScriptBridge.eval("(window.SO_MINIS||/[?&]minis=1/.test(location.search))?'sim':'nao'")
		if typeof(so) == TYPE_STRING and so == "sim":
			state = "title"; fader.color.a = 0.0; menus.open_minis()
			return
	# abertura: vinheta AV Games + vídeo do jogo, depois a tela de START
	var intro := preload("res://scripts/ui/intro.gd").new()
	root_ui.add_child(intro)
	intro.done.connect(func():
		if GS.demo_jogo and not GS.has_save(): new_game()      # demo: da abertura direto pro jogo, sem menu no meio
		else: menus.open_title(not GS.demo_jogo))

## Volta pra tela de início sem recarregar a cena.
func volta_titulo() -> void:
	GS.sem_salvar = false
	sessao += 1
	state = "title"
	touch.release_all()
	hud.hide(); touch.hide()
	for c in overlay.get_children(): c.queue_free()
	if dlg and dlg.has_method("close"): dlg.call("close")
	fader.color.a = 0.0
	Sfx.theme("")
	Sfx.music("bar")
	menus.open_title(not GS.demo_jogo)

## Atalho de teste visual: ?cena=bar|oficina|truco|atender|conserto|final
func _debug_scene(c: String) -> void:
	Lugar.teste = true   # cena de teste não mexe no tempo de boteco salvo
	GS.new_game()
	if c.begins_with("dj_"):      # demo a partir de uma etapa
		GS.demo_jogo = true; GS.step = c; GS.current = "adilson"; GS.give("Cueca da sorte", "adilson")
		await _begin(); await story.resume(); return
	if c.begins_with("don_"):      # Donos do Pedaço (31/12): ?cena=don_brutao|don_moreira|don_expedito|don_beto|don_poder|don_olho|don_gancho|don_causo|don_inv|don_jornal|don_passado
		GS.sem_salvar = true; GS.step = "semana"; GS.setf("dia", 5); GS.setf("turno", 2); GS.minutes = 1200; GS.setf("lata_bar", 120.0); await _begin()
		var tq := c.trim_prefix("don_"); GS.current = "osvaldo" if tq in ["olho", "beto", "passado"] else "adilson"
		for it in Itens.I: GS.chars["adilson"]["inv"].append(it)
		GS.chars["adilson"]["eq"] = ["Quepe do Sargento", "Correntão de ferradura"]
		await go_map("bar", "porta", false, false); state = "busy"; var se = story.semana
		if auto: Engine.time_scale = 12.0; Impacto.base = 12.0
		match tq:
			"brutao": await Chefes.entrada(self, "brutao"); await run_minigame(load("res://scripts/minigames/fuga.gd").new())
			"moreira": await Chefes.entrada(self, "moreira"); await run_minigame(load("res://scripts/minigames/pensao.gd").new())
			"expedito": await Chefes.entrada(self, "expedito"); await run_minigame(load("res://scripts/minigames/cobrador.gd").new())
			"beto": GS.setf("beto_pistas", 2); await Chefes.entrada(self, "beto"); await run_minigame(load("res://scripts/donos/chefe_beto.gd").new())
			"bigode": GS.setf("beto_pistas", 2); GS.setf("mgv_chefe_beto", 1); var cb = load("res://scripts/donos/chefe_beto.gd").new(); cb.pula = "bigode"; await run_minigame(cb)
			"menu": volta_titulo(); return
			"card":
				var a1 := Zap.jornal("Correu do cachorro errado", "Dona Cotinha viu tudo. Até o que o Adilson ainda não fez.", "", "adilson", "SEXTA"); var a2 := Causo.cartao(Causo.de(Causo.dia()), 72)
				for x in [[a1, 60.0], [a2, 430.0]]: ui.add_child(x[0]); x[0].scale = Vector2(0.285, 0.285); x[0].position = Vector2(x[1], 2)
				return
			"poder": Poderes.enche(self, "adilson", 100); await wait(3.0); await Poderes.oferece(self, "adilson")
			"olho": GS.setf("poder_osvaldo", 100); GS.setf("mgv_balcao", 1); await run_minigame(load("res://scripts/minigames/balcao.gd").new(3, 6))
			"gancho": for d in [6, 3, 4]: await Gancho.mostra(self, d)
			"causo": Causo.abre(menus); return
			"inv": state = "play"; menus.open_pause("inv"); return
			"jornal": GS.setf("burrada", {"dia": 5, "quem": "adilson", "t": "Correu do cachorro errado", "moral": -8}); await Jornal.mostra(self, 5)
			"passado": await se.NL.passado(se, self, true)
			"noite": GS.current = "osvaldo"; GS.setf("beto_pistas", 2); GS.setf("lata_bar", 255.0); await se.NL.noite(se, self)
		if auto: print("FIM ", c); get_tree().quit()
		state = "play"; return
	if c == "cenario": GS.sem_salvar = true
	if c == "cenario":            # ?cena=cenario&mapa=rua&min=1200&x=642&y=420&clima=tensao&dia=3 : vê o cenário em qualquer hora e lugar
		var q := {}
		for par in (String(JavaScriptBridge.eval("location.search")) if OS.has_feature("web") else "").trim_prefix("?").split("&"):
			if "=" in par: q[par.split("=")[0]] = par.split("=")[1]
		GS.step = "semana"; GS.current = q.get("quem", "adilson"); GS.setf("dia", int(q.get("dia", "3"))); GS.minutes = int(q.get("min", "1200")); GS.setf("turno", 2 if GS.minutes >= 1080 else (1 if GS.minutes >= 720 else 0))
		GS.setf("lata_bar", float(q.get("lata", "0")))
		if q.has("eq"):
			for k in q["eq"].split(","): var nm: String = Itens.I.keys()[int(k)]; GS.chars[GS.current]["inv"].append(nm); GS.chars[GS.current]["eq"] = GS.chars[GS.current].get("eq", []) + [nm]
		await _begin(); await go_map(q.get("mapa", "bar"), "", false, false); state = "play"
		if q.has("x"): player.global_position = Vector2(float(q["x"]), float(q.get("y", "440"))); camera.reset_smoothing()
		if q.has("clima"): clima(q["clima"], 0.1)
		return
	match c:
		"oficina": GS.current = "tonhao"; GS.step = "t2_chave"
		"bar", "atender": GS.current = "osvaldo"; GS.step = "o1_atender"
		"truco", "final": GS.current = "adilson"; GS.step = "f1_truco"
		"conserto": GS.current = "tonhao"; GS.step = "t3_conserto"
		"troca": GS.current = "tonhao"; GS.step = "o1_atender"
		"escolha": GS.current = "adilson"; GS.step = "a1_cobrar"
		"cobrar": GS.current = "adilson"; GS.step = "a1_cobrar"
		"livre": GS.current = "adilson"; GS.step = "livre"; GS.setf("delrey_ok")
		"semana", "sinuca", "share", "praca", "fim", "bike", "cotinha", "mapa", "hud", "ngprova", "ngnoite", "ngshare":
			GS.current = "adilson"; GS.step = "livre"; GS.setf("delrey_ok")
	if c.begins_with("mg_") or c.begins_with("dd_") or c in ["ngprova", "ngnoite", "ngshare", "semana", "sinuca", "share", "praca", "fim", "bike", "cotinha", "mapa", "hud", "zemaria", "zebar", "primas", "expedito", "obra", "tijolo", "tijoloauto", "zapcard", "cap", "latas", "vendinha", "prefeito", "padre", "zuleide", "lourival", "uelinton", "velorio", "jogo", "zap", "caderneta", "ovo", "novos", "vassoura", "disjuntor", "pensao", "camptruco", "louconel", "loucofir", "loucogum", "loucogen", "louconal", "loucobet", "andam", "loucomenu", "loucomenu2", "entrega", "desfile", "vaneirao", "menu8", "evpagode", "evforro", "evcamp", "louco", "firmino1", "firmino2", "firmino3", "tiozada", "dirceu", "cicero", "tico", "vt_tico", "vt_dirceu", "vt_cicero", "nivel", "mg_balcao", "mg_rush", "mg_desculpa", "mg_lupa", "dd_carne", "dd_grau", "dd_bandeja", "dd_chorar", "mg_cobrador", "mg_pneu", "mg_massa", "dd_massa", "dd_pneu", "mg_grau", "mg_bandeja", "mg_chorar", "mg_bancada", "mg_moeda", "mg_pensao", "mg_apartar", "nalva", "domino", "noitelata", "xpbar", "barnoite", "album", "radio", "chegada", "cueca", "cuecaauto", "cerveja", "cerveja3", "bum", "betodesc", "revira", "epilogo", "cards", "terca", "vida", "noiterua", "loucos", "voltas", "seta", "rubao", "rubaomenu", "rubaodanca", "casa", "casav0", "casav1", "casav2", "casav3", "casav4", "casav5", "casad0", "casad2", "casad4", "mutirao", "mutirao2", "nivelcard", "melhoria", "barcheio", "ruamissao", "lugar", "lugarcard", "lugarficha", "ronda3", "ronda4", "ronda5", "ronda6", "ronda7", "fila", "jornal", "jornalfim", "recap", "reage", "manha", "finaltodo"]:
		await _begin()
		if c == "semana":
			await story.semana.comecar(); return
		GS.step = "semana"; GS.setf("amizade", 72); GS.setf("dia", 3); GS.setf("turno", 0); GS.setf("acoes", 3)
		GS.setf("fofoca_pts", 60); GS.setf("st_apostas_g", 4); GS.setf("st_apostas_p", 2); GS.setf("st_fofocas", 3); GS.setf("st_mentiras", 1)
		GS.fama = 1180
		await go_map("rua", "inicio", false)
		if c == "praca": player.global_position = Vector2(2050, 640); camera.reset_smoothing()
		if c == "bike": GS.setf("bike"); set_bike(true)
		if c.begins_with("mg_") and c != "mg_teatro":   # teste visual dos minigames novos (21/12)
			state = "busy"
			var mgs := {"mg_balcao": func(): return preload("res://scripts/minigames/balcao.gd").new(3, 6, false, "genivaldo"),
				"mg_rush": func(): return preload("res://scripts/minigames/balcao.gd").new(3, 8, true, "nelsinho"),
				"mg_pensao": func(): var pn = load("res://scripts/minigames/pensao.gd").new(); pn.volta = int(String(JavaScriptBridge.eval("location.search")).get_slice("volta=", 1)) if OS.has_feature("web") else 0; return pn,
				"mg_cobrador": func(): return load("res://scripts/minigames/cobrador.gd").new(),
				"mg_grau": func(): return load("res://scripts/minigames/grau.gd").new(),
				"mg_bandeja": func(): return load("res://scripts/minigames/bandeja.gd").new(),
				"mg_chorar": func(): return load("res://scripts/minigames/chorar.gd").new(),
				"mg_pneu": func(): return load("res://scripts/minigames/pneu.gd").new(),
				"mg_massa": func(): return load("res://scripts/minigames/massa.gd").new(),
				"mg_bancada": func(): return load("res://scripts/minigames/bancada.gd").new(3),
				"mg_moeda": func(): return load("res://scripts/minigames/moeda.gd").new(5.0),
				"mg_lupa": func(): return load("res://scripts/minigames/lupa.gd").new(String(JavaScriptBridge.eval("location.search")).get_slice("item=", 1) if OS.has_feature("web") else "aspirador", 120.0),
				"mg_desculpa": func(): return preload("res://scripts/minigames/desculpa.gd").new("beto", 3)}
			if ResourceLoader.exists("res://scripts/minigames/apartar.gd"): mgs["mg_apartar"] = func(): return load("res://scripts/minigames/apartar.gd").new("naldo", "gumercindo", 3)
			var arq := "res://scripts/minigames/%s.gd" % c.trim_prefix("mg_")
			if not mgs.has(c) and ResourceLoader.exists(arq): mgs[c] = func(): return load(arq).new()
			if mgs.has(c):
				var mgo = mgs[c].call()
				if OS.has_feature("web") and "robo=1" in String(JavaScriptBridge.eval("location.search")): mgo.set("autoplay", true)
				var r: Dictionary = await run_minigame(mgo)
				print("RESULTADO ", c, ": ", r)
			return
		if c.begins_with("dd_"):   # bicos de dedo dentro da história (25/12)
			state = "busy"; if auto: Engine.time_scale = 12.0
			var se = story.semana; var qm := {"dd_bandeja": "osvaldo", "dd_grau": "tonhao"}
			GS.current = qm.get(c, "adilson"); GS.setf("dia", 4); GS.c(GS.current)["money"] = 40.0
			if c == "dd_bandeja": await go_map("bar", "porta", false, false)
			if c == "dd_carne": await se.DD.carne(se, self)
			elif c == "dd_janela": await se.DD.janela(se, self)
			elif c == "dd_laco": await se.DD.laco(se, self)
			elif c == "dd_massa": await se.DD.massa(se, self, "coragem")
			elif c == "dd_pneu": GS.current = "tonhao"; GS.setf("dia", 5); await go_map("oficina", "porta", false, false); demo_prefer = "honesto"; await se._cliente_oficina("firmino")
			elif c == "dd_grau": await se.DD.grau(se, self)
			elif c == "dd_bandeja": await se.DD.bandeja(se, self)
			else: await se.DD.chorar(se, self)
			print("FIM ", c, " ", GS.c(GS.current)["money"]); return
		if c == "mg_teatro":   # teste visual: todas as ações do teatrinho dos cartões, lado a lado
			state = "busy"; var gr := GridContainer.new(); gr.columns = 4; gr.scale = Vector2(0.72, 0.72); gr.z_index = 200; ui.add_child(gr)
			for x in [["Beto e Tonhão no soco", "tonhao", 1], ["O Adilson caiu no buraco. A Nalva viu.", "adilson", -1], ["Naldo saiu correndo atrás do Adilson e o Fiado foi junto", "adilson", 1], ["O Bira dançou", "osvaldo", 1], ["O Prefeito quis foto", "tonhao", 1], ["O Firmino chorou", "osvaldo", 1], ["O Genivaldo tomou a cerveja", "osvaldo", 1], ["O Gumercindo gritou", "adilson", -1], ["O Nelsinho pagou", "adilson", 1], ["O Padre bateu palmas", "tonhao", 1], ["Ninguém entendeu nada", "osvaldo", -1], ["O Jurandir concordou com a Rosimeire. O Dirceu não.", "tonhao", 1]]:
				gr.add_child(Teatrinho.monta("", x[0], x[1], ["rua", "bar", "oficina"][gr.get_child_count() % 3], x[2]))
			return
		if c == "xpbar":   # teste visual: barrinhas de XP no desfecho
			state = "busy"; GS.current = "adilson"
			await desfecho("Malandro deu a volta no malandro", "O Nelsinho saiu andando de costas olhando pros dois lados da rua.", {"malandragem": 25, "labia": 10, "moral": 3}, "", "adilson")
			return
		if c in ["ngprova", "ngnoite"]:   # jogar de novo: as provas do Fiado e o final secreto (n = quantas provas já viu)
			GS.setf("ng_plus", true); GS.step = "semana"
			var se = story.semana; GS.setf("lata_bar", 260.0); GS.setf("dia", 6)
			if c == "ngprova":
				await go_map("rua", "inicio", false, false); state = "busy"
				player.global_position = Vector2(930, 660); await get_tree().process_frame
				for i in 5: GS.setf("dia", 2 + i); await se.CARA.fala(se, self)
			else:
				GS.setf("ng_provas", 5); GS.setf("dia", 7); await se._final()
			return
		if c in ["nalva", "domino", "noitelata"]:
			state = "busy"
			var sem = story.semana
			if c == "nalva": GS.current = "tonhao"; GS.setf("acoes", 2); await sem.FAM.liga(sem, self)
			elif c == "domino": GS.current = "adilson"; await sem.DOM.manha(sem, self)
			else: GS.current = "osvaldo"; GS.setf("lata_bar", 180.0); GS.setf("beto_pistas", 2); await go_map("bar", "porta", false, false); await sem.NL.noite(sem, self)
			return
		if c == "nivel":   # teste visual: subir de nível e onomatopeia
			state = "play"; refresh_objective()
			player.global_position = Vector2(760, 640); camera.reset_smoothing()
			await get_tree().create_timer(1.2).timeout
			Sfx.play("soco_mesa")
			await get_tree().create_timer(1.0).timeout
			GS.add_xp(GS.LEVELS[mini(GS.chars["adilson"]["level"], GS.LEVELS.size() - 1)] + 10, "teste")
			await get_tree().create_timer(4.0).timeout
			GS.add_money(80.0, "adilson", "teste")   # dinheiro subindo contando
			await get_tree().create_timer(1.5).timeout
			Sfx.play("meme_boom")                    # KABUM!: a pancada maior congela e treme mais
			return
		if c == "latas": player.global_position = Vector2(1250, 672); camera.reset_smoothing()
		if c == "cotinha":
			player.global_position = Vector2(2064, 380); camera.reset_smoothing()
			await story.semana._cotinha()
		if c == "expedito":
			await go_map("rua", "inicio", false)
			player.global_position = Vector2(1660, 730); camera.reset_smoothing()
			state = "play"; refresh_objective()
			return
		if c == "zapcard":
			await go_map("bar", "porta", false)
			var cz = menus._zap_compose(load("res://scripts/semana/zemaria.gd").CILADAS[16], "adilson", "cair")
			cz.scale = Vector2(0.28, 0.28); cz.position = Vector2(20, 10)
			overlay.add_child(cz)
			return
		if c in ["tijolo", "tijoloauto"]:
			await go_map("rua", "inicio", false)
			var mgt = load("res://scripts/minigames/tijolo.gd").new("Assentar tijolo no prumo", 1)
			mgt.autoplay = c == "tijoloauto"
			await run_minigame(mgt)
			return
		if c in ["padre", "zuleide", "lourival", "uelinton", "velorio", "jogo", "zap", "caderneta", "ovo", "novos", "vassoura", "disjuntor", "camptruco", "pensao", "louconel", "loucofir", "loucogum", "loucogen", "louconal", "loucobet", "andam", "loucomenu", "loucomenu2", "entrega", "desfile", "vaneirao", "menu8", "evpagode", "evforro", "evcamp", "louco", "firmino1", "firmino2", "firmino3", "tiozada", "dirceu", "cicero", "tico", "vt_tico", "vt_dirceu", "vt_cicero", "barnoite", "album", "radio", "ronda3", "ronda4", "ronda5", "ronda6", "ronda7", "fila", "jornal", "jornalfim", "recap", "reage", "manha", "finaltodo", "chegada", "cueca", "cuecaauto", "cerveja", "cerveja3", "bum", "betodesc", "revira", "epilogo", "cards", "terca", "vida", "noiterua", "loucos", "voltas", "seta", "rubao", "rubaomenu", "rubaodanca", "casa", "casav0", "casav1", "casav2", "casav3", "casav4", "casav5", "casad0", "casad2", "casad4", "mutirao", "mutirao2", "nivelcard", "melhoria", "barcheio", "ruamissao", "lugar", "lugarcard", "lugarficha"]:
			await go_map("rua", "inicio", false); state = "play"
			var alvo: String = c if MO.POS.has(c) else ("prefeito" if c == "ovo" else "lourival")
			player.global_position = (MO.POS[alvo] if MO.POS.has(alvo) else Vector2(2150, 724)) + Vector2(0, 34); camera.reset_smoothing()
			match c:
				"novos": pass
				"velorio": await MO.velorio(story.semana, self)
				"vassoura": await MO.vassoura(story.semana, self)
				"pensao": await story.semana._pensao()
				"camptruco": await MO.camp_truco(story.semana, self)
				"entrega": await cena_ida(1420.0, "bike", "Vendinha do Zizico. Entregou certinho. O cliente conferiu o lacre e cheirou a sacola.")
				"desfile": GS.setf("delrey_ok", true); await story.semana._delrey_rua()
				"loucomenu":
					# passa por TODAS as loucuras de menu, uma atrás da outra (teste)
					for k in story.semana.LOUCO_MENU.keys():
						GS.current = ["adilson", "tonhao", "osvaldo"][randi() % 3]
						await story.semana._louco_faz(k)
					print("LOUCOMENU OK ", story.semana.LOUCO_MENU.size())
				"tiozada":
					# todas as cenas do Dirceu e do Cícero, várias vezes (as escolhas e os testes de sorte variam)
					var TZ = preload("res://scripts/semana/tiozada.gd")
					GS.setf("dia", 5)
					for rodada in 4:
						for k in ["dirceu_conhece", "dirceu_luz", "dirceu_negocio", "cicero_conhece", "cicero_capeta", "cicero_bueiro", "dirceu_sermao_dia"]: GS.setf(k, false if k != "dirceu_sermao_dia" else 0)
						GS.current = ["adilson", "tonhao", "osvaldo", "adilson"][rodada]
						await TZ.dirceu(story.semana, self)
						await TZ.poste(story.semana, self)
						await TZ.negocio(story.semana, self)
						await TZ.sermao(story.semana, self)
						await TZ.cicero(story.semana, self)
						await TZ.cicero(story.semana, self)
						await TZ.capeta(story.semana, self)
						await TZ.bueiro(story.semana, self)
					for rodada in 2:
						GS.setf("tico_conhece", false); GS.setf("tico_vendas", 0); GS.setf("tico_dia", 0)
						await TZ.tico(story.semana, self)
						for k in TZ.TICO_ITENS.size():
							GS.setf("tico_dia", 0); GS.add_money(30.0, GS.current, "teste")
							GS.current = ["adilson", "tonhao", "osvaldo"][k % 3]
							await TZ.tico(story.semana, self)
						print("TICO vendas ", GS.f("tico_vendas", 0), " desculpas ", GS.f("tico_desc", 0))
						GS.setf("pref_aspirador", false)
						print("PREFEITO VOLTA ", await TZ.prefeito_volta(story.semana, self))
						GS.setf("fofoca_beto", true); GS.setf("fofoca_usada", false); GS.setf("lata_bar", 100.0)
						await story.semana._fofoca_final()
						print("FOFOCA lata ", GS.f("lata_bar", 0.0))
						for k2 in ["enc_dirceu_tico", "enc_dirceu_genivaldo", "enc_dirceu_firmino", "enc_cicero_osvaldo", "enc_cicero_zemaria", "enc_tico_expedito", "enc_tico_cicero"]: GS.setf(k2, false)
						for q in ["dirceu", "cicero", "tico", "dirceu", "cicero", "tico", "dirceu"]:
							GS.setf("enc_dia", 0); GS.setf("dia", 2 + randi() % 5)
							await TZ.encontro(story.semana, self, q)
					print("TIOZADA OK")
				"dirceu": GS.setf("dia", 5); await story.semana.interact("dirceu")
				"cicero": GS.setf("dia", 5); GS.setf("cicero_conhece", true); await story.semana.interact("cicero")
				"tico": GS.setf("dia", 3); GS.setf("tico_conhece", true); await story.semana.interact("tico")
				"barnoite":
					GS.setf("dia", 4); GS.setf("turno", 2)
					await go_map("bar", "", false)
					print("BAR NOITE: ", npcs.keys())
					await get_tree().create_timer(30.0).timeout
				"album":
					for t in Album.TITULOS.slice(0, 9): Album.marca(t)
					state = "play"
					menus.open_pause("missao")
					await get_tree().create_timer(0.5).timeout
					for b in menus.find_children("*", "Button", true, false):
						if (b as Button).text == "Álbum de Causos": (b as Button).pressed.emit()
					await get_tree().create_timer(30.0).timeout
				"rubao":
					# o Rubão passa de bicicleta com a caixinha, desce, dança e vai embora (cena de rua)
					GS.setf("dia", 4); GS.setf("turno", 0); state = "play"
					await go_map("rua", "", false); state = "play"
					player.global_position = Vector2(1200, 700); camera.reset_smoothing()
					var RBt = preload("res://scripts/semana/rubao.gd")
					RBt.zap_bom_dia(self)
					await RBt.passa(self)
					print("RUBAO PASSOU ok, npc depois: ", npc("rubao"))
					await get_tree().create_timer(5.0).timeout
				"mutirao", "mutirao2", "nivelcard", "melhoria", "barcheio", "ruamissao", "lugar", "lugarcard", "lugarficha":
					# flow (22/12): quadro, cartões e bar com as melhorias
					GS.setf("dia", 3); GS.setf("cliente", "beto"); GS.setf("chato", "naldo"); GS.setf("lata_bar", 60.0); GS.setf("mut_apresentou", true)
					Mutirao.novo_dia()
					var dh: Dictionary = GS.f("mut_hoje"); dh["adilson"] = "obra"; dh["tonhao"] = "cliente"; dh["osvaldo"] = "balcao"
					if c == "mutirao2": dh["st_adilson"] = "feito"; dh["st_tonhao"] = "perdido"; GS.current = "osvaldo"; GS.setf("turno", 2)
					if c == "barcheio":
						GS.setf("mut_melhorias", ["varal", "ventilador", "tv", "jukebox", "letreiro"]); GS.current = "osvaldo"; GS.setf("turno", 2)
						await go_map("bar", "balcao", false, false)
					state = "play"; refresh_objective()
					match c:
						"mutirao", "mutirao2": await mostra_mutirao()
						"nivelcard": await FlowUi.nivel(self, "adilson", 4)
						"lugar", "lugarcard", "lugarficha":   # Meu Lugar no Bar: ?cena=lugar&min=95
							var mn := 65.0
							if OS.has_feature("web"):
								var ql := String(JavaScriptBridge.eval("location.search"))
								if ql.contains("min="): mn = float(ql.split("min=")[1].split("&")[0])
							Lugar.carrega(); Lugar.seg = mn * 60.0
							Lugar.visto = Lugar.nivel() - (1 if c == "lugarcard" else 0)
							await go_map("bar", "porta", false, false); state = "play"
							if c == "lugar": player.global_position = Maps.lugar_pos() + Vector2(34, -8); camera.reset_smoothing()
							if c == "lugarficha": menus.open_pause("hab")
						"melhoria": GS.setf("mut_melhorias", ["varal"]); await cartao_melhoria(Mutirao.MELHORIAS[1])
				"casad0", "casad2", "casad4":
					# a casa do Adilson por dentro, em cada fase (captura de tela)
					GS.setf("casa_nivel", int(c.right(1))); state = "play"
					await go_map("casa", "porta", false, false); state = "play"
					refresh_objective()
				"casav0", "casav1", "casav2", "casav3", "casav4", "casav5":
					# a casa do Adilson no mapa, em cada nível (captura de tela)
					GS.setf("casa_nivel", int(c.right(1))); state = "play"
					if c == "casav3": GS.setf("casa_placa_prefeito", true)   # foto da placa do Prefeito
					await go_map("rua", "", false); state = "play"
					player.global_position = Vector2(60, 470); camera.reset_smoothing()
					hud.visible = false; GS.setf("rubao_zap", 99)   # só pra foto: sem painel por cima da casa
					print("CASA NIVEL ", int(c.right(1)))
				"casa":
					# percorre a casa inteira: compra material, obra anda, sobe de nível, causos (todas as escolhas pelo --picks)
					var CAt = preload("res://scripts/semana/casa.gd")
					GS.current = "adilson"; GS.setf("dia", 3); GS.setf("obra_pct", 35); GS.setf("casa_nivel", 0)
					await go_map("rua", "", false); state = "play"
					for nv in 5:
						GS.c("adilson")["money"] = 200.0
						await CAt.compra_kit(story.semana, self)
						story.semana._obra_add(100)
						var subiu: bool = await CAt.tenta_subir(story.semana, self)
						print("CASA nivel ", CAt.nivel(), " subiu=", subiu, " obra=", GS.f("obra_pct"), " | ", CAt.linha_hud())
					for k in CAt.CAUSOS.size():
						GS.setf("casa_causo_dia", 0); GS.setf("dia", 3 + k)
						seed(k)
						var ok_c := false
						for tentativa in 20:
							ok_c = await CAt.causo(story.semana, self)
							if ok_c: break
						print("CAUSO ", k, " ", ok_c)
					GS.setf("casa_nivel", 1); GS.setf("casa_kit_2", false); GS.setf("casa_pref_tentou", false)
					print("PREFEITO opcao: ", CAt.opcao_prefeito().get("t", "-"))
					await CAt.rolo_telha(story.semana, self)
					print("CASA OK dorme: ", CAt.onde_dorme())
				"rubaodanca":
					var mgr = load("res://scripts/minigames/danca.gd").new("tonhao", 3, "rubao", "rubao90"); mgr.autoplay = true
					print("RUBAO DANCA ", await run_minigame(mgr))
				"rubaomenu":
					var RBm = preload("res://scripts/semana/rubao.gd")
					Sfx.music_on = false   # sem placa de som no teste: o relógio do minigame corre pelo tempo
					GS.setf("dia", 4)
					for rodada in 3:
						GS.current = ["adilson", "tonhao", "osvaldo"][rodada]
						GS.setf("rubao_conhece", false)
						await RBm.rubao(story.semana, self)
						GS.setf("rubao_sem_correntao", false); GS.setf("rubao_correntao_ok", false)
						await RBm.fim_correntao(story.semana, self)
					print("RUBAO MENU OK amigo=", GS.f("rubao_amigo", false))
				"radio":
					menus.open_radio(); await get_tree().create_timer(6.0).timeout
					for q in ["rubao80", "rubao90", "rubao2000"]: Sfx.set_radio(q); await get_tree().create_timer(1.6).timeout; print("RADIO OK ", q, " tocando=", Sfx.music_a.playing, " ", Sfx.music_a.stream.resource_path)
				"chegada": await story.start()
				"cueca", "cuecaauto":
					persegue = c == "cuecaauto"
					GS.step = "a1_cueca"; await story.resume()
				"cerveja", "cerveja3":
					GS.step = "a1_crates"; GS.setf("tres_de_uma", c == "cerveja3"); await story._carrega(); state = "play"
				"bum":
					GS.step = "a1_cobrar"; await go_map("oficina", "porta", false); fader.color.a = 0; player.global_position = Vector2(230, 200); state = "busy"
					await Abre.bum(self); await say("tonhao", "Tá vendo, meu rei? Pegou fogo. Quer dizer que a faísca tá boa."); state = "play"
				"betodesc", "revira":
					GS.current = "tonhao"; _make_player("tonhao"); GS.step = "t1_beto"; await go_map("oficina", "porta", false); fader.color.a = 0
					player.global_position = Vector2(279, 195); state = "busy"
					if c == "betodesc": await story._beto_chega()
					else:
						GS.step = "t2_chave"
						for b2 in ["bancada", "pneus", "mesa"]: await story._search(b2)
				"epilogo":
					GS.current = "adilson"; GS.step = "f1_truco"; GS.give("Cueca da sorte", "adilson"); await story._epilogo()
				"cards":
					await desfecho("Dedicatória no ar", "Às sete da noite o bairro inteiro vai saber. Inclusive o atual namorado da Sandra, que é segurança.", {"paquera": 20, "coragem": 10})
					await desfecho("Bagual de coleira", "O Gumercindo saiu ligeirinho, segurando o chapéu. Você aprendeu os mandamentos do macho bagual e viu, ao vivo, que a coleira dele toca no celular com o nome PATROA.", {"labia": 10, "moral": 5, "coragem": -4, "paquera": 8})
					await desfecho("BUM!", "Metade do bairro achou que era fogos. A outra metade se abaixou. E o Fiado fugiu com a chave 13 na boca.", {"coragem": 30, "malandragem": 5, "moral": -10})
					await switch_to("tonhao", "oficina", "porta", "Adilson saiu bufando. Agora o problema é seu. E tem cliente chegando.")
				"ronda3", "ronda4", "ronda5", "ronda6", "ronda7":
					GS.setf("dia", int(c.right(1))); await go_map("rua", "", false); state = "busy"; await BetoRondas.cena(self, int(c.right(1))); state = "play"; print("RONDA OK")
				"fila":
					GS.setf("dia", 7); GS.setf("dom_m_3", 0); GS.setf("dom_m_5", 1); GS.setf("bike_dono_feito", true); GS.setf("familia_pontos", 2); GS.setf("lata_bar", 200.0)
					GS.current = "osvaldo"; GS.minutes = 20 * 60; _make_player("osvaldo"); await go_map("bar", "porta", false); state = "busy"; await FilaLata.cena(story.semana, self); print("FILA OK")
				"jornal", "jornalfim", "recap":
					GS.setf("dia", 4); GS.setf("lata_bar", 118.0); GS.setf("bar_salvo", true)
					GS.setf("burrada", {"dia": 4, "quem": "tonhao", "t": "Ao vivo na Bira FM", "moral": -8})
					if c == "recap": await Jornal.recap(self)
					else:
						await Jornal.mostra(self, 7 if c == "jornalfim" else 4, c == "jornalfim")
						GS.setf("burrada", {"dia": 5, "quem": "adilson", "t": "Vassoura voadora", "moral": -8}); await Jornal.mostra(self, 5)
					print("JORNAL OK")
				"manha":
					GS.setf("dia", 5); GS.setf("turno", 0); GS.setf("lata_bar", 90.0); await story.semana._comecar_turno(); print("MANHA OK")
				"finaltodo":
					GS.setf("dia", 7); GS.setf("turno", 2); GS.current = "osvaldo"; _make_player("osvaldo"); GS.setf("lata_bar", 225.0); GS.setf("dom_m_3", 0); GS.setf("dom_m_6", 1); GS.setf("bike_socio", true); GS.setf("beto_pistas", 2)
					await story.semana._fim_dia(); print("FINAL OK ", GS.f("final_nome", ""))
				"reage":
					GS.setf("turno", 2); GS.current = "osvaldo"; GS.minutes = 20 * 60; _make_player("osvaldo"); await go_map("bar", "porta", false)
					for m in [-8, 9]: await desfecho("Teste de reação", "Olha o povo em volta depois de tocar.", {"moral": m}); state = "play"; await wait(4.0)
					print("REAGE OK")
				"terca":
					GS.setf("dia", 2); GS.give("Bicicleta emprestada", "adilson"); await go_map("rua", "", false); await Abre.terca(story.semana, self); print("TERCA OK")
				"vida":
					GS.setf("dia", 5); GS.minutes = 13 * 60; await go_map("rua", "", false); state = "play"; player.global_position = Vector2(960, 640); refresh_objective()
				"noiterua":
					GS.setf("dia", 5); GS.setf("turno", 2); GS.current = "osvaldo"; _make_player("osvaldo"); GS.minutes = 20 * 60; await go_map("rua", "bar", false); state = "play"; refresh_objective()
				"loucos":
					GS.setf("dia", 5); GS.setf("turno", 2); GS.current = "osvaldo"; GS.minutes = 20 * 60; _make_player("osvaldo"); await go_map("bar", "porta", false); state = "busy"
					for q in ["firmino", "gumercindo", "genivaldo", "naldo", "beto", "nelsinho"]:
						if npc(q) == null: add_npc(q, story.R(128, 170), "s")
						for dq in [true, false]:
							print("LOUCO ", q, dq); await CenasLouco.antes(self, q); await CenasLouco.depois(self, q, dq)
					for q in ["cobrar", "lata_osv", "chato"]:
						for dq in [true, false]: print("MENU ", q, dq); await CenasLouco.menu(self, q, dq, "naldo")
					await CenasLouco.menu(self, "vassoura", true, "gumercindo")
					await Abre.sacode(self, "nelsinho", true)
					print("LOUCOS OK")
				"voltas":
					GS.setf("dia", 5); GS.setf("turno", 2); GS.setf("lata_bar", 120.0); GS.current = "osvaldo"; GS.minutes = 20 * 60; _make_player("osvaldo"); await go_map("bar", "porta", false); state = "busy"
					var VOt = preload("res://scripts/semana/volta.gd")
					for q in VOt.L: await VOt._cena(story.semana, self, q, "naldo" if VOt.L[q]["pid"] == "*" else VOt.L[q]["pid"])
					await VOt.lata_roubada(story.semana, self); print("VOLTAS OK")
				"seta":
					GS.step = "a1_intro"; state = "play"; refresh_objective(); player.global_position = Vector2(380, 690); camera.reset_smoothing()
					await get_tree().create_timer(1.0).timeout
					print("SETA: ", _seta != null and _seta.visible, " alvo ", story.marker_target(), " ", _seta.position if _seta else Vector2.ZERO, " npc ", npc("nelsinho").global_position if npc("nelsinho") else "nenhum")
					await get_tree().create_timer(30.0).timeout
				"vt_tico", "vt_dirceu", "vt_cicero":
					# vitrine pro comercial: o personagem anda até o NPC, sem caixa de diálogo
					GS.setf("dia", 5); GS.setf("turno", 0)
					await go_map("rua", "", false)
					var vt_tz = preload("res://scripts/semana/tiozada.gd")
					var vt_alvo: Vector2 = {"vt_tico": vt_tz.POS_TICO, "vt_dirceu": vt_tz.POS_DIRCEU, "vt_cicero": vt_tz.POS_CICERO}[c]
					var vt_q: String = c.substr(3)
					if npc(vt_q) == null: add_npc(vt_q, vt_alvo, "w")
					player.global_position = vt_alvo + Vector2(-420, 30)
					await player.walk_to(vt_alvo + Vector2(-60, 30), 70.0)
					player.play_idle()
					await get_tree().create_timer(30.0).timeout
				"loucomenu2":
					var rr: String = await story.semana._menu_l("vendinha", "dico", "Vai levar o quê, macho?", [{"t": "Pão com mortadela (R$ 4)", "id": "pao"}, {"t": "Só olhando, Zizico.", "id": "nada"}])
					print("MENU_L devolveu ", rr)
				"vaneirao": await MO.vaneirao(story.semana, self)
				"louconel": await MO.louco_bar(story.semana, self, "nelsinho")
				"loucofir": await MO.louco_bar(story.semana, self, "firmino")
				"loucogum": await MO.louco_bar(story.semana, self, "gumercindo")
				"loucogen": await MO.louco_bar(story.semana, self, "genivaldo")
				"louconal": await MO.louco_bar(story.semana, self, "naldo")
				"loucobet": await MO.louco_bar(story.semana, self, "beto")
				"andam":
					# os sete que ganharam animação de andar, em fila, andando de um lado pro outro
					var k := 0
					for q in ["dico", "jurandir", "lourival", "padre", "prefeito", "uelinton", "zuleide"]:
						var a2 = preload("res://scripts/actor.gd").new(); a2.setup(q)
						(map_data["ysort"] as Node).add_child(a2)
						a2.global_position = player.global_position + Vector2(-260 + k * 60, -30 + (k % 2) * 50)
						a2.walk_to(a2.global_position + Vector2(240, 0), 50.0)
						k += 1
				"menu8":
					await choose("firmino", "Ó quem chegou! Senta aí, minino. Ou vai ficar em pé que nem poste, sô?", [{"t": "A dentadura do Firmino sumiu", "tag": "MISSÃO"}, {"t": "Truco valendo grana"},
						{"t": "Entrar no campeonato de truco do bar (inscrição R$ 10)", "tag": "CAMPEONATO"}, {"t": "Puxar uma fofoca"}, {"t": "Cobrar o fiado (R$ 62,00)"},
						{"t": "Virar a mesa do truco e gritar SEIS sem ter carta nenhuma", "tag": "METE O LOUCO"}, {"t": "Resolver o chato do dia"}, {"t": "Só passar e cumprimentar"}])
				"disjuntor": await MO.disjuntor(story.semana, self)
				"firmino1", "firmino2", "firmino3":
					GS.setf("firm_passo", int(c.right(1)) - 1)
					await MO.firmino(story.semana, self)
				"evpagode": await MO.evento_bira(story.semana, self, "pagode", false)
				"evforro": await MO.evento_bira(story.semana, self, "forro", false)
				"evcamp": await MO.evento_bira(story.semana, self, "campeonato", true)
				"louco": await MO.louco_bar(story.semana, self, ["firmino", "gumercindo", "genivaldo", "naldo", "nelsinho", "beto"][randi() % 6])
				"jogo":
					GS.setf("var_inscrito", true); GS.setf("var_time", 3); GS.setf("var_torcida", 3)
					await MO.jogo(story.semana, self)
				"zap":
					MO.zap_comenta("Caiu na do Zé Maria", -8, "adilson"); MO.batiza(self, "Caiu na do Zé Maria", -8, "adilson")
					await MO.zap_tela(self)
				"caderneta":
					GS.fiado["Adilson"] = 86.0; GS.fiado["Genivaldo 51"] = 212.5; GS.fiado["Nelsinho Caô"] = 140.0; GS.setf("apelido_adilson", "Pé-Frio")
					await MO.caderneta_tela(self)
				"ovo":
					demo_cilada = "ovo"; await story.semana.interact("prefeito")
				_: await story.semana.interact(c)
			state = "play"
			return
		if c in ["vendinha", "prefeito"]:
			await go_map("rua", "inicio", false); state = "play"
			player.global_position = (Vector2(1420, 430) if c == "vendinha" else Vector2(2150, 760)); camera.reset_smoothing()
			if c == "vendinha": story.semana._vendinha()
			else: story.semana._prefeito()
			return
		if c == "obra":
			GS.setf("obra_pct", 88)
			await go_map("rua", "inicio", false); state = "play"
			story.semana._obra()
			return
		if c == "primas":
			GS.setf("dia", 4); GS.add_money(60.0, "adilson")
			await go_map("rua", "inicio", false); state = "play"
			story.semana._primas()
			return
		if c in ["zemaria", "zebar"]:
			await go_map("bar", "porta", false)
			player.global_position = story.R(118, 172); camera.reset_smoothing()
			state = "play"; refresh_objective()
			if c == "zemaria": story.semana._zemaria()
			return
		state = "play"; refresh_objective()
		if c == "mapa": open_map()
		if c == "sinuca": await run_minigame(load("res://scripts/minigames/sinuca.gd").new("Nelsinho Caô", 0.45, 3, "R$ 10,00"))
		if c == "ngshare": GS.setf("final_nome", story.semana.CARA.FINAL); menus.open_ending(["FINAL"], "FIM DA SEMANA"); menus.open_share(); return
		if c == "share": menus.open_ending(["FINAL: IRMÃOS DE GRAXA"], "FIM DA SEMANA"); menus.open_share()
		if c == "cap":
			var A = load("res://scripts/semana/arco.gd")
			var cc: Dictionary = A.CAPS[5]
			await chapter_card(cc["n"], cc["t"], cc["intro"], cc["meta"], A.ART % cc["img"])
			return
		if c == "fim":
			GS.setf("dia", 7); GS.setf("turno", 2); GS.setf("acoes", 1)
			await story.semana._final()
		return
	await _begin()
	var map := "rua"
	if c in ["oficina", "conserto", "escolha", "cobrar"]: map = "oficina"
	elif c in ["bar", "atender", "truco", "truco12", "final", "fuga", "fugasarg", "pensao", "pensmg", "pensmgauto", "espetinho", "espauto", "danca", "dancauto", "caminho", "caminhoauto", "brasa", "brasauto"]: map = "bar"
	await go_map(map, "porta" if map != "rua" else "oficina", false)
	state = "play"
	if c == "cobrar":
		player.global_position = story.R(150, 150); player.face("n"); camera.reset_smoothing()
		await get_tree().create_timer(1.0).timeout
		await story.interact("tonhao")
		return
	match c:
		"truco": await run_minigame(load("res://scripts/minigames/truco.gd").new(6, false, "a saideira"))
		"goleiro": await run_minigame(load("res://scripts/minigames/goleiro.gd").new())
		"penalti": await run_minigame(load("res://scripts/minigames/penalti.gd").new(2))
		"bingo": await run_minigame(load("res://scripts/minigames/bingo.gd").new())
		"buzios": await run_minigame(load("res://scripts/minigames/buzios.gd").new())
		"fuga": await run_minigame(load("res://scripts/minigames/fuga.gd").new())
		"pensmg", "pensmgauto":
			var pmg = load("res://scripts/minigames/pensao.gd").new(); pmg.autoplay = c == "pensmgauto"
			await run_minigame(pmg)
		"fugasarg": await run_minigame(load("res://scripts/minigames/fuga.gd").new({"hunter": "SARGENTO MOREIRA", "titulo": "ESCONDE O ADILSON!",
			"spots": ["Balcão", "Roda de truco", "Mesa do Genivaldo", "Banheiro"], "piadas": {"Balcão": "a", "Roda de truco": "b", "Mesa do Genivaldo": "c", "Banheiro": "d"},
			"bg": "res://assets/ui/minigames/fuga_bg2.png", "sprite": "res://assets/ui/minigames/fuga_moreira_v2.png", "chao": 370.0,
			"spot_rects": [Rect2(78, 214, 142, 126), Rect2(238, 196, 178, 136), Rect2(424, 206, 132, 126), Rect2(586, 140, 80, 166)]}))
		"espetinho": await run_minigame(load("res://scripts/minigames/espetinho.gd").new())
		"truco12": await run_minigame(load("res://scripts/minigames/truco.gd").new(12, false, "R$ 20,00"))
		"danca", "dancauto":
			var mg = load("res://scripts/minigames/danca.gd").new("adilson", 3, "naldo"); mg.autoplay = c == "dancauto"
			await run_minigame(mg)
		"caminho", "caminhoauto":
			var mg = load("res://scripts/minigames/caminho_casa.gd").new("osvaldo"); mg.autoplay = c == "caminhoauto"
			await run_minigame(mg)
		"brasa", "brasauto":
			var mg = load("res://scripts/minigames/brasa.gd").new(8, 3); mg.autoplay = c == "brasauto"
			await run_minigame(mg)
		"espauto":
			var mg = load("res://scripts/minigames/espetinho.gd").new(); mg.autoplay = true
			await run_minigame(mg)
		"pensao": GS.step = "semana"; GS.setf("dia", 4); GS.setf("turno", 2); await story.semana._pensao()
		"atender": await run_minigame(load("res://scripts/minigames/atendimento.gd").new(2))
		"conserto": await run_minigame(load("res://scripts/minigames/conserto.gd").new("Abrir o distribuidor do Del Rey", 3, 3))
		"troca": await switch_to("osvaldo", "bar", "balcao", "Tonhão entrou no seu bar com cara de quem vai pedir.")
		"escolha":
			await choose("adilson", "Como cobrar?", [{"t": "Na boa, Tonhão: me dá um prazo de verdade."}, {"t": "Duvido que tu mexeu nesse carro. Abre o capô.", "tag": "DUVIDO!"}, {"t": "Entrar no Del Rey e tentar ligar na marra.", "tag": "METE O LOUCO"}])
			await desfecho("BUM!", "O escapamento estourou, metade do bairro achou que era fogos e a outra metade se abaixou. O Fiado fugiu com a chave 13.", {"coragem": 30, "malandragem": 5, "moral": -10})
			await desfecho("Capô aberto, jogo aberto", "O Tonhão abriu o capô e a boca: falta a bobina. Promessa pra HOJE.", {"labia": 120, "coragem": 10})
			state = "play"

# ================================================================= FLUXO
func new_game() -> void:
	GS.new_game()
	await _begin()
	await story.start()

## Jogar de novo depois de zerar: título e conquistas ficam (ver caramelo.gd).
func new_game_plus() -> void:
	preload("res://scripts/semana/caramelo.gd").recomeca()
	await _begin()
	await story.start()

func continue_game() -> void:
	GS.load_game()
	await _begin()
	await story.resume()

var sessao := 0   # muda a cada jogo novo/continuado: cena velha que acorda não mexe no jogo novo
## Contador do link de TESTE (a página define testeMarca; em qualquer outro lugar não faz nada).
## Mede a velocidade no aparelho de quem testa: 12 s jogando em cada lugar, manda a faixa pro contador. Ex.: /fps-bar-50
## Se o celular não der conta (menos de 28), liga o modo leve: panos param e ficam só metade dos fregueses.
var leve := false
var _fps_t := 0.0
var _fps_n := 0
var _fps_feito := {}
func _mede_fps(d: float) -> void:
	if state != "play" or _mg_atual != null or auto or d > 0.5: return      # d grande = o celular trocou de aba
	_fps_t += d; _fps_n += 1
	if _fps_t < 12.0: return
	var f := _fps_n / _fps_t; _fps_t = 0.0; _fps_n = 0
	if not _fps_feito.has(map_id):
		_fps_feito[map_id] = f; _conta("fps-%s-%s" % [map_id, "50" if f >= 50.0 else ("35" if f >= 35.0 else ("28" if f >= 28.0 else ("20" if f >= 20.0 else "menos-de-20")))])
	if f < 28.0 and not leve: leve = true; _conta("modo-leve"); Panos.para(self); Freguesia.metade(self)
func _conta(passo: String) -> void:
	if not GS.demo_jogo and OS.has_feature("web"): JavaScriptBridge.eval("window.testeMarca&&testeMarca('%s')" % passo, true)

func _begin() -> void:
	sessao += 1; _conta("jogou")
	state = "busy"
	hud.show(); touch.show()
	_make_player(GS.current)
	GS.changed.emit()

func _make_player(pid: String) -> void:
	if player:
		player.queue_free()
	player = Actor.new()
	player.is_player = true
	player.setup(pid)
	player.name = "Player"
	on_bike = false; in_car = false; carrying = ""

## Carrega mapa e posiciona o jogador.
func go_map(id: String, spawn: String = "", fade := true, run_enter := true) -> void:
	var prev := state
	state = "busy"
	if fade:
		await _fade(1.0, 0.25)
	if player and player.get_parent():
		player.get_parent().remove_child(player)
	for c in world.get_children():
		if c != prompt:
			c.queue_free()
	npcs.clear()
	cam_alvo = Vector2.INF
	map_id = id; _conta("lugar-" + id)
	map_data = Maps.build(id)
	world.add_child(map_data["node"])
	world.move_child(map_data["node"], 0)
	var ys: Node2D = map_data["ysort"]
	ys.add_child(player)
	var sp: Dictionary = map_data["spawns"]
	player.global_position = sp.get(spawn, sp.values()[0])
	if spawn == "porta":
		player.face("n")
	elif id == "rua" and spawn in ["bar", "oficina"]:
		player.face("s")
	story.decorate(id, ys)
	for n in story.layout(id):
		add_npc(n["pid"], n["pos"], n.get("face", "s"))
	var b: Rect2 = map_data["bounds"]
	var z := (1.0 if id == "rua" else 1.3) * demo_zoom
	camera.zoom = Vector2(z, z)
	var vs := get_viewport().get_visible_rect().size / z
	if b.size.x < vs.x:
		b.position.x = b.get_center().x - vs.x / 2; b.size.x = vs.x
	if b.size.y < vs.y:
		b.position.y = b.get_center().y - vs.y / 2; b.size.y = vs.y
	camera.limit_left = int(b.position.x); camera.limit_top = int(b.position.y)
	camera.limit_right = int(b.end.x); camera.limit_bottom = int(b.end.y)
	camera.global_position = player.global_position
	camera.reset_smoothing()
	_clima = ""; _fps_t = 0.0; _fps_n = 0
	_apply_light()
	Luzes.poe(self)
	if not auto: Panos.poe(self)
	Freguesia.poe(self)
	if id == "rua": Vida.poe(self)
	match id:
		"rua": Sfx.music("praca" if player and player.global_position.x > 1820 else "rua"); Sfx.amb("")
		"bar": Sfx.music(bar_music()); Sfx.amb("amb_bar")
		"oficina": Sfx.music("oficina"); Sfx.amb("")
		"casa": Sfx.amb("")
	Chuva.poe(self); Reforma.poe(self)
	if on_bike and id != "rua":
		set_bike(false)
	_exit_cool = 0.6
	refresh_objective()
	if fade:
		await _fade(0.0, 0.3)
	state = prev if prev != "busy" else "play"
	if run_enter:
		state = "busy"
		await story.on_enter(id)
		if state == "busy":
			state = "play"
		refresh_objective()

## Tom da cena: por hora (fim de tarde dourado, noite fria na rua e quente no boteco) e por situação (tensão esfria).
var _clima := ""
var _tw_clima: Tween
func _apply_light() -> void:
	if _tw_clima: _tw_clima.kill()
	tint.color = _tom()
func _tom() -> Color:
	var h := GS.minutes / 60.0
	var col := Color(1, 1, 1)
	if map_id == "bar":
		if h >= 18.5: col = Color(1.0, 0.84, 0.68)
		elif h >= 17.0: col = Color(1.0, 0.92, 0.8)
		else: col = Color(1, 0.98, 0.94)
	else:
		if h >= 19.0: col = Color(0.54, 0.58, 0.86)
		elif h >= 17.5: col = Color(1.0, 0.84, 0.72)
		elif h >= 16.0: col = Color(1.0, 0.95, 0.86)
		if map_id != "rua": col = col.lerp(Color(1, 0.97, 0.9), 0.6)
	if _clima == "tensao": col = col.lerp(Color(0.62, 0.76, 1.0), 0.55)
	return col
func hora_mudou() -> void:
	if _tw_clima: _tw_clima.kill()
	_tw_clima = create_tween(); _tw_clima.tween_property(tint, "color", _tom(), 1.5)
	Luzes.poe(self)
## Muda o tom no meio de uma cena, devagar. "tensao" esfria; "" volta ao normal (o desfecho e a troca de mapa também voltam).
func clima(qual := "", t := 0.8) -> void:
	if qual == _clima: return
	_clima = qual
	if _tw_clima: _tw_clima.kill()
	_tw_clima = create_tween(); _tw_clima.tween_property(tint, "color", _tom(), t)

## Rádio do bar: de dia o forró do bar; à noite, na semana, revezam brega, sertanejo sofrência e flashback.
func bar_music() -> String:
	if GS.step == "semana" and int(GS.f("turno", 0)) == 2:
		return ["noite", "dupla_pendura", "sofrencia", "flashback2", "viola_pagode", "modao", "forro", "forro_sanfona", "flashback", "rancheira", "brega", "flashback3", "vaneirao", "brega2", "flashback4"][int(GS.f("dia", 2)) % 15]
	return "bar"

func add_npc(pid: String, pos: Vector2, face := "s") -> Node:
	if npcs.has(pid):
		npcs[pid].global_position = pos
		return npcs[pid]
	var a := Actor.new()
	a.setup(pid)
	a.name = "npc_" + pid
	map_data["ysort"].add_child(a)
	a.global_position = pos
	a.face(face)
	npcs[pid] = a
	if pid == "fiado" and not auto:
		_fiado_passeia(a, pos)
	return a

## O Fiado passeia sozinho perto de onde está: anda um pouco, para, cheira o chão, volta.
## Só anda quando o jogo está livre (não durante conversas), e nunca para longe do ponto de origem.
func _fiado_passeia(a: Node, base: Vector2) -> void:
	while is_instance_valid(a) and a.is_inside_tree():
		await get_tree().create_timer(randf_range(2.5, 6.0)).timeout
		if not is_instance_valid(a) or not a.is_inside_tree(): return
		if state != "play" or a.has_meta("cena"): continue
		var alvo := base + Vector2(randf_range(-22, 22), randf_range(-6, 6))
		if a.has_method("test_move") and a.test_move(Transform2D(0, a.global_position), alvo - a.global_position): continue
		a.set_meta("passeando", true)
		await a.walk_to(alvo, 34.0)
		if is_instance_valid(a): a.remove_meta("passeando")

func remove_npc(pid: String) -> void:
	if npcs.has(pid):
		npcs[pid].queue_free()
		npcs.erase(pid)

func npc(pid: String):
	return npcs.get(pid)

# ================================================================= LOOP
## Seta do primeiro dia (aprendizados: ensinar sem texto): uma setinha pulando em cima de quem você
## tem que procurar agora. Só nos passos do começo; some quando a semana começa.
var _seta: Node2D
var cam_alvo := Vector2.INF   # cena olhando pra outro lugar (semana/palco.gd)
var missao := {}
var persegue := false   # só teste: o jogador corre sozinho atrás do Fiado
func _atualiza_seta() -> void:
	var p := _ponto_missao() if state == "play" and not auto and player and player.is_inside_tree() else Vector2.INF
	if p == Vector2.INF:
		if _seta: _seta.visible = false
		return
	if _seta == null:
		_seta = FlowUi.Balao.new(); _seta.z_index = 50; world.add_child(_seta)
	if _seta.get_parent() != world: _seta.get_parent().remove_child(_seta); world.add_child(_seta)
	_seta.visible = true
	if GS.step == "a1_cueca" and Rect2(camera.get_screen_center_position() - get_viewport().get_visible_rect().size / camera.zoom / 2, get_viewport().get_visible_rect().size / camera.zoom).grow(-30).has_point(p):
		_seta.visible = false; return   # o cachorro já está na tela provocando
	_seta.tex = FlowUi.icone(String(missao.get("ic", "")))
	var pos := p + Vector2(0, -92 - 6.0 * absf(sin(Time.get_ticks_msec() / 1000.0 * 4.0)))
	# fora da tela: encosta na beirada (longe do HUD e dos botões) e aponta o caminho
	var vs := get_viewport().get_visible_rect().size / camera.zoom
	var r := Rect2(camera.get_screen_center_position() - vs / 2, vs)
	r = r.grow_individual(-34, -86 / camera.zoom.y, -34, -96 / camera.zoom.y)
	var lim := pos.clamp(r.position, r.end)
	if lim.x != pos.x: lim.y = r.position.y + r.size.y * 0.62   # na lateral fica abaixo do painel de missão e acima do analógico
	_seta.ponta = Vector2.DOWN if lim.distance_to(pos) < 40.0 else (p + Vector2(0, -30) - lim).normalized()
	_seta.position = lim
	_seta.queue_redraw()

## Onde está o objetivo neste mapa: a pessoa, o lugar, ou a saída que leva até ele.
func _ponto_missao() -> Vector2:
	var alvo := String(missao.get("alvo", ""))
	var mp := String(missao.get("map", ""))
	if alvo == "": return Vector2.INF
	if mp == "" or mp == map_id:
		var n = npc(alvo)
		if n != null: return (n as Node2D).global_position
		for sp in map_data.get("spots", []) + story.extra_spots(map_id):
			if sp["id"] == alvo: return sp["pos"] + Vector2(0, 34)
		return Vector2.INF
	for e in map_data.get("exits", []):
		if e["to"] == mp or map_id != "rua": return (e["rect"] as Rect2).get_center() + Vector2(0, 44 if map_id == "rua" else 34)
	return Vector2.INF

# ------------------------------------------------------------------ FLOW: quadro do mutirão, nível e melhoria
func mostra_mutirao() -> void:
	if auto:
		print("  MUTIRÃO: ", Mutirao.hoje()); return
	var antes := state
	state = "busy"; touch.release_all()
	var r := await FlowUi.quadro(self)
	state = antes
	if r == "mapa":
		state = "play"; await open_map()

func cartao_melhoria(m: Array) -> void:
	if auto:
		print("  MELHORIA: ", m[1]); return
	state = "busy"; touch.release_all()
	await FlowUi.melhoria(self, m)

## Bico cumprido: carimbo rápido e o dinheiro voando pra lata do HUD.
func bico_feito() -> void:
	var n := Mutirao.feitos()
	if auto:
		print("  BICO FEITO (%d/3) %s" % [n, GS.current]); return
	Sfx.play("moedas", -2)
	_banner("BICO CUMPRIDO! %d DE 3" % n, "+%s na lata do bar" % GS.brl(Mutirao.PAGA[n - 1]))
	hud.voa_moedas()
	hud.refresh()
	await get_tree().create_timer(1.3).timeout

## Fila de níveis: o cartão espera a cena acabar pra não atropelar o desfecho.
var _niveis := []
var _mostrando_nivel := false
func mostra_niveis() -> void:
	if auto: _niveis.clear(); return
	if _mostrando_nivel: return
	_mostrando_nivel = true
	var antes := state
	while not _niveis.is_empty():
		var x: Array = _niveis.pop_front()
		state = "busy"; touch.release_all()
		await FlowUi.nivel(self, x[0], x[1])
	state = antes
	_mostrando_nivel = false
	refresh_objective()

func _process(delta: float) -> void: _mede_fps(delta)
func _physics_process(delta: float) -> void:
	if not _niveis.is_empty() and state == "play" and not _mostrando_nivel: mostra_niveis()
	_atualiza_seta()
	if hud and hud.obj_panel:   # em cena ou conversa o painel de missão sai da frente
		hud.obj_panel.modulate.a = move_toward(hud.obj_panel.modulate.a, 1.0 if state != "busy" else 0.0, delta * 5.0)

	if player == null or not player.is_inside_tree():
		return
	# trilha da praça: troca suave ao cruzar para a Praça do Coreto (só andando livre)
	if map_id == "rua" and state == "play" and GS.step != "a1_cueca" and Engine.get_physics_frames() % 20 == 0:
		Sfx.music("praca" if player.global_position.x > 1820 else "rua")
	camera.global_position = (cam_alvo if cam_alvo != Vector2.INF else player.global_position) + Vector2(0, -20)
	if story and story.semana: story.semana.GAG.tick(self, delta)   # bairro vivo: cenas curtas na rua
	prompt.visible = false
	if state != "play":
		player.move_dir(Vector2.ZERO, 0)
		touch.active = false
		touch.queue_redraw()
		return
	touch.active = true
	var v: Vector2 = touch.stick
	var kv := Vector2(
		float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)),
		float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)))
	if kv != Vector2.ZERO:
		v = kv.normalized()
	if persegue and npc("fiado"): v = (npc("fiado").global_position - player.global_position).normalized()
	if demo and demo_walk != Vector2.ZERO: v = demo_walk.normalized()
	if demo and demo_goto.size() > 0:
		var gid: String = demo_goto[0]
		var tp := Vector2.INF
		if npcs.has(gid): tp = npcs[gid].global_position
		else:
			for sp in map_data.get("spots", []) + story.extra_spots(map_id):
				if sp["id"] == gid: tp = sp["pos"]
		if tp != Vector2.INF:
			if tp.distance_to(player.global_position) > 30.0: v = (tp - player.global_position).normalized()
			elif near_id == gid:
				demo_goto.pop_front(); v = Vector2.ZERO
				_on_action.call_deferred()
		else: demo_goto.pop_front()
	var spd := 78.0
	if on_bike: spd = 195.0 if not GS.f("pneu_murcho") else 140.0
	if in_car: spd = 210.0
	if carrying != "": spd = 58.0
	if GS.step == "a1_cueca": spd = 118.0   # cueca da sorte não se busca andando
	player.move_dir(v, spd)
	if in_car:
		var car = player.get_node_or_null("car")
		if car and v.x != 0:
			car.flip_h = v.x < 0
	_check_near()
	_exit_cool -= delta
	if _exit_cool <= 0:
		for e in map_data.get("exits", []):
			if (e["rect"] as Rect2).grow(2).has_point(player.global_position):
				_try_exit(e)
				break

func _try_exit(e: Dictionary) -> void:
	var msg: String = story.exit_blocked(map_id, e["to"])
	if msg != "":
		_exit_cool = 1.2
		player.global_position += Vector2(0, 14 if map_id == "rua" else -14)
		GS.toast.emit(msg, "loss")
		return
	if in_car:
		_exit_cool = 1.0
		player.global_position.y += 14
		GS.toast.emit("Desce do carro primeiro, campeão.", "loss")
		return
	await go_map(e["to"], e["spawn"])

## Zona de interação: raio de 44 px para entrar, 54 px para sair (o botão não pisca na borda)
## e quem está na frente do personagem conta como mais perto.
const ZONA_ENTRA := 44.0
const ZONA_SAI := 54.0
func _dist_zona(alvo: Vector2, id: String) -> float:
	var dv := alvo - player.global_position
	var d := dv.length()
	var frente: Vector2 = {"s": Vector2.DOWN, "n": Vector2.UP, "e": Vector2.RIGHT, "w": Vector2.LEFT}.get(player.facing, Vector2.DOWN)
	if d > 1.0 and dv.normalized().dot(frente) > 0.5: d *= 0.8
	if id == near_id: d -= (ZONA_SAI - ZONA_ENTRA)
	return d

func _check_near() -> void:
	var best := ""
	var bd := ZONA_ENTRA
	var bpos := Vector2.ZERO
	for pid in npcs:
		var d: float = _dist_zona(npcs[pid].global_position, pid)
		if d < bd and story.label_for(pid) != "":
			bd = d; best = pid; bpos = npcs[pid].global_position + Vector2(0, -70)
	for s in map_data.get("spots", []) + story.extra_spots(map_id):
		var d: float = _dist_zona(s["pos"] as Vector2, s["id"])
		if d < bd and story.label_for(s["id"]) != "":
			bd = d; best = s["id"]; bpos = s["pos"] + Vector2(0, -34)
	near_id = best
	var aux := ""
	if story.can_bike() and map_id == "rua" and carrying == "":
		aux = "DESCE" if on_bike else "BIKE"
	if in_car:
		aux = "SAIR"
	if best != "":
		var lab: String = story.label_for(best)
		prompt.text = lab
		prompt.visible = true
		prompt.position = bpos - Vector2(60, 0)
		touch.set_labels(lab.to_upper() if lab.length() <= 10 else "FALAR", aux)
	else:
		touch.set_labels("AÇÃO", aux)

func _unhandled_input(event: InputEvent) -> void:
	if Pc.on() and not OS.has_feature("web") and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F11:
		var cheia := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if cheia else DisplayServer.WINDOW_MODE_FULLSCREEN); return
	if state == "play":
		if event.is_action_pressed("ui_interact") or (event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ENTER):
			_on_action()
		elif event.is_action_pressed("toggle_bike"):
			_on_aux()
		elif event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
			menus.open_pause()
	elif state == "menu" and event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
		menus.close_pause()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and state == "play":
		menus.open_pause()

func _on_action() -> void:
	if state != "play" or near_id == "":
		return
	var id := near_id
	state = "busy"
	touch.release_all()
	if npcs.has(id):
		npcs[id].face_to(player.global_position)
		player.face_to(npcs[id].global_position)
	var sess := sessao
	await story.interact(id)
	if sess != sessao: return
	if state == "busy":
		state = "play"
	refresh_objective()

func _on_aux() -> void:
	if state != "play":
		return
	if in_car:
		await story.leave_car()
		return
	if story.can_bike() and map_id == "rua" and carrying == "":
		set_bike(not on_bike)

func set_bike(v: bool) -> void:
	on_bike = v
	player.riding = v
	var b = player.get_node_or_null("bike")
	# o Adilson tem animação própria pedalando (PixelLab): esconde o boneco em pé e mostra ele montado
	var pedal := "res://assets/chars/%s_bike.png" % player.pid
	if v and b == null:
		var s := Sprite2D.new(); s.name = "bike"
		if ResourceLoader.exists(pedal):
			s.texture = load(pedal); s.hframes = 8; s.vframes = 2
			s.scale = player.sprite.scale * 0.95; s.offset = Vector2(0, -30)
			s.set_meta("pedal", true)
			player.sprite.visible = false
		else:
			s.texture = load("res://assets/props/bicicleta.png")
			# na frente das pernas: o personagem fica sentado no banco
			s.scale = Vector2(0.95, 0.95); s.position = Vector2(0, -12); s.z_index = 1
			s.flip_h = player.facing == "w"
		player.add_child(s)
		if player.facing != "e" and player.facing != "w":
			player.facing = "e"
		player.play_idle()
		Sfx.play("bike", -6)
	elif not v and b:
		b.queue_free()
		player.sprite.visible = true
		player.sprite.position.y = 0

func set_carry(item: String) -> void:
	carrying = item
	for c in player.extra.get_children():
		c.queue_free()
	if item != "":
		if on_bike: set_bike(false)
		var s := Sprite2D.new()
		s.texture = load("res://assets/props/%s.png" % item)
		s.scale = Vector2(1.1, 1.1)
		player.extra.add_child(s)

func open_map() -> void:
	if state != "play":
		return
	if GS.step == "a1_cueca":   # atalho do mapa recriava a rua e o cachorro sumia
		GS.toast.emit("Sem a cueca da sorte? Nem pensar.", "loss"); return
	state = "busy"
	var m = load("res://scripts/ui/mapa.gd").new()
	m.mission = story.objective_place()
	if String(missao.get("map", "")) in ["bar", "oficina"]: m.mission = missao["map"]
	elif String(missao.get("alvo", "")) == "casa": m.mission = "casa"
	elif String(missao.get("map", "")) == "rua": m.mission = "rua"
	overlay.add_child(m)
	var pl: Dictionary = await m.chosen
	m.queue_free()
	state = "play"
	if pl.is_empty():
		return
	if pl.get("special", "") == "primas":
		await story.semana._primas()
		return
	if pl.get("special", "") == "obra":
		await story.semana._obra()
		return
	var tg: Array = pl["target"]
	if tg[0] == map_id and map_id != "rua":
		return
	await go_map(tg[0], tg[1])

func refresh_objective() -> void:
	missao = Mutirao.missao(self)
	hud.set_missao(missao)

# ================================================================= DIÁLOGO / CENA
func say(pid: String, text: String, vox := "") -> void:
	var prev := state
	state = "busy"
	touch.active = false
	var nova := Variado.fala(text)   # piada que volta ganha outra versão
	if nova != text: Sfx.cala(); text = nova; vox = ""
	var who: String = GS.NAMES.get(pid, pid)
	dlg.show_line(pid, who, text)
	if vox == "": vox = Sfx.vox_do_texto(pid, text)   # falas novas: o arquivo vem do manifesto (texto = fala)
	if vox != "":
		Sfx.say(pid, vox)
	if auto:
		print("  [%s] %s" % [who, text])
		await get_tree().process_frame
	elif demo:
		await get_tree().create_timer(0.25).timeout
		var t := 0.9 + text.length() * 0.032
		if Sfx.voice and Sfx.voice.playing and Sfx.voice.stream:
			t = maxf(t * 0.7, Sfx.voice.stream.get_length() - Sfx.voice.get_playback_position() + 0.35)
		await get_tree().create_timer(minf(t, 7.0)).timeout
	else:
		await dlg.advanced
	dlg.close()

## Mostra escolhas. Cada opção: {"t": texto, "tag": "DUVIDO!"...}. Retorna o índice.
func choose(pid: String, text: String, opts: Array) -> int:
	state = "busy"
	var nova := Variado.fala(text)
	if nova != text: Sfx.cala(); text = nova
	var vk := Sfx.vox_do_texto(pid, text)
	if vk != "": Sfx.say(pid, vk)
	var who: String = GS.NAMES.get(pid, pid)
	dlg.show_line(pid, who, text)
	await get_tree().create_timer(0.15).timeout
	if auto:
		var k: int = auto_choice.call(opts)
		print("  ESCOLHA: %s -> %s" % [text, opts[k]["t"]])
		dlg.close()
		return k
	dlg.show_choices(opts)
	if demo:
		await get_tree().create_timer(3.4).timeout
		var k2: int = clampi(int(demo_picks.pop_front()) if demo_picks.size() > 0 else 0, 0, opts.size() - 1)
		for j in opts.size():
			if demo_prefer != "" and str(opts[j].get("id", "")) == demo_prefer: k2 = j
		dlg.close()
		return k2
	var i: int = await dlg.chosen
	dlg.close()
	if GS.demo_jogo: story.Demo.conta(opts[i])
	return i

## Nada some sozinho: espera um toque (ou Enter) pra seguir. No robô e na gravação usa o tempo.
func espera_toque(t_auto := 2.0) -> void:
	if auto:
		await get_tree().process_frame; return
	if demo:
		await get_tree().create_timer(t_auto).timeout; return
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(c)
	var l := UiTheme.label(Pc.t("toque pra continuar  »"), 14, UiTheme.YELLOW, 4)
	l.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); l.position.y -= 34
	c.add_child(l)
	var ok := [false]
	c.gui_input.connect(func(e: InputEvent) -> void:
		if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed: ok[0] = true)
	await get_tree().create_timer(0.35).timeout
	while not ok[0]:
		if Input.is_action_just_pressed("ui_accept"): ok[0] = true
		await get_tree().process_frame
	c.queue_free()

## AÇÃO NA TELA: o personagem vai de verdade até o lugar (a pé, de bike ou de Del Rey), o narrador
## comenta (toque pra seguir) e ele volta. Só na rua; em outro mapa fica só a narração.
func cena_ida(x_destino: float, modo: String, narracao: String, volta := true) -> void:
	if auto or map_id != "rua" or player == null:
		await narrate(narracao); return
	var antes: String = state
	state = "busy"
	var origem: Vector2 = player.global_position
	var de_bike := on_bike
	var carro: Sprite2D = null
	if modo == "bike" and not on_bike: set_bike(true)
	if modo == "carro":
		for cc in world.find_children("delrey", "Sprite2D", true, false): carro = cc
		Sfx.play("motor_falha", -8)
	var alvo := Vector2(x_destino, origem.y)
	var vel := 230.0 if modo != "pe" else 110.0
	if carro:
		player.visible = false
		var c0: Vector2 = carro.global_position
		var tw := create_tween(); tw.tween_property(carro, "global_position:x", x_destino, absf(x_destino - c0.x) / 150.0)
		var cam_tw := create_tween(); cam_tw.tween_property(player, "global_position:x", x_destino, absf(x_destino - c0.x) / 150.0)
		await tw.finished
		await narrate(narracao)
		if volta:
			var tb := create_tween(); tb.tween_property(carro, "global_position:x", c0.x, absf(x_destino - c0.x) / 190.0)
			var cb := create_tween(); cb.tween_property(player, "global_position:x", origem.x, absf(x_destino - c0.x) / 190.0)
			await tb.finished
		player.global_position = origem; player.visible = true
	else:
		await player.walk_to(alvo, vel)
		await narrate(narracao)
		if volta: await player.walk_to(origem, vel)
		if modo == "bike" and not de_bike: set_bike(false)
	player.play_idle()
	state = antes

func narrate(text: String) -> void:
	await say("narrador", text)

func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

func _fade(to: float, t: float) -> void:
	var tw := create_tween()
	tw.tween_property(fader, "color:a", to, t)
	await tw.finished

func fade_out() -> void: await _fade(1.0, 0.35)
func fade_in() -> void: await _fade(0.0, 0.35)

func shake(amount := 5.0, t := 0.3) -> void:
	var tw := create_tween()
	for i in 6:
		tw.tween_property(camera, "offset", Vector2(randf_range(-amount, amount), randf_range(-amount, amount)), t / 6)
	tw.tween_property(camera, "offset", Vector2.ZERO, 0.05)

## Troca de protagonista: cartão "Agora: ..." (só em pontos narrativos).
func switch_to(pid: String, map: String, spawn: String, line: String) -> void:
	state = "busy"
	touch.release_all()
	await fade_out()
	GS.current = pid
	GS.changed.emit()
	_make_player(pid)
	await go_map(map, spawn, false, false)
	state = "busy"
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiTheme.tex("panel_gold", 12, 14, 12, 14, 12))
	card.set_anchors_preset(Control.PRESET_CENTER)
	overlay.add_child(card)
	var h := HBoxContainer.new(); card.add_child(h)
	var tr := TextureRect.new(); tr.texture = load("res://assets/portraits/%s.png" % pid)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = Vector2(96, 96); tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	h.add_child(tr)
	var v := VBoxContainer.new(); h.add_child(v)
	v.add_child(UiTheme.label("Agora:", 15))
	v.add_child(UiTheme.label(GS.NAMES[pid], 26, UiTheme.YELLOW, 3))
	var l := UiTheme.label(line, 17, UiTheme.CREAM, 3); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(330, 0); v.add_child(l)
	v.add_child(UiTheme.label("%s  •  Nível %d" % [GS.clock(), GS.c()["level"]], 14, UiTheme.BLUE, 3))
	await get_tree().process_frame
	card.position = (overlay.size - card.size) / 2
	card.pivot_offset = card.size / 2
	card.scale = Vector2(0.7, 0.7)
	var tw := create_tween(); tw.tween_property(card, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)
	Sfx.play("carta")
	await fade_in()
	var nv := Sfx.vox_do_texto("narrador", line)      # o narrador conta a passagem
	if nv != "": Sfx.say("narrador", nv)
	await espera_toque(2.6)
	var tw2 := create_tween(); tw2.tween_property(card, "modulate:a", 0.0, 0.3)
	await tw2.finished
	card.queue_free()
	GS.save_game()
	state = "play"

## Ilustrações dos desfechos principais (lote 01 do ChatGPT). Os outros desfechos ficam só em texto.
var DESFECHO_ART_EXTRA := {}
const DESFECHO_ART := {
	"BUM!": "res://assets/endings/desfecho_bum.jpg",
	"Garantia até a esquina": "res://assets/endings/desfecho_procissao.jpg",
	"Perdeu pro caramelo": "res://assets/endings/desfecho_caramelo.jpg",
	"Rei da mesa (por hoje)": "res://assets/endings/desfecho_truco_vitoria.jpg",
	"Pé de Chinelo": "res://assets/endings/desfecho_truco_derrota.jpg",
	"SEIS MESES!": "res://assets/endings/desfecho_seis_meses.jpg",
	"Show de cobrança": "res://assets/endings/desfecho_show_cobranca.jpg",
	"Dedicatória no ar": "res://assets/endings/desfecho_dedicatoria.jpg",
	"Cerveja estupidamente gelada": "res://assets/endings/desfecho_freezer.jpg",
	# lote 02 (semana): entram sozinhas quando os arquivos chegarem (o cartão checa se existem)
	"Vassoura voadora": "res://assets/endings/desfecho_vassoura.jpg",
	"A famosa junta do cabeçote": "res://assets/endings/desfecho_junta_cabecote.jpg",
	"Pego pela Bira FM": "res://assets/endings/desfecho_bira_picareta.jpg",
	"Furo de reportagem": "res://assets/endings/desfecho_furo_reportagem.jpg",
	"Desmentido ao vivo": "res://assets/endings/desfecho_desmentido.jpg",
	"Suborno gelado": "res://assets/endings/desfecho_suborno_gelado.jpg",
	"Coração de graxa": "res://assets/endings/desfecho_coracao_graxa.jpg",
	"Osvaldo 2028": "res://assets/endings/desfecho_osvaldo_2028.jpg",
	"Saiu à francesa": "res://assets/endings/desfecho_saiu_francesa.jpg",
	"Deu o seu time": "res://assets/endings/desfecho_futebol_tv.jpg",
	"Seu time perdeu": "res://assets/endings/desfecho_futebol_tv.jpg",
}

## Cartão de desfecho: conta em texto o que aconteceu e mostra o que subiu e o que caiu.
## Economiza sprites: o resultado das escolhas é narrado aqui, não encenado.
func desfecho(title: String, text: String, deltas: Dictionary, reason := "", pid := "") -> void:
	text = Variado.cartao(title, text)
	var pq: String = pid if pid != "" else GS.current
	if int(deltas.get("moral", 0)) < 0 and Itens.liga(pq, "eco"): deltas = deltas.duplicate(); deltas["moral"] = int(deltas["moral"]) * 2      # microfone sempre ligado
	if int(deltas.get("moral", 0)) < 0: Poderes.enche(self, pq, 30)
	clima("")
	hud.mudo = not auto
	var lines: Array = GS.mexe(deltas, reason if reason != "" else title, pid)
	hud.mudo = false
	# o bairro lembra: a maior burrada do dia vira manchete do Expedito na manhã seguinte
	var mo: int = int(deltas.get("moral", 0))
	TR.nota(mo)
	if GS.step == "semana" and mo < 0:
		var b: Dictionary = GS.f("burrada", {})
		var dia: int = int(GS.f("dia", 2))
		if int(b.get("dia", 0)) != dia or mo < int(b.get("moral", 0)):
			GS.setf("burrada", {"dia": dia, "quem": pid if pid != "" else GS.current, "t": title, "moral": mo})
	if GS.step == "semana":
		var quem: String = pid if pid != "" else GS.current
		Jornal.anota(title, mo, quem)
		MO.zap_comenta(title, mo, quem)
		MO.batiza(self, title, mo, quem)
	var novo_album: bool = Album.marca(title)
	if auto:
		print("  DESFECHO: %s | %s | %s" % [title, text, lines])
		return
	var nv: String = Sfx.vox_do_texto("narrador", text)   # os finais da semana têm o narrador lendo o cartão
	if nv != "": Sfx.say("narrador", nv)
	if novo_album:
		GS.toast.emit("Figurinha nova! %d de %d" % [Album.vistos().size(), Album.total()], "xp")
	state = "busy"
	touch.release_all()
	if _faixa and is_instance_valid(_faixa): _faixa.queue_free()   # nada cobre o cartão
	var fama_nova := _fama_espera; _fama_espera = ""
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.55)
	overlay.add_child(dim); dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cc := CenterContainer.new(); overlay.add_child(cc); cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiTheme.tex("panel_gold", 12, 14, 12, 14, 12))
	cc.add_child(card)
	var art_path: String = DESFECHO_ART.get(title, DESFECHO_ART_EXTRA.get(title, ""))
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 10); card.add_child(row)
	if art_path != "" and ResourceLoader.exists(art_path):
		var frame := PanelContainer.new()
		var fst := UiTheme.box(Color("4a3426"), UiTheme.YELLOW, 2, 6, 1.0); fst.set_content_margin_all(2)
		frame.add_theme_stylebox_override("panel", fst)
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var art := TextureRect.new()
		art.texture = load(art_path)
		art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.custom_minimum_size = Vector2(284, 160)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.clip_contents = true
		frame.add_child(art); row.add_child(frame)
		frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		# "câmera" lenta sobre a ilustração: dá vida sem custar vídeo
		art.resized.connect(func(): art.pivot_offset = art.size / 2)
		var kb := art.create_tween().set_loops(2)
		kb.tween_property(art, "scale", Vector2(1.08, 1.08), 3.5).set_trans(Tween.TRANS_SINE)
		kb.tween_property(art, "scale", Vector2.ONE, 3.5).set_trans(Tween.TRANS_SINE)
	else:      # sem ilustração: o cartão ganha uma ceninha animada
		var moldura := PanelContainer.new(); var est := UiTheme.box(Color("4a3426"), UiTheme.YELLOW, 2, 6, 1.0); est.set_content_margin_all(2)
		moldura.add_theme_stylebox_override("panel", est); moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE; moldura.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var saldo := 0
		for l in lines: saldo += int(l[1])
		moldura.add_child(Teatrinho.monta(title, text, pid if pid != "" else GS.current, map_id, saldo)); row.add_child(moldura)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 5); row.add_child(v)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# letra grande e grossa; a tirada final vem maior ainda e em amarelo, porque é nela que está a graça
	var com_arte: bool = row.get_child_count() > 1
	var larg: float = clampf(overlay.size.x - (400.0 if com_arte else 90.0), 270.0, 400.0 if com_arte else 520.0)
	var textos := []   # [label, tamanho ideal, tamanho mínimo]
	var t := UiTheme.label(title, 22, UiTheme.YELLOW, 5); v.add_child(t); textos.append([t, 22, 18])
	var partes: Array = UiTheme.arremate(text)
	var body := UiTheme.label(partes[0], 17, UiTheme.CREAM, 3); v.add_child(body); textos.append([body, 17, 14])
	if partes[1] != "":
		var fim := UiTheme.label(partes[1], 19, Color("ffd86b"), 4)
		fim.add_theme_font_override("font", UiTheme.body_font() if UiTheme.body_font() != null else ThemeDB.fallback_font)
		v.add_child(fim); textos.append([fim, 19, 15])
	var barras := []
	var pontos := GridContainer.new(); pontos.columns = 2 if lines.size() > 1 else 1
	pontos.add_theme_constant_override("h_separation", 14); pontos.add_theme_constant_override("v_separation", 4)
	pontos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(pontos)
	for l in lines:
		var col := UiTheme.GREEN if int(l[1]) > 0 else UiTheme.RED.lightened(0.15)
		var cel := VBoxContainer.new(); cel.add_theme_constant_override("separation", 2); cel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pl := UiTheme.label(("+ " if int(l[1]) > 0 else "- ") + l[0], 15, col, 4)
		pl.custom_minimum_size.x = (larg - 14.0) / 2.0 if pontos.columns == 2 else larg
		pl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cel.add_child(pl); textos.append([pl, 15, 13]); pontos.add_child(cel)
		if l.size() >= 5: barras.append(_barra_xp(cel, int(l[3]), int(l[4]), col))
	var niv := UiTheme.label("%s, nível %d: %s" % [GS.NAMES[pid if pid != "" else GS.current], GS.c(pid)["level"], GS.title(pid)], 14, UiTheme.BLUE, 3)
	v.add_child(niv); textos.append([niv, 14, 13])
	var hint := UiTheme.label(Pc.t("toque pra continuar  »"), 13, Color(UiTheme.YELLOW, 0.8), 3)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; v.add_child(hint)
	for tx in textos:
		tx[0].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if tx[0].custom_minimum_size.x == 0.0: tx[0].custom_minimum_size.x = larg
	# texto comprido aperta aos poucos até caber na tela (nunca abaixo do mínimo de cada linha)
	card.modulate.a = 0.0
	for passo in 5:
		await get_tree().process_frame
		if not is_instance_valid(card): return
		if card.get_combined_minimum_size().y <= overlay.size.y - 8.0: break
		for tx in textos: tx[0].add_theme_font_size_override("font_size", maxi(int(tx[1]) - passo - 1, int(tx[2])))
	card.reset_size()
	card.modulate.a = 1.0
	card.pivot_offset = card.get_combined_minimum_size() / 2.0; card.scale = Vector2(0.85, 0.85)
	create_tween().tween_property(card, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK)
	var net := 0
	for l in lines: net += int(l[1])
	var subiu := false
	for l in lines: if ">> virou" in String(l[0]): subiu = true
	if net < 0: Sfx.play("fracasso", -3)
	elif subiu or net >= 30: Sfx.play("risada", -3)
	else: Sfx.play("tumtss", -4)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	for i in barras.size():   # as barrinhas enchem uma depois da outra, com "plim"
		var b: Array = barras[i]
		var tw := create_tween(); tw.tween_interval(0.25 + i * 0.35)
		tw.tween_callback(func(): Sfx.play("xp" if b[2] else "fracasso", -12))
		tw.tween_property(b[0], "value", float(b[1]), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		if b[3]:
			tw.tween_callback(func(): Sfx.play("levelup", -6); b[0].modulate = Color(1.6, 1.6, 0.6))
			tw.tween_property(b[0], "modulate", Color.WHITE, 0.4)
	await get_tree().create_timer(0.4).timeout
	await _tap_on(dim, cc, card)
	dim.queue_free(); cc.queue_free()
	if fama_nova != "": _banner("FAMA DE MALANDRO SUBIU!", fama_nova)
	if mo != 0: Reage.depois(self, mo, pid if pid != "" else GS.current)   # sem esperar: o jogo segue

## Barrinha de XP do aspecto: mostra o pedaço do nível atual enchendo (ou esvaziando) no desfecho.
func _barra_xp(box: Control, de: int, para: int, col: Color) -> Array:
	var L: Array = GS.ASP_LEVELS
	var lv_de: int = GS.asp_level(de); var lv_para: int = GS.asp_level(para)
	var base: int = int(L[lv_para - 1]) if lv_para - 1 < L.size() else 0
	var topo: int = int(L[lv_para]) if lv_para < L.size() else base + 100
	var pb := ProgressBar.new()
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(120, 9)
	pb.min_value = base; pb.max_value = maxi(topo, base + 1)
	pb.value = clampf(de if lv_de == lv_para else (base if para > de else topo), base, topo)
	var fundo := StyleBoxFlat.new(); fundo.bg_color = Color(0, 0, 0, 0.45); fundo.set_corner_radius_all(3)
	var cheio := StyleBoxFlat.new(); cheio.bg_color = col; cheio.set_corner_radius_all(3)
	pb.add_theme_stylebox_override("background", fundo); pb.add_theme_stylebox_override("fill", cheio)
	pb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(pb)
	return [pb, para, para >= de, lv_para > lv_de]

func _tap_on(dim: Control, cc: Control, card: Control) -> void:
	if demo:
		await get_tree().create_timer(3.4).timeout
		return
	cc.mouse_filter = Control.MOUSE_FILTER_STOP
	var done := [false]
	var f := func(e: InputEvent):
		if ((e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed) and not done[0]:
			done[0] = true
	dim.gui_input.connect(f); cc.gui_input.connect(f); card.gui_input.connect(f)
	while not done[0]:
		if Input.is_action_just_pressed("ui_interact") or Input.is_action_just_pressed("ui_accept"):
			break
		await get_tree().process_frame

## Cartão de abertura de capítulo: arte em tela cheia, número, título, situação e meta.
func chapter_card(n: int, titulo: String, intro: String, meta: String, art: String) -> void:
	if auto:
		print("  CAPÍTULO %d: %s — %s" % [n, titulo, meta])
		return
	state = "busy"
	touch.release_all()
	var root := Control.new(); root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(root)
	var bg := ColorRect.new(); bg.color = Color.BLACK; bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); root.add_child(bg)
	if ResourceLoader.exists(art):
		var tr := TextureRect.new(); tr.texture = load(art)
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		root.add_child(tr)
	var band := ColorRect.new(); band.color = Color(0.05, 0.03, 0.02, 0.82)
	band.anchor_left = 0; band.anchor_right = 1; band.anchor_top = 0.55; band.anchor_bottom = 1
	root.add_child(band)
	var v := VBoxContainer.new(); v.anchor_left = 0.04; v.anchor_right = 0.96; v.anchor_top = 0.57; v.anchor_bottom = 0.98
	v.add_theme_constant_override("separation", 2); root.add_child(v)
	var a := UiTheme.label("CAPÍTULO %d DO ADILSON" % n, 14, UiTheme.YELLOW, 4)
	var b := UiTheme.label(titulo.to_upper(), 22, UiTheme.CREAM, 4)
	var c := UiTheme.label(intro, 16, UiTheme.CREAM, 4); c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var d := UiTheme.label("META: " + meta, 16, UiTheme.GREEN, 4); d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for x in [a, b, c, d]: v.add_child(x)
	root.modulate.a = 0.0
	var tw := create_tween(); tw.tween_property(root, "modulate:a", 1.0, 0.4)
	Sfx.play("tumtss", -6)
	# narrador (locutor velho de rádio de madrugada) lê a abertura do capítulo
	var nv: String = Sfx.vox_do_texto("narrador", intro)
	if nv != "": Sfx.say("narrador", nv)
	await get_tree().create_timer(0.6).timeout
	if demo:
		await get_tree().create_timer(4.0).timeout
	else:
		var done := [false]
		root.gui_input.connect(func(e: InputEvent):
			if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed: done[0] = true)
		while not done[0]:
			if Input.is_action_just_pressed("ui_interact") or Input.is_action_just_pressed("ui_accept"): break
			await get_tree().process_frame
	var tw2 := create_tween(); tw2.tween_property(root, "modulate:a", 0.0, 0.3)
	await tw2.finished
	root.queue_free()

## Faixa de subida de nível geral, com o título novo (não trava o jogo).
func _level_banner(pid: String, lv: int, title: String) -> void:
	_niveis.append([pid, lv])
	var no_cartao: bool = hud.mudo   # o cartão de desfecho está na tela: a faixa cobriria o título (o cartão de nível vem logo depois)
	if auto: print("  VANTAGEM: %s nível %d: %s" % [pid, lv, Vantagens.do_nivel(pid, lv)])
	# momento de recompensa: segura um instante, clarão, onda no chão, confete, banner que salta
	if not auto and player and player.is_inside_tree():
		Sfx.play("levelup", 2)
		var fx := _FxNivel.new()
		fx.position = player.global_position
		player.get_parent().add_child(fx)
		var flash := ColorRect.new()
		flash.color = Color(1, 0.95, 0.7, 0.55)
		flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.add_child(flash)
		var tf := create_tween(); tf.tween_property(flash, "color:a", 0.0, 0.45); tf.tween_callback(flash.queue_free)
		await get_tree().create_timer(0.35).timeout
	if not no_cartao: _banner("%s SUBIU PARA O NÍVEL %d!" % [GS.NAMES[pid].to_upper(), lv], title, true)

## Onda de luz no chão + confete em volta de quem subiu de nível (some sozinho em ~1,4 s).
class _FxNivel extends Node2D:
	var t := 0.0
	var conf := []
	func _ready() -> void:
		z_index = 5
		for i in 40:
			var a := randf() * TAU
			conf.append({"p": Vector2.ZERO, "v": Vector2(cos(a), sin(a) * 0.6 - 0.9) * randf_range(60, 140), "c": [UiTheme.YELLOW, UiTheme.RED, UiTheme.GREEN, UiTheme.CREAM][i % 4]})
	func _process(d: float) -> void:
		t += d
		for c in conf:
			c["v"].y += 160 * d; c["p"] += c["v"] * d
		if t > 1.4: queue_free()
		queue_redraw()
	func _draw() -> void:
		var r := 8.0 + t * 90.0
		draw_arc(Vector2(0, -2), r, 0, TAU, 40, Color(1, 0.9, 0.4, maxf(0.0, 1.0 - t / 0.9)), 3.0)
		draw_arc(Vector2(0, -40), 6.0 + t * 30.0, 0, TAU, 24, Color(1, 1, 0.8, maxf(0.0, 0.8 - t)), 2.0)
		for c in conf:
			draw_rect(Rect2((c["p"] + Vector2(0, -40)).round(), Vector2(3, 3)), Color(c["c"], maxf(0.0, 1.4 - t)))

var _onomato_t := 0
var _mg_atual: Control = null
## Palavra de efeito pastelão que salta na tela (ligada aos sons em audio.gd).
func _onomato(texto: String) -> void:
	if auto: return
	var agora := Time.get_ticks_msec()
	if agora - _onomato_t < 350: return
	_onomato_t = agora
	# impacto: pausa curtinha + tremida proporcional à pancada (latido não treme)
	var forca: float = Impacto.FORCA.get(texto, 1.0)
	if forca > 0.0:
		Impacto.hit_stop(get_tree(), Impacto.pausa_de(texto))
		if state == "play": shake(1.5 + 1.5 * forca, 0.16 + 0.04 * forca)
	var base := overlay.size * Vector2(0.5, 0.38)
	if is_instance_valid(_mg_atual) and _mg_atual.has_method("onde_onomato"):   # o minigame diz onde cabe (x < 0: agora não)
		base = _mg_atual.onde_onomato()
		if base.x < 0.0: return
	if state == "play" and player and player.is_inside_tree():
		base = player.get_global_transform_with_canvas().origin + Vector2(0, -78)
	Estouro.solta(overlay, base + Vector2(randf_range(-30, 30), randf_range(-8, 8)), texto)

var _faixa: Control
var _fama_espera := ""
func _banner(top: String, title: String, salta := false) -> void:
	if auto:
		print("  BANNER: %s %s" % [top, title])
		return
	if _faixa and is_instance_valid(_faixa): _faixa.queue_free()
	var p := PanelContainer.new(); _faixa = p
	p.add_theme_stylebox_override("panel", UiTheme.tex("panel_red", 10, 14, 10, 14, 10))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(p)
	var v := VBoxContainer.new(); p.add_child(v)
	var a := UiTheme.label(top, 16, UiTheme.CREAM, 4)
	var b := UiTheme.label(title, 22, UiTheme.YELLOW, 4)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(a); v.add_child(b)
	await get_tree().process_frame
	if not is_instance_valid(p): return
	p.position = Vector2((overlay.size.x - p.size.x) / 2, -p.size.y)
	p.z_index = 20
	var tw := create_tween()
	if salta:   # nível novo: banner grande que salta no meio e depois sobe
		p.pivot_offset = p.size / 2
		p.position = ((overlay.size - p.size) / 2).round()
		p.scale = Vector2(0.2, 0.2)
		tw.tween_property(p, "scale", Vector2(1.35, 1.35), 0.22).set_trans(Tween.TRANS_BACK)
		tw.tween_property(p, "scale", Vector2(1.2, 1.2), 0.1)
		tw.tween_interval(1.3)
		tw.tween_property(p, "scale", Vector2.ONE, 0.25)
		tw.parallel().tween_property(p, "position:y", 6.0, 0.25)
		tw.tween_interval(1.2)
		tw.tween_property(p, "modulate:a", 0.0, 0.4)
		tw.tween_callback(p.queue_free)
		return
	tw.tween_property(p, "position:y", 6.0, 0.35).set_trans(Tween.TRANS_BACK)
	tw.tween_interval(2.6)
	tw.tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(p.queue_free)

## Executa um minigame (Control com sinal "finished(result)").
func run_minigame(mg: Control) -> Dictionary:
	# estado do personagem (bebida, ressaca, fome) chega no minigame
	var sem = story.semana if story else null
	if GS.step == "semana" and sem:
		GS.setf("mg_bebado", sem.nivel_bebado(GS.current))
		GS.setf("mg_handicap", sem.handicap(GS.current))
		if sem.ressaca(GS.current) > 0: GS.toast.emit("De ressaca: tá tudo mais difícil hoje", "loss")
		elif sem.barriga(GS.current) == 0 and GS.current != "osvaldo": GS.toast.emit("Com fome: a mão treme", "loss")
	else:
		GS.setf("mg_bebado", 0); GS.setf("mg_handicap", 0.0)
	var causo: Dictionary = GS.f("causo", {})      # Causo do Dia: dificuldade igual pra todo mundo
	state = "busy"
	touch.release_all()
	touch.hide()
	if auto or demo or Pc.foto():
		mg.set("autoplay", true)
	# curva de dificuldade: cada vez que joga o mesmo minigame fica um pouco mais difícil (até 4 vezes)
	var mk: String = str(mg.get_script().resource_path).get_file().get_basename()
	var vezes: int = int(GS.f("mgv_" + mk, 0))
	# progressão gradual: na 1ª vez o minigame vem explicado, mais fácil e sem surpresa no meio
	var hc: float = float(GS.f("mg_handicap", 0.0)) + 0.12 * mini(vezes, 4)
	if vezes == 0: hc -= 0.6
	if not causo.is_empty(): hc = float(causo["hc"]); GS.setf("mg_bebado", int(causo["beb"]))
	GS.setf("mg_handicap", hc)
	if vezes == 0 and not auto and not demo and MG_PRIMEIRA.has(mk):
		await _mg_primeira(mk)
	overlay.add_child(mg); _mg_atual = mg
	Poderes.poe_olho(self, mg, mk)
	if not auto and vezes > 0: _mg_surpresa(mg, mk)
	var r: Dictionary = await mg.finished
	_mg_atual = null; mg.queue_free()
	touch.show()
	GS.setf("mgv_" + mk, vezes + 1)
	r = await Poderes.depois(self, mk, r)
	if GS.demo_jogo: story.Demo.placar(mk, r)
	elif not auto: _mg_recorde(mk, r)
	MO.dopamina(self, mk, r)
	return r

## Primeira vez de cada minigame: nome, como se joga (o gesto) e o aviso de que hoje está mais fácil.
const MG_PRIMEIRA := {
	"sinuca": ["SINUCA", "Puxe o dedo pra TRÁS, como estilingue, e SOLTE. A direção do puxão é a mira; a força certa é a faixa verde. Puxou demais, a bola pula da mesa."],
	"penalti": ["PÊNALTI", "DESLIZE o dedo da bola pro canto do gol. Deslize rápido, a bola sobe; faça uma curva, ela sai com efeito."],
	"conserto": ["CONSERTO", "Dois polegares! O ESQUERDO segura o motor: mantenha o ponteiro no verde. O DIREITO puxa a chave. Fora do verde esquenta e estoura: tampe os dois furos. No fim, segure a CHAVE e bombeie o ACELERADOR."],
	"brasa": ["CHURRASQUINHO", "SEGURE o espeto com um dedo e toque com o OUTRO dedo pra virar. No ponto dos dois lados, arraste pro prato. O Fiado apareceu? Toque nele. Queimou? Dá pra ele."],
	"fuga": ["FUGA", "O Adilson corre pro seu dedo. Solte em cima de um esconderijo pra se esconder. Pegue suas 3 coisas fora da luz da lanterna e saia pela ESQUERDA."],
	"pensao": ["VIRA PAISAGEM", "O sargento tá entrando! Escolha rápido um disfarce que COMBINE com o lugar. Quando a mosca pousar no nariz, TOQUE no verde pra não se mexer."],
	"apartar": ["APARTAR BRIGA", "Um polegar de cada lado SEGURA os brigões, mas cansa o braço. Quem armar o soco, TOQUE quando o anel ficar verde: ele cai sentado. Cadeira voando? Toque nela."],
	"balcao": ["BALCÃO", "O balão mostra o pedido. Toque no isopor, na pinga, na estufa ou na churrasqueira, faça o gesto e ARRASTE até o freguês. Garrafa: arraste pra BAIXO pra virar e solte na linha verde."],
	"atendimento": ["ATENDIMENTO", "Prepare o que está no balão e ARRASTE até o freguês antes da barrinha dele acabar. Espeto: toque quando gritar VIRA."],
	"bingo": ["BINGO DO PADRE", "O Padre canta a pedra. Se ela estiver na sua cartela, toque nela."],
	"buzios": ["BÚZIOS", "A Dona Zuleide joga as conchas na peneira e elas falam numa ordem. Guarde a ordem e toque nelas igual."],
	"caminho_casa": ["CAMINHO DE CASA", "Leve o Genivaldo pela sarjeta. Toque nos botões pra escorar ele quando pender."],
	"danca": ["BAILE", "Toque o lado do passo quando ele chegar no pé. Os outros passos aparecem um por vez."],
	"bancada": ["BANCADA DA GAMBIARRA", "Dois dedos! Um SEGURA a carcaça, senão ela foge. O outro ARRASTA a peça, que vem balançando: SOLTE no encaixe quando ela ficar reta (verde). Torto também encaixa... e vira defeito."],
	"chefe_beto": ["BETO DO ROLO", "Três fases. 1: toque na cláusula com pegadinha. 2: rebata as capinhas e deixe os copos passarem. 3: escolha uma verdade e jogue quando o anel ficar VERDE."],
	"cobrador": ["FUGA DO CARNÊ", "Os polegares são as pernas: ESQUERDA, DIREITA, ESQUERDA, DIREITA. Repetiu a mesma perna, tropeça. DESLIZE PRA CIMA pra pular o que tiver na calçada."],
	"grau": ["GRAU COM A MARMITA", "SEGURE o polegar direito pra empinar e SOLTE pra descer: fique no VERDE. Lombada se passa com a roda no alto. Gato na frente? BUZINA no polegar esquerdo."],
	"bandeja": ["BANDEJA DO SAMBA", "Cada polegar é uma mão do Osvaldo: deslize pra CIMA e pra BAIXO e deixe a bandeja reta. Apareceu a mão do Genivaldo? LEVANTE as duas."],
	"chorar": ["CHORAR A CARTA", "Com a direita, PUXE o 7 pro lado, devagar, pra ver a carta de trás. Alguém espiou? SEGURE a esquerda pra TAPAR. Depois decida: truco ou correr."],
	"pneu": ["PNEU NA LADEIRA", "Polegar ESQUERDO: sobe e desce pra bombear o macaco, e não deixe ele baixar. Polegar DIREITO: gire em CÍRCULO pra soltar e apertar. Parafuso caiu? TOQUE nele."],
	"massa": ["MASSA NA PAREDE", "PUXE o dedo pra cima e SOLTE: quanto mais longo, mais alto a massa vai. Cubra os tijolos. Depois passe a régua: os DOIS polegares descem JUNTOS."],
	"moeda": ["DOBRO OU NADA", "Escolha cara ou coroa, DESLIZE o dedo pra girar a moeda e BATA A MÃO quando o seu lado estiver de frente. Demorou demais, ela deita e é do Nelsinho."],
	"lupa": ["LUPA NO TICO", "ARRASTE a lupa pelo produto e leia os papeizinhos. O papel desmente o que o Tico falou? Toque em APONTAR e o preço cai. Mas se apontar coisa certa, ele perde a paciência."],
	"desculpa": ["DESCULPA DO TONHÃO", "Escolha o que o Tonhão vai dizer e veja a cara do cliente. Quando ele encarar, toque nas gotas de suor antes que repare. Desculpa repetida ele lembra!"],
	"espetinho": ["ESPETINHO", "SEGURE pra andar. Na mesa, PARE, faça carinha de coitado e TOQUE quando a mão do Genivaldo descer. No prato, vá quando o Cícero virar de costas e pare se ele olhar."],
	"goleiro": ["GOLEIRO", "ARRASTE o dedo e bote a cara do Genivaldo na frente da bola."],
	"equilibra": ["CERVEJA NA CABEÇA", "ARRASTE o dedo pra deixar o Adilson bem embaixo da pilha. Torceu demais, cai garrafa. E garrafa quebrada sai do seu bolso."],
	"vassourada": ["VASSOURADA", "ARRASTE o dedo pra correr com o Osvaldo. Perto do Naldo ele bate sozinho, e o Naldo voa pro lado contrário: mande ele pela PORTA antes da música acabar."],
	"janela": ["OLHO NA JANELA", "SEGURE o dedo pra abrir a cortina e leve o binóculo até quem tá FALANDO. Alguém olhou pra janela? SOLTE! O que você perder, a Dona Cotinha entende tudo errado."],
	"laco": ["LAÇO DO CÍCERO", "GIRE o dedo em círculo: quanto mais gira, mais longe o laço vai. SOLTE com o aro em cima da galinha e DESLIZE pra puxar. O Fiado não!"],
	"passinho": ["PASSINHO DO RUBÃO", "O Rubão mostra os passos e você repete DE CABEÇA, na mesma ordem. Cada passo é um gesto: toque, deslize, esfregue ou segure."],
	"tijolo": ["OBRA", "Toque na tela pra soltar o tijolo bem em cima da fiada de baixo."],
	"truco": ["TRUCO", "Cada mão tem até 3 rodadas: a carta maior ganha, e quem fizer 2 leva o ponto. Ganhou as duas primeiras? Acabou, nem tem a 3ª. Mão boa, peça TRUCO; mão fraca, corra."],
}
func _mg_primeira(mk: String) -> void:
	var info: Array = MG_PRIMEIRA[mk]
	state = "busy"
	touch.release_all()
	var root := Control.new(); root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(root)
	var bg := ColorRect.new(); bg.color = Color(0, 0, 0, 0.78); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); root.add_child(bg)
	var v := VBoxContainer.new(); v.anchor_left = 0.1; v.anchor_right = 0.9; v.anchor_top = 0.22; v.anchor_bottom = 0.9
	v.add_theme_constant_override("separation", 8); root.add_child(v)
	var a := UiTheme.label("PRIMEIRA VEZ", 15, UiTheme.YELLOW, 3)
	var b := UiTheme.label(String(info[0]), 22, UiTheme.CREAM, 4)
	var c := UiTheme.label(Pc.como(mk, String(info[1])), 17, UiTheme.CREAM, 4); c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var d := UiTheme.label(Pc.t("Hoje tá mais fácil, pra pegar o jeito. Toque pra começar." if (GS.f("causo", {}) as Dictionary).is_empty() else "Tá valendo. Toque pra começar."), 15, UiTheme.GREEN, 4); d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for x in [a, b, c, d]: v.add_child(x)
	root.modulate.a = 0.0
	var tw := create_tween(); tw.tween_property(root, "modulate:a", 1.0, 0.3)
	Sfx.play("tumtss", -8)
	await get_tree().create_timer(0.5).timeout
	var done := [false]
	root.gui_input.connect(func(e: InputEvent):
		if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed: done[0] = true)
	while not done[0]:
		if Input.is_action_just_pressed("ui_interact") or Input.is_action_just_pressed("ui_accept"): break
		await get_tree().process_frame
	var tw2 := create_tween(); tw2.tween_property(root, "modulate:a", 0.0, 0.2)
	await tw2.finished
	root.queue_free()

## Surpresa no meio do minigame: alguém do bairro atrapalha (só piada, não trava o jogo).
const MG_SURPRESAS := {
	"atendimento": ["O Fiado pulou no balcão e lambeu o copo do Firmino!", "O Genivaldo pediu 'a de sempre'. Ninguém sabe qual é."],
	"tijolo": ["A betoneira do Vardeci engasgou e soltou um peido de cimento!", "O Vardeci gritou da rede: 'TÁ TORTO, PATRÃO!'"],
	"truco": ["O Zé Maria grita do balcão: 'Ô Firmino, tu joga com a mão ou com o pé?'", "A Dona Cotinha espiou tuas cartas pela janela. Já contou pro bairro."],
	"espetinho": ["O carro do ovo passou e todo mundo virou pra ver o preço!", "O Cícero espirrou e o espeto quase caiu!"],
	"sinuca": ["O Genivaldo encostou na mesa bem na hora da tacada!", "A Bira FM tocou a música da ex do Nelsinho. Ele ficou abalado."],
	"conserto": ["O Fiado sumiu com a chave 13 de novo!", "O cliente pergunta pela quinta vez: 'vai demorar?'"],
	"danca": ["O Naldo trocou pra sofrência no meio da música!", "O fio da caixa de som tá bem no meio da pista..."],
	"fuga": ["O Genivaldo ronca alto. Será que ajuda ou atrapalha?", "O Firmino gritou TRUCO só pra distrair!"],
	"brasa": ["Ventou e a fumaça foi toda pra cara do freguês!", "O Fiado tá de olho no espeto mais gordo."],
	"caminho_casa": ["Um carro do ovo passa buzinando: 'OLHA O OVO!'", "A vizinha acendeu a luz da varanda. Disfarça!"],
}
func _mg_surpresa(mg: Node, mk: String) -> void:
	var L: Array = MG_SURPRESAS.get(mk, [])
	if L.is_empty() or randf() > 0.55: return
	await get_tree().create_timer(randf_range(5.0, 9.0)).timeout
	if not is_instance_valid(mg) or not mg.is_inside_tree(): return
	Sfx.play("ooh", -6)
	_banner("SURPRESA!", L[randi() % L.size()])

## Recorde por minigame (mostrado quando bate).
func _mg_recorde(mk: String, r: Dictionary) -> void:
	var sc := 0.0
	for k in ["money", "pontos", "score", "got", "served", "dist", "ok", "me"]:
		if r.has(k): sc = float(r[k]); break
	if sc <= 0.0: return
	var best: float = float(GS.f("mgr_" + mk, 0.0))
	if sc > best:
		GS.setf("mgr_" + mk, sc)
		if best > 0.0: GS.toast.emit("NOVO RECORDE! (antes: %s)" % str(snappedf(best, 0.01)), "level")
	else:
		GS.toast.emit("Recorde: %s" % str(snappedf(best, 0.01)), "xp")
