extends Node
## Testes de regressão (20/12/2026): cada bug ou regra de sensação de jogo corrigida ganha um teste aqui.
## Rodar: godot --headless --path . res://tests/regressao.tscn   (sai com o número de falhas)

var falhas := 0

func ok(cond: bool, nome: String) -> void:
	print(("  OK   " if cond else "  FALHOU ") + nome)
	if not cond: falhas += 1

class PalcoFalso extends Node:
	var auto := false
	var leve := false
	var map_id := "bar"
	var map_data := {}
	var npcs := {}
	var player: Node2D = null
## cenário vivo (31/12): fregueses por peças, panos e o lugar reservado de quem tem nome
func _cenario() -> void:
	GS.new_game(); GS.step = "semana"
	for h in [600, 900, 1200]:
		for mp in ["bar", "rua"]:
			GS.minutes = h
			var f := PalcoFalso.new(); add_child(f); f.map_id = mp; f.map_data = Maps.build(mp); f.add_child(f.map_data["node"])
			Panos.poe(f); Freguesia.poe(f)
			var g: Array = f.map_data["node"].get_node("freguesia").gente
			var ids := {}
			for q in g: ids[q.cab * 9 + q.corpo * 3 + q.camisa] = true
			ok(ids.size() == g.size(), "fregueses: ninguém repetido (%s %dh, %d pessoas)" % [mp, h / 60, g.size()])
			var livre := true      # ninguém parado em cima de porta, chegada ou coisa de mexer
			var L: Array = f.map_data["spots"].map(func(x): return x["pos"]) + f.map_data["spawns"].values() + f.map_data["exits"].map(func(x): return x["rect"].get_center())
			for q in g: for v in L: if q.position.distance_to(v) < 26.0: livre = false; print("    perto demais: ", q.position, " ", v)
			ok(livre, "fregueses: não barram porta nem coisa de mexer (%s %dh)" % [mp, h / 60])
			if h == 1200 and mp == "bar":
				ok(g.size() == Freguesia.lugares("bar").size(), "fregueses: de noite o bar enche")
				var a := Actor0.new(); a.position = g[0].position; f.map_data["ysort"].add_child(a); f.npcs["x"] = a
				f.map_data["node"].get_node("freguesia")._vez(true)
				ok(g[0].modulate.a == 0.0 and g[1].modulate.a == 1.0, "fregueses: personagem com nome chega e o figurante sai do lugar")
				a.position = g[0].position - Vector2(0, 30); g[0].saiu = false; g[0].modulate.a = 1.0; f.map_data["node"].get_node("freguesia")._vez(true)
				ok(g[0].modulate.a == 0.0, "fregueses: não tapam quem tem nome e está logo atrás")
				Freguesia.metade(f); Panos.para(f)
				ok(g.filter(func(q): return q.fora).size() == g.size() / 2 and f.map_data["node"].get_node("toalha").material == null, "modo leve: metade dos fregueses e panos parados")
				ok(f.map_data["node"].has_node("toalha"), "toalha na mesa do bar")
			f.free()
class Actor0 extends Node2D: pass

func _ready() -> void:
	print("== testes de regressão ==")
	# 1) som com tom variado e onomatopeia ligada ao efeito
	var palavras := []
	Sfx.onomato.connect(func(t): palavras.append(t))
	Sfx.play("soco_mesa")
	var tom_ok := false
	for p in Sfx.sfx_pool:
		if p.playing: tom_ok = p.pitch_scale >= 0.93 and p.pitch_scale <= 1.07
	ok(tom_ok, "efeito toca com tom entre 0,93 e 1,07")
	ok(palavras.has("TUM!"), "soco na mesa solta a onomatopeia TUM!")
	for k in Sfx.ONOMATO:
		ok(ResourceLoader.exists("res://assets/audio/sfx/%s.ogg" % k), "som da onomatopeia existe: " + k)
	# 2) barras presas nos limites
	var pid := "adilson"
	GS.chars[pid]["money"] = 5.0
	GS.add_money(-50.0, pid)
	ok(GS.chars[pid]["money"] == 0.0, "dinheiro do Adilson não fica negativo")
	GS.add_rep(500, pid)
	ok(GS.chars[pid]["rep"] == 100, "moral para em 100")
	GS.add_rep(-900, pid)
	ok(GS.chars[pid]["rep"] == -100, "moral para em -100")
	_cenario()
	# flow (22/12): vantagens de nível e Mutirão da Lata
	for p in ["adilson", "tonhao", "osvaldo"]:
		var todas := true
		for lv in range(2, 11): todas = todas and Vantagens.do_nivel(p, lv).size() == 3
		ok(todas, "todo nível de 2 a 10 libera uma vantagem: " + p)
	GS.new_game(); GS.step = "semana"; GS.setf("dia", 2); GS.setf("turno", 0)
	Mutirao.novo_dia()
	ok(Mutirao.hoje().is_empty(), "terça ainda não tem mutirão (uma coisa por vez)")
	GS.setf("dia", 3); Mutirao.novo_dia()
	ok(Mutirao.ORDEM.all(func(p): return not Mutirao.bico(p).is_empty()), "quarta: um bico pra cada um")
	for k in Mutirao.BICOS:
		ok(ResourceLoader.exists("res://assets/ui/mutirao/%s.png" % Mutirao.BICOS[k]["ic"]), "ícone do bico existe: " + k)
	for m in Mutirao.MELHORIAS: ok(ResourceLoader.exists("res://assets/props/bar_%s.png" % m[0]) and Maps.MELHORIA_POS.has(m[0]), "melhoria tem arte e lugar no bar: " + m[0])
	ok(Mutirao.troca("adilson") and not Mutirao.troca("tonhao"), "só uma troca de bico por dia")
	var lata0: float = float(GS.f("lata_bar", 0.0))
	ok(not Mutirao.confere("comeu pastel na praça"), "ação qualquer não conta como bico")
	for p in Mutirao.ORDEM:
		GS.current = p
		Mutirao.confere(String(Mutirao.bico(p)["feito"][0]) + " x")
	ok(Mutirao.feitos() == 3 and is_equal_approx(float(GS.f("lata_bar")) - lata0, 10.0), "três bicos põem R$ 10 na lata")
	var volta: Dictionary = JSON.parse_string(JSON.stringify(GS.f("mut_hoje")))
	GS.setf("mut_hoje", volta)
	ok(Mutirao.feitos() == 3, "o mutirão sobrevive a salvar e carregar")
	GS.chars["adilson"]["level"] = 5
	ok(is_equal_approx(Vantagens.soma("adilson", "desconto"), 0.10) and Vantagens.soma("adilson", "acao") == 1.0 and Vantagens.tem("adilson", "aposta"), "nível 5 do Adilson: desconto, aposta e +1 ação")
	GS.new_game()
	# Meu Lugar no Bar (25/12): status por tempo de jogo
	Lugar.teste = true; Lugar.carrega()
	ok(Lugar.nivel_de(599) == 0 and Lugar.nivel_de(600) == 1 and Lugar.nivel_de(1800) == 2 and Lugar.nivel_de(99999999) == Lugar.NIVEIS.size() - 1, "lugar: sobe aos 10 min, 30 min e para no último")
	for i in range(1, Lugar.NIVEIS.size()): ok(ResourceLoader.exists("res://assets/ui/lugar/lugar_%d.png" % i), "lugar: tem arte do nível %d" % i)
	var fm = _FalsoMain.new(); var rl = Lugar.Relogio.new(); rl.M = fm
	Lugar.seg = 0.0; Lugar.visto = 0
	for i in 200: rl.passo(1.0)
	ok(Lugar.seg <= Lugar.PARADO and Lugar.seg > 40.0, "lugar: sem tocar na tela o relógio para")
	fm.state = "title"; rl.parado = 0.0; var sg := Lugar.seg; rl.passo(1.0)
	ok(is_equal_approx(sg, Lugar.seg), "lugar: na tela de título não conta")
	fm.state = "busy"
	for i in 700: rl.parado = 0.0; rl.passo(1.0)
	ok(Lugar.nivel() == 1 and Lugar.visto == 0, "lugar: em cena conta o tempo, mas o cartão espera")
	GS.new_game()
	ok(Lugar.seg > 600.0, "lugar: jogo novo não apaga o tempo de boteco")
	rl.free(); Lugar.seg = 0.0
	# 3) conserto: segura com a esquerda, puxa com a direita (agulha no verde aperta; fora dele esquenta)
	var C = load("res://scripts/minigames/conserto.gd")
	var mg = C.new("teste", 3, 3)
	add_child(mg); mg.set_process(false)
	for i in 8:
		mg.agulha = mg.verde; mg._puxa_t = 1.0; mg._puxa()
	ok(mg.hits == 1 and mg.tries == 1, "conserto: puxar com a agulha no verde aperta a porca")
	var q0: float = mg.calor
	mg.agulha = 1.0; mg._puxa_t = 1.0; mg._puxa()
	ok(mg.calor > q0 and mg.hits == 1, "conserto: puxar forçando demais esquenta o motor")
	mg.calor = 0.95; mg.agulha = 1.0; mg._puxa_t = 1.0; mg._puxa(); mg._passo(1.0 / 60.0)
	ok(mg.fase == "boom" and mg.tries == 2, "conserto: ferveu, estourou")
	for i in 90: mg._passo(1.0 / 60.0)
	ok(mg.fase == "furos", "conserto: depois do estouro aparecem os dois furos")
	mg.seg_e = true
	for i in 120: mg._passo(1.0 / 60.0)
	ok(mg.fase == "furos", "conserto: um polegar só não tapa os dois furos")
	mg.seg_d = true
	for i in 100: mg._passo(1.0 / 60.0)
	ok(mg.fase == "porca" and mg.calor < 0.5, "conserto: os dois polegares juntos remendam")
	mg.queue_free()
	for cfg in [["Regular o carburador", 3], ["Abrir o distribuidor do Del Rey", 3]]:
		var mr = C.new(cfg[0], cfg[1], 3); add_child(mr); mr.set_process(false); mr.autoplay = true
		var qr := 0
		while not mr.done and qr < 60 * 120: mr._passo(1.0 / 60.0); qr += 1
		print("  conserto robô: ", cfg[0], " ", mr.hits, "/3 em ", qr / 60.0, " s, estouros ", mr.booms)
		ok(mr.done and mr.hits == 3, "conserto: o robô termina (%s)" % cfg[0]); mr.queue_free()
	# 3b) sinuca: o estilingue — puxão pra trás no rumo certo e força média encaçapa
	var S = load("res://scripts/minigames/sinuca.gd")
	var sn = S.new("Teste", 0.0, 3, "R$ 1")
	add_child(sn)
	await get_tree().process_frame
	await get_tree().process_frame
	var ideal: Vector2 = (sn.ball - sn.cue).normalized()
	var pmax := maxf(120.0, sn._table.size.y * 0.55)
	sn._drag_de = Vector2(300, 300); sn._drag_ate = sn._drag_de - ideal * pmax * 0.65
	sn._calc_drag()
	ok(absf(sn.aim_err) < 0.05 and absf(sn.power - 0.65) < 0.02, "puxar pra trás do taco mira na caçapa com a força do puxão")
	sn._drag_ate = sn._drag_de - ideal * pmax * 1.3
	sn._calc_drag()
	ok(sn.power > 1.05, "puxar demais passa da força (bola pula da mesa)")
	sn.queue_free()
	# 3c) pênalti: deslize pra cima e pra direita vai no canto direito; devagar = rasteira
	var P = load("res://scripts/minigames/penalti.gd")
	var pn = P.new(2)
	add_child(pn)
	await get_tree().process_frame
	await get_tree().process_frame
	pn._rastro = PackedVector2Array([pn._b0, pn._b0 + Vector2(60, -100), pn._b0 + Vector2(120, -200)])
	pn._rastro_t0 = Time.get_ticks_msec() - 900
	pn._le_deslize()
	ok(pn.fase == "voo" and pn.mx > 0.55 and pn.my < 0.3, "deslize devagar pra direita = rasteira no canto direito")
	pn.queue_free()
	# 3d) brasa: um dedo segura, o outro vira; no prato só entra espeto no ponto; queimado vai pro Fiado
	var BrG = load("res://scripts/minigames/brasa.gd")
	var bg = BrG.new(8, 3)
	add_child(bg); bg.size = Vector2(854, 394); bg.set_process(false)
	var up0: int = bg.sk[0]["up"]
	var cabo = func(i): return bg._slot(i).get_center() + Vector2(0, 40)
	bg._dedo(7, Vector2(800, 250), true)
	ok(bg.sk[0]["up"] == up0, "brasa: segundo dedo sem segurar nada não vira")
	bg._dedo(0, cabo.call(0), true); bg._dedo(1, Vector2(800, 250), true); bg._dedo(1, Vector2(800, 250), false)
	ok(bg.sk[0]["up"] != up0 and bg.seg_i == 0, "brasa: segurar com um dedo e tocar com o outro vira")
	bg._arrasta(0, bg._img(Vector2(150, 334))); bg._dedo(0, Vector2.ZERO, false)
	ok(bg.served == 0 and bg.seg_i == -1, "brasa: espeto cru não entra no prato e volta pra grelha")
	bg.sk[2]["a"] = 1.0; bg.sk[2]["b"] = 1.0
	bg._dedo(0, cabo.call(2), true); bg._arrasta(0, bg._img(Vector2(150, 334))); bg._dedo(0, Vector2.ZERO, false)
	ok(bg.served == 1, "brasa: arrastar o espeto no ponto pro prato serve")
	bg.sk[1]["a"] = 2.0; bg.cao = {"est": "quer", "t": 0.0, "dur": 3.0, "x": bg._cx(1), "vis": 1.0, "i": 3, "carvao": false}
	bg._dedo(0, cabo.call(1), true); bg._arrasta(0, bg._cao_rect().get_center()); bg._dedo(0, Vector2.ZERO, false)
	ok(bg.cao["est"] == "come" and bg._fiado_tome == 0 and bg.burnt == 1, "brasa: queimado vai pro Fiado e ele sossega")
	bg.queue_free()
	# 4) cada personagem respira no seu tempo
	var A = load("res://scripts/actor.gd")
	var a1 = A.new(); var a2 = A.new()
	ok(a1.bob_t != a2.bob_t or a1.bob_per != a2.bob_per, "dois personagens não respiram juntos")
	a1.free(); a2.free()
	# 5) impacto: a pancada congela o jogo um instante e o tempo sempre volta ao normal
	ok(Impacto.pausa_de("KABUM!") > Impacto.pausa_de("TUM!"), "KABUM! congela mais que TUM!")
	ok(Impacto.pausa_de("AU AU!") == 0.0, "latido não congela o jogo")
	Impacto.hit_stop(get_tree(), 0.06)
	Impacto.hit_stop(get_tree(), 0.03)
	ok(Engine.time_scale < 0.1, "no impacto o tempo do jogo quase para")
	await get_tree().create_timer(0.15, true, false, true).timeout
	ok(Engine.time_scale == 1.0, "depois do impacto o tempo volta a 1 (mesmo com dois impactos juntos)")
	# 6) recompensa com momento: o dinheiro do HUD sobe contando, não troca de uma vez
	GS.current = "adilson"; GS.chars["adilson"]["money"] = 10.0
	var hud = load("res://scripts/ui/hud.gd").new()
	add_child(hud)
	hud.refresh()
	ok(hud.money_l.text == GS.brl(10.0), "HUD mostra o dinheiro atual")
	GS.chars["adilson"]["money"] = 60.0
	hud.refresh()
	await get_tree().create_timer(0.12).timeout
	ok(hud.money_shown > 10.0 and hud.money_shown < 60.0, "ganhou grana: o valor está subindo contando (%.2f)" % hud.money_shown)
	await get_tree().create_timer(1.0).timeout
	ok(hud.money_l.text == GS.brl(60.0), "no fim mostra o valor certo")
	ok(hud.money_l.scale.is_equal_approx(Vector2.ONE), "o pulinho do valor volta ao tamanho normal")
	hud.queue_free()
	# 7) brasa do Cícero: toque um instante antes do ponto serve (toque guardado)
	var Br = load("res://scripts/minigames/brasa.gd")
	var br = Br.new(8, 3)
	add_child(br)
	br.set_process(false)
	br.sk[0] = {"a": 0.9, "b": 0.75 - 0.2 * 0.08, "up": 0, "rate": 0.2, "pop": 0.0}   # lado de baixo a 0,08 s do ponto
	br._toque(0)
	ok(br.served == 1, "brasa: tocar 0,08 s antes do ponto já serve")
	br.sk[1] = {"a": 0.9, "b": 0.3, "up": 0, "rate": 0.2, "pop": 0.0}                 # lado de baixo cru
	br._toque(1)
	ok(br.served == 1 and br.sk[1]["up"] == 1, "brasa: espetinho cru ainda vira, não serve")
	br.queue_free()
	# 8) espeto do Cícero é de carne (pedido do André 21/12): nenhum pixel verde de espeto nas artes dele
	for f in ["res://assets/chars/cicero.png", "res://assets/portraits/cicero.png", "res://assets/ui/minigames/cicero_corre.png"]:
		var img: Image = load(f).get_image()
		if img.is_compressed(): img.decompress()
		var verdes := 0
		for y in range(0, img.get_height()):
			for x in range(0, img.get_width()):
				var c: Color = img.get_pixel(x, y)
				if c.a > 0.1 and c.s > 0.35 and c.v > 0.15 and c.h > 0.17 and c.h < 0.45: verdes += 1
		ok(verdes == 0, "%s sem espeto verde (%d px verdes)" % [f.get_file(), verdes])
	# 9) toda fala com voz dos personagens novos tem o áudio gravado
	var src := FileAccess.get_file_as_string("res://scripts/semana/tiozada.gd")
	var rx := RegEx.new(); rx.compile('M\\.say\\("(\\w+)", "[^"]+", "(\\w+)"\\)')
	var faltando := []
	for m in rx.search_all(src):
		if not ResourceLoader.exists("res://assets/audio/vox/%s/%s.ogg" % [m.get_string(1), m.get_string(2)]): faltando.append(m.get_string(1) + "/" + m.get_string(2))
	for prota in ["adilson", "tonhao", "osvaldo"]:
		if not ResourceLoader.exists("res://assets/audio/vox/%s/pg_roubo.ogg" % prota): faltando.append(prota + "/pg_roubo")
	for i in load("res://scripts/semana/tiozada.gd").DESCULPAS.size():      # uma gravação por desculpa que existe
		if not ResourceLoader.exists("res://assets/audio/vox/tico/desc%d.ogg" % i): faltando.append("tico/desc%d" % i)
	ok(faltando.is_empty(), "todas as falas novas têm voz gravada %s" % str(faltando))
	# 10) o Tico tem uma desculpa diferente pra cada venda e a última compra é obrigatória
	var TZ = load("res://scripts/semana/tiozada.gd")
	ok(TZ.DESCULPAS.size() >= TZ.TICO_ITENS.size(), "Tico: uma desculpa nova por venda")
	# 10b) lupa do Tico: todo item tem 3 furos e 2 coisas certas, arte e voz de cada desculpa; o preço só cai com furo
	var LP = load("res://scripts/minigames/lupa.gd")
	for tit in TZ.TICO_ITENS:
		var tid := String(tit["id"])
		var mk: Array = LP.ITENS.get(tid, {}).get("marcas", [])
		ok(mk.size() == 5 and mk.slice(0, 3).all(func(x): return x[4]) and not mk[3][4] and not mk[4][4], "Lupa: %s tem 3 furos e 2 certas" % tid)
		ok(ResourceLoader.exists("res://assets/ui/minigames/lupa/%s.png" % tid), "Lupa: arte do %s" % tid)
		for li in 3: ok(LP.FALA[tid].size() == 3 and ResourceLoader.exists("res://assets/audio/vox/tico/lp_%s_%d.ogg" % [tid, li]), "Lupa: voz %s %d" % [tid, li])
		var perto := false
		for a in mk.size():
			for b in range(a + 1, mk.size()): if Vector2(mk[a][1], mk[a][2]).distance_to(Vector2(mk[b][1], mk[b][2])) < 30.0: perto = true
		ok(not perto, "Lupa: papeizinhos do %s não se encostam" % tid)
	for lv in ["ini0", "ini1", "err0", "err1", "err2", "pressa", "fim0", "fim3", "recusa", "volta"]: ok(ResourceLoader.exists("res://assets/audio/vox/tico/lp_%s.ogg" % lv), "Lupa: voz " + lv)
	var lp = LP.new("som", 150.0); add_child(lp); lp.size = Vector2(780, 360); lp._mede()
	lp._expl = false; lp._pos = lp._onde(0); lp._aponta(); lp._expl = false; lp._pos = lp._onde(3); lp._aponta(); lp._expl = false; lp._pos = lp._onde(0); lp._aponta()
	ok(lp.achados == [0] and lp.erros == 1 and lp.preco == TZ.preco_lupa(150.0, 1), "Lupa: furo baixa o preço, coisa certa não, repetir não conta")
	for pi in 5:
		var pp: Vector2 = lp._onde(pi); lp._leva(pp); ok(lp._alvo.distance_to(pp) < 1.0 and pp.y > 40.0 and pp.y < 360.0, "Lupa: dá pra chegar no papel %d" % pi)
	lp._ja = []; lp.achados = []; lp.erros = 0; lp.preco = 100.0; lp.done = false; lp._expl = false; lp._pos = lp._onde(1); lp._alvo = lp._pos
	var tq := InputEventScreenTouch.new(); tq.pressed = true; tq.position = lp._bt_ap; var mq := InputEventMouseButton.new(); mq.pressed = true; mq.button_index = MOUSE_BUTTON_LEFT; mq.device = InputEvent.DEVICE_ID_EMULATION; mq.position = lp._bt_ap
	lp._est.clear(); lp._gui_input(mq); lp._gui_input(tq)
	ok(lp._ja == [1] and lp._est.size() == 1, "Lupa: um toque conta uma vez só")
	lp._pos = lp._onde(0); lp._aponta(); ok(lp._ja == [1], "Lupa: não corta o Tico no meio da explicação")
	lp._expl = false; lp._pos = lp._onde(3); lp._aponta(); lp._expl = false; lp._pos = lp._onde(4); lp._aponta(); ok(lp.done and lp.achados.size() == 1, "Lupa: no segundo erro ele guarda o bagulho")
	lp.queue_free()
	# 10d) bancada do Beto e dobro ou nada: vozes, regras e partidas até o fim
	var BC = load("res://scripts/minigames/bancada.gd"); var MD = load("res://scripts/minigames/moeda.gd")
	var vz := [["beto", "gb_bico"], ["beto", "gb_oi"], ["beto", "gb_ok0"], ["beto", "gb_ok1"], ["beto", "gb_dev"], ["beto", "gb_quente"], ["beto", "gb_foge"], ["beto", "gb_fim"], ["nelsinho", "dn_chama"]]
	for pc in BC.PECAS: vz.append(["beto", "gb_d_" + pc])
	for fr in BC.FREGUES: vz.append([fr, "gf_ok"]); vz.append([fr, "gf_ruim"])
	for kf in MD.F: vz.append(["nelsinho", MD.F[kf][1]])
	var mudas_bm := vz.filter(func(x): return not ResourceLoader.exists("res://assets/audio/vox/%s/%s.ogg" % x))
	ok(mudas_bm.is_empty(), "Beto e Nelsinho: todas as falas gravadas %s" % str(mudas_bm))
	var bc = BC.new(3); add_child(bc); bc.size = Vector2(780, 360); bc._mede(); bc.fase = "monta"; bc._foge = 0.0; bc.seg_e = true
	bc.arrasta = true; bc.pos = bc._encaixe("bateria"); bc.ang = 0.05; bc._solta(); ok(bc.perfeitos == 1 and bc.atual() == "tela", "Bancada: peça reta encaixa certo")
	bc.arrasta = true; bc.pos = bc._encaixe("tela"); bc._foge = 1.0; bc.pos = bc._encaixe("tela"); bc.ang = 0.0; bc._solta(); ok(bc.atual() == "tela", "Bancada: sem segurar a carcaça, escorrega")
	bc._foge = 0.0; bc.arrasta = true; bc.pos = bc._encaixe("tela"); bc.ang = 0.6; bc._solta(); ok(bc.defeitos == ["tela"] and bc.fase == "fecha", "Bancada: torta encaixa e vira defeito")
	bc.queue_free()
	var md = MD.new(5.0); add_child(md); md.size = Vector2(780, 360); md._escolhe(0); md._gira(1.0); md.t = 1.0; md.gir = 0.1; md._hist = []; md._bate(); md._confere()
	ok(md.valor == 10.0 and md.fase == "ganhou", "Moeda: bateu na sua face, dobrou")
	md._decide(true); ok(md.rodada == 1 and md.tem_fiado(), "Moeda: na segunda o Fiado quer a nota")
	md._escolhe(1); md._gira(1.0); md.segura = false
	for q in 40: md._girando(0.05)
	ok(md.como == "fiado", "Moeda: largou a nota, o Fiado comeu")
	md.queue_free()
	for semente in 6:
		seed(semente)
		for pj in [BC.new(3), MD.new(5.0)]:
			pj.autoplay = true; add_child(pj); pj.size = Vector2(780, 360); var res := []; pj.finished.connect(func(x): res.append(x))
			for q in 6000:
				if not res.is_empty(): break
				pj._process(0.05)
			ok(res.size() == 1, "Bancada/moeda: partida %d chega ao fim (%s)" % [semente, str(res)]); pj.queue_free()
	# 10e) lote de dedo: cobrador, grau, bandeja e chorar a carta
	var L2 := {}
	for nm in ["cobrador", "grau", "bandeja", "chorar", "pneu", "massa"]: L2[nm] = load("res://scripts/minigames/%s.gd" % nm)
	var cb = L2["cobrador"].new(); add_child(cb); cb.size = Vector2(780, 360); cb.fase = "corre"; cb._t = 1.0
	cb._perna(0); cb._t = 1.2; cb._perna(1); var v2: float = cb.v; cb._t = 1.4; cb._perna(1); ok(v2 > 1.5 and cb.v < v2, "Cobrador: trocar de perna acelera, repetir tropeça")
	cb._pula(); ok(cb.ar >= 0.0, "Cobrador: pula"); cb.queue_free()
	var gr = L2["grau"].new(); add_child(gr); gr.size = Vector2(780, 360); gr.fase = "vai"; gr.segura = true
	for q in 200:
		if gr.fase == "tombo": break
		gr._anda(0.03)
	ok(gr.tombos == 1 and gr.marmitas == 2, "Grau: segurar demais vira a moto e perde marmita"); gr.queue_free()
	var bj = L2["bandeja"].new(); add_child(bj); bj.size = Vector2(780, 360); bj.fase = "anda"; bj.ev = []
	for q in 60: bj._fisica(0.05)
	ok(bj.vivos() == 6, "Bandeja reta: nenhum copo anda"); bj.mao = [0.9, 0.2]
	for q in 120: bj._fisica(0.05)
	ok(bj.vivos() == 0, "Bandeja torta: caem todos"); bj.queue_free()
	var ch = L2["chorar"].new(); add_child(ch); ch.size = Vector2(780, 360); ch.minha = 9; ch.visto = 0.0; ch._decide(true); ok(ch.pontos == 3 and ch.dele < ch.minha, "Chorar: escondeu a boa e pediu truco, +3")
	ch.pontos = 0; ch.minha = 1; ch.visto = 0.9; ch._decide(true); ok(ch.pontos == -3 and ch.dele > ch.minha, "Chorar: viram a carta ruim, -3"); ch.queue_free()
	var pnl = L2["pneu"].new(); add_child(pnl); pnl.size = Vector2(780, 360); pnl.fase = "sobe"; pnl.alto = 1.0; pnl._passo(0.01)
	for q in 130: pnl._gira_por(0.4)
	ok(pnl.fase == "tira" and not pnl.fuga.is_empty(), "Pneu: girar em círculo solta os quatro e um escapa")
	pnl.fase = "solta"; pnl.alto = 0.004; pnl._passo(0.05); pnl._passo(0.05); pnl._passo(0.05); ok(pnl.quedas == 1, "Pneu: macaco sem bombear desaba"); pnl.queue_free()
	var mz = L2["massa"].new(); add_child(mz); mz.size = Vector2(780, 360); mz._monta(); mz.fase = "joga"; mz._bate(Vector2(200, 150)); ok(mz.cobertura() > 0.03, "Massa: o que gruda cobre a parede")
	mz.vd = {"t": 1.0, "dur": 3.0, "massa": false}; mz._bate(mz._janela().get_center()); ok(mz.zoio == 1, "Massa: na janela acerta o Vardeci"); mz.queue_free()
	for semente in 5:
		seed(semente)
		for nm2 in L2:
			var pj2 = L2[nm2].new(); pj2.autoplay = true; add_child(pj2); pj2.size = Vector2(780, 360); var rs := []; pj2.finished.connect(func(x): rs.append(x))
			for q in 6000:
				if not rs.is_empty(): break
				pj2._process(0.05)
			ok(rs.size() == 1, "Lote de dedo: %s %d chega ao fim (%s)" % [nm2, semente, str(rs)]); pj2.queue_free()
	# 10c) vira paisagem: cada lugar tem um disfarce, arte e voz de tudo; combinar desconfia menos; tocar fora da hora é se mexer
	var PS = load("res://scripts/minigames/pensao.gd")
	var ds := []
	for pl in PS.LUGARES: ds.append(PS.LUGARES[pl]["d"])
	ds.sort(); var dk: Array = PS.DISF.keys(); dk.sort()
	ok(ds == dk, "Paisagem: um lugar certo pra cada disfarce")
	for dq in PS.DISF:
		ok(load("res://assets/ui/minigames/paisagem/%s.png" % dq).get_size() == Vector2(1760, 208), "Paisagem: folha do %s" % dq)
		for pv in [["moreira", PS.S_PEGA[dq][1]], ["adilson", PS.A_GRITO[dq][1]], ["adilson", PS.A_PENSA[dq][1]]]: ok(ResourceLoader.exists("res://assets/audio/vox/%s/%s.ogg" % pv), "Paisagem: voz %s/%s" % pv)
	for pf in [PS.S_QUEPE, PS.S_ESTRANHO, PS.S_NORMAL, PS.S_SUOU, PS.S_VOLTA[0], PS.S_VOLTA[1], PS.S_ENTRA, PS.S_ACHOU]: ok(ResourceLoader.exists("res://assets/audio/vox/moreira/%s.ogg" % pf[1]), "Paisagem: voz " + pf[1])
	for pa in PS.AJUDA: ok(ResourceLoader.exists("res://assets/audio/vox/%s/%s.ogg" % [pa, PS.AJUDA[pa]["f"][1]]), "Paisagem: ajuda do " + pa)
	var ps = PS.new(); add_child(ps); ps.size = Vector2(780, 360); ps.volta = 2; ps.usados = []; ps._comeca()
	ps._escolhe(ps.cartas.find("altar")); ok(ps.cartas.has("santo") and ps.cartas.size() == 3, "Paisagem: o disfarce certo sempre está nos cartões")
	ps._escolhe(ps.cartas.find("santo")); ps._escolhe(ps.cartas.find(0)); var bom: float = ps.desconfia
	ps._comeca(); ps._escolhe(ps.cartas.find("telefone")); var er: int = 0 if ps.cartas[0] != "abajur" else 1
	ps._escolhe(er); ps._escolhe(ps.cartas.find(1)); ok(ps.desconfia > bom + 40.0, "Paisagem: disfarce e pose errados desconfiam mais")
	ps.fase = "encara"; ps.desconfia = 10.0; ps.coceira = {"tipo": "mosca", "p": 0.8, "dur": 2.0}; ps._toca(Vector2(300, 200)); ok(ps.acertos == 1 and ps.desconfia < 10.0, "Paisagem: tocar no verde segura")
	ps.coceira = {"tipo": "mosca", "p": 0.2, "dur": 2.0}; ps._toca(Vector2(300, 200)); ok(ps.falhas == 1 and ps.desconfia > 15.0, "Paisagem: tocar antes da hora é se mexer")
	ps.desconfia = 60.0; ps._ajuda(); ok(ps.distrai > 0.0 and ps.desconfia < 40.0, "Paisagem: o copo quebrado distrai")
	ps.distrai = 0.0; ps.desconfia = 101.0; ps._confere(); ok(ps.fase == "pega", "Paisagem: desconfiança cheia, ele vem pegar")
	ps.volta = 0; ps.fase = "encara"; ps.desconfia = 150.0; ps._confere(); ok(ps.fase == "encara", "Paisagem: a primeira volta só ensina")
	ps.queue_free()
	for semente in 6:      # joga sozinho até o fim, sem travar
		seed(semente); var pj = PS.new(); pj.autoplay = true; add_child(pj); pj.size = Vector2(780, 360)
		var res := []; pj.finished.connect(func(x): res.append(x))
		for q in 3000:
			if not res.is_empty(): break
			pj._process(0.05)
		ok(res.size() == 1, "Paisagem: partida %d chega ao fim (%s)" % [semente, str(res)]); pj.queue_free()
	var ic := -1
	for i in TZ.TICO_ITENS.size():
		if TZ.TICO_ITENS[i]["id"] == "caderneta" and TZ.TICO_ITENS[i].get("obrigado", false): ic = i
	ok(ic >= 0 and ic <= 2, "Tico: a caderneta do fiado é obrigatória e chega cedo (venda %d)" % (ic + 1))
	# 11) Zé Maria: as ciladas novas de tiozão têm armação e arremate gravados
	var ZM = load("res://scripts/semana/zemaria.gd")
	var sem_voz := []
	for c in ZM.CILADAS:
		for k in ["_s", "_p"]:
			if not ResourceLoader.exists("res://assets/audio/vox/zemaria/%s%s.ogg" % [c["id"], k]): sem_voz.append(c["id"] + k)
	ok(sem_voz.is_empty(), "Zé Maria: %d ciladas, todas com voz %s" % [ZM.CILADAS.size(), str(sem_voz)])
	# 12) minigames que faltavam: impacto (pausa + tremida) e toque guardado no tijolo
	for mgn in ["tijolo", "espetinho", "sinuca", "penalti"]:
		var src_mg := FileAccess.get_file_as_string("res://scripts/minigames/%s.gd" % mgn)
		ok(src_mg.count("_impacto(") >= 3, "%s: tem impacto nos momentos de pancada" % mgn)
	var Tj = load("res://scripts/minigames/tijolo.gd")
	ok(Tj.PERFEITO_TOL >= 0.015, "tijolo: soltar um tiquinho fora do prumo ainda é perfeito")
	# 13) Álbum de Causos: desfecho visto vira figurinha uma vez só, e só conta o que existe no jogo
	Album.zera()
	var t0: String = Album.TITULOS[0]
	ok(Album.total() > 100, "álbum tem %d causos" % Album.total())
	ok(Album.marca(t0) and not Album.marca(t0), "figurinha nova só conta na primeira vez")
	ok(not Album.marca("título que não existe"), "título inventado não entra no álbum")
	ok(Album.vistos().size() == 1, "álbum com 1 figurinha depois do teste")
	Album.zera()
	# 16. Rubão do Passinho (22/12): sprites, retrato, as 3 músicas, todas as falas com voz, dança no minigame, chegada
	var RBx = load("res://scripts/semana/rubao.gd")
	var falta_rb := []
	for arq in ["chars/rubao.png", "chars/rubao_danca.png", "chars/rubao_bike.png", "portraits/rubao.png", "audio/music/rubao80.ogg", "audio/music/rubao90.ogg", "audio/music/rubao2000.ogg"]:
		if not ResourceLoader.exists("res://assets/" + arq): falta_rb.append(arq)
	for k in RBx.FALA.keys():
		if not ResourceLoader.exists("res://assets/audio/vox/rubao/%s.ogg" % k): falta_rb.append("rubao/" + k)
	for k in ["beto/bemlegal", "beto/bemlegal2", "beto/bemlegal3", "beto/zap_rubao", "tico/pitch_correntao", "tico/pede_correntao", "tico/desc6", "tico/rubao_medo"]:
		if not ResourceLoader.exists("res://assets/audio/vox/%s.ogg" % k): falta_rb.append(k)
	ok(falta_rb.is_empty(), "Rubão: arte, músicas e falas (dele, do Beto e do Tico) existem %s" % [falta_rb])
	var fim_tchau := true
	for k in RBx.FALA.keys(): fim_tchau = fim_tchau and String(RBx.FALA[k]).ends_with("Tchau brigadu.")
	ok(fim_tchau, "Rubão: toda fala termina em \"tchau brigadu\"")
	var DZ = load("res://scripts/minigames/danca.gd")
	var est_ok := true
	for m in RBx.MUSICAS: est_ok = est_ok and DZ.ESTILOS.has(String(RBx.ESTILO[m]))
	ok(est_ok, "Rubão: cada música dele tem estilo no minigame de dança")
	ok(load("res://scripts/semana/abertura.gd").LIBERA.get("rubao", 0) == 3, "Rubão chega na quarta (abertura gradual)")
	var tem_cor := false
	for it in load("res://scripts/semana/tiozada.gd").TICO_ITENS: tem_cor = tem_cor or it["id"] == "correntao"
	ok(tem_cor, "Tico vende o correntão do Rubão")
	# 17. Casa do Adilson (22/12): 6 níveis com arte, limiares subindo, material trava a obra, causos com 2 desfechos
	var CAx = load("res://scripts/semana/casa.gd")
	var arte_ok := true
	for nv in CAx.NIVEIS.size(): arte_ok = arte_ok and ResourceLoader.exists("res://assets/props/casa_adilson_%d.png" % nv)
	ok(arte_ok, "Casa: arte dos 6 níveis existe")
	var lim_ok := true
	for nv in range(2, CAx.NIVEIS.size()): lim_ok = lim_ok and int(CAx.NIVEIS[nv]["limiar"]) > int(CAx.NIVEIS[nv - 1]["limiar"])
	ok(lim_ok and int(CAx.NIVEIS[CAx.NIVEIS.size() - 1]["limiar"]) == 100, "Casa: cada nível pede mais obra, o último pede 100%")
	GS.setf("casa_nivel", 0); GS.setf("casa_kit_1", false)
	ok(CAx.teto_obra() == int(CAx.NIVEIS[1]["limiar"]), "Casa: sem material, a obra para no ponto do próximo nível")
	GS.setf("casa_kit_1", true)
	ok(CAx.teto_obra() == 100, "Casa: com material, a obra anda")
	GS.setf("casa_kit_1", false)
	var causo_ok := true
	for k in CAx.CAUSOS: causo_ok = causo_ok and k["a"].size() == 6 and k["b"].size() == 6 and String(k["a"][1]) != String(k["b"][1])
	ok(causo_ok, "Casa: todo causo da obra tem as duas escolhas com desfecho próprio")
	# 18. Retornos, cenas e primeiros minutos (23/12)
	var VOx = load("res://scripts/semana/volta.gd")
	var vo_ok := true
	for k in VOx.L:
		var c = VOx.L[k]
		vo_ok = vo_ok and c["ops"].size() == 2 and c["res"].size() == 2 and String(c["res"][0][0]) != String(c["res"][1][0])
		for r in c["res"]: vo_ok = vo_ok and r.size() == 5 and r[0] in Album.TITULOS
	ok(vo_ok, "Retornos: %d escolhas que voltam, todas com dois desfechos próprios e no álbum" % VOx.L.size())
	GS.setf("voltas", []); GS.setf("dia", 3); GS.current = "osvaldo"
	VOx.agenda("capacete", {"pid": "naldo"}); VOx.agenda("capacete", {"pid": "naldo"})
	ok(VOx.fila().size() == 1 and int(VOx.fila()[0]["dia"]) == 4, "Retorno: entra na fila uma vez só, pro dia seguinte")
	var arte_c := []
	for a in ["mala", "mala_aberta", "cueca", "pombo", "pombo_v1", "pombo_v2", "chinelo", "vassoura", "bola", "aviso", "chapeu", "cuia", "microfone", "copo", "megafone", "cartas", "nota", "onibus"]:
		if not ResourceLoader.exists("res://assets/props/cena/%s.png" % a): arte_c.append(a)
	for a in ["jurema", "trigemeo1", "trigemeo2", "trigemeo3"]:
		if not ResourceLoader.exists("res://assets/chars/%s.png" % a): arte_c.append(a)
	ok(arte_c.is_empty(), "Cenas: arte existe %s" % [arte_c])
	var DPx = load("res://scripts/semana/despejo.gd")
	ok(DPx.boleto(40.0) == 0.0 and DPx.boleto(100.0) > 0.0 and DPx.boleto(100.0) < 60.0, "Boleto: caixa magro não paga, caixa cheio nunca é zerado")
	var dl = load("res://scripts/ui/dialogue.gd").new(); add_child(dl)
	await get_tree().process_frame; await get_tree().process_frame
	ok(dl.panel.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Diálogo: tocar em cima da caixa avança a fala")
	dl.queue_free()
	var sv := []
	for a in ["jurema/vl_jurema", "jurema/grito", "jurema/radio"]:
		if not ResourceLoader.exists("res://assets/audio/vox/%s.ogg" % a): sv.append(a)
	for a in ["tio", "toca", "minha", "gol", "mao"]:
		for n in [1, 2, 3]:
			if not ResourceLoader.exists("res://assets/audio/vox/trigemeos/%s%d.ogg" % [a, n]): sv.append(a + str(n))
	ok(sv.is_empty() and Sfx.vox_do_texto("jurema", VOx.L["jurema"]["fala"]) == "vl_jurema", "Dona Jurema e trigêmeos têm voz %s" % [sv])
	var rd := []; var ids := []
	for it in Sfx.RADIO:
		ids.append(it[0])
		if it[0] != "" and not ResourceLoader.exists("res://assets/audio/music/%s.ogg" % it[0]): rd.append(it[0])
	ok(rd.is_empty() and ids.has("rubao80") and ids.has("rubao90") and ids.has("rubao2000"), "Rádio: toda música da lista existe e as 3 do Rubão estão nela %s" % [rd])
	# 22/12 (noite): piada que não se repete, jornal, fila da lata e coerência da semana
	GS.new_game(); GS.step = "semana"; GS.setf("dia", 3)
	var f0: String = Variado.FALA.keys()[0]
	var vis := [Variado.fala(f0), Variado.fala(f0), Variado.fala(f0)]
	ok(vis[0] == f0 and vis[1] != f0 and vis[2] != vis[1], "fala repetida ganha outra versão da segunda vez em diante")
	ok(Variado.FALA.values().all(func(L): return L.size() > 0) and Variado.CARTAO.values().all(func(L): return L.size() > 0), "nenhuma lista de variação vazia")
	var saco := []
	for k in 4: saco.append(Variado.sorteia("t_saco", 4))
	var unico := {}
	for k in saco: unico[k] = true
	ok(unico.size() == 4 and Variado.sorteia("t_saco", 4) != saco[3], "sorteio só repete depois que todas saíram, e nunca em seguida")
	GS.setf("vd_saco", JSON.parse_string(JSON.stringify(GS.f("vd_saco", {}))))
	ok(Variado.sorteia("t_saco", 4) in [0, 1, 2, 3], "o sorteio sobrevive a salvar e carregar")
	GS.setf("burrada", {"dia": 3, "quem": "tonhao", "t": "Teste", "moral": -9})
	for k in 8:
		var e: Dictionary = Jornal.edicao(3)
		if "de o " in String(e["s"]) or "%" in String(e["s"]) or "{" in String(e["s"]) or ". o " in String(e["s"]): ok(false, "jornal com português torto: " + String(e["s"]))
	ok(range(2, 7).all(func(d): return Jornal.AMANHA.has(d) and Jornal.CLASSI.has(d) and Jornal.TEMPO.has(d)), "o jornal tem gancho, classificado e tempo todo dia")
	ok(range(3, 8).all(func(d): return BetoRondas.RESUMO.has(d)), "o Beto ronda o bar de quarta a domingo")
	GS.setf("dom_m_3", 0); GS.setf("dom_m_6", 1); GS.setf("bike_socio", true); GS.setf("familia_pontos", 2); GS.setf("tr_padre", "bem"); GS.setf("tr_dentadura", "bem")
	var fl: Array = FilaLata.escolhe(FilaLata.candidatos())
	var soma := 0.0
	for x in fl: soma += float(x[2])
	ok(fl.size() == 4 and float(fl.back()[2]) > 0.0 and soma <= 30.0, "fila da lata: 4 vizinhos, termina pra cima e não salva o bar sozinha")
	for k in 3: ok(ResourceLoader.exists("res://assets/props/cena/lata_%d.png" % k), "arte da lata existe: %d" % k)
	var TRt = load("res://scripts/semana/trilha.gd")
	GS.setf("tr_vassoura", "bem"); GS.setf("tr_quem_vassoura", "tonhao"); GS.current = "adilson"
	ok("Tonhão" in String(TRt.eco_texto("dentadura")), "a trilha dá o crédito pra quem resolveu, não pra quem está jogando")
	var todas_falas: Dictionary = JSON.parse_string(FileAccess.open("res://assets/audio/vox/falas.json", FileAccess.READ).get_as_text())
	var sem := []
	for p2 in todas_falas:
		if todas_falas[p2] is Dictionary:
			for t2 in todas_falas[p2]:
				if not ResourceLoader.exists("res://assets/audio/vox/%s/%s.ogg" % [p2, todas_falas[p2][t2]]): sem.append(p2 + "/" + String(todas_falas[p2][t2]))
	ok(sem.is_empty(), "toda fala do manifesto tem gravação " + str(sem))
	# texto do balão mudou e o manifesto ficou pra trás = fala muda (aconteceu com o Uélinton)
	var fonte := ""
	for dir in ["res://scripts", "res://scripts/semana", "res://scripts/minigames", "res://scripts/ui", "res://scripts/cenario", "res://scripts/donos"]:
		for arq in DirAccess.get_files_at(dir):
			if arq.ends_with(".gd"): fonte += FileAccess.open(dir + "/" + arq, FileAccess.READ).get_as_text()
	# Cotinha na janela: as 8 misturas de cada conversa são ditas em voz alta
	for cv2 in load("res://scripts/minigames/janela.gd").CONVERSAS:
		for m2 in 8:
			var fr := " ".join([cv2[2][0][(m2 >> 2) & 1], cv2[2][1][(m2 >> 1) & 1], cv2[2][2][m2 & 1]])
			fonte += "\n" + fr; ok(Sfx.vox_do_texto("cotinha", fr) != "", "Cotinha tem voz pra: " + fr)
	var orfas := []
	for p3 in todas_falas:
		if todas_falas[p3] is Dictionary:
			for t3 in todas_falas[p3]:
				if not fonte.contains(String(t3).replace("\"", "\\\"")) and not fonte.contains(String(t3)): orfas.append(p3 + ": " + String(t3).left(50))
	ok(orfas.is_empty(), "toda gravação do manifesto ainda tem um balão com o mesmo texto " + str(orfas))
	# primeiros 10 minutos (23/12)
	var ar: Array = UiTheme.arremate("Às sete da noite o bairro inteiro vai saber. Inclusive o atual namorado da Sandra, que é segurança.")
	ok(ar[1] == "Inclusive o atual namorado da Sandra, que é segurança.", "a tirada final do cartão ganha destaque")
	ok(UiTheme.arremate("Um bilhete da ex: 'É o que você vale. Traz o troco.'")[1] == "", "o destaque não corta frase entre aspas")
	for x in ["fumaca_preta", "fumaca_cinza", "fumaca_leve", "explode", "garrafa", "engradado", "chave13", "fenda", "barata", "pao", "boleto", "pneu", "terco", "radinho", "buraco"]:
		ok(ResourceLoader.exists("res://assets/props/cena/fx_%s.png" % x), "arte dos primeiros minutos: " + x)
	GS.new_game()
	for pl in [[1, 2, 3], [3]]:   # sem tocar em nada perde garrafa; quem acompanha a pilha entrega quase tudo
		for joga in [false, true]:
			var eq = load("res://scripts/minigames/equilibra.gd").new(pl)
			eq.size = Vector2(780, 360); eq.autoplay = joga
			add_child(eq); eq.size = Vector2(780, 360)
			var guarda := 0
			while not eq._done and guarda < 6000: eq._passo(1.0 / 60.0); guarda += 1
			print("  equilibra ", pl, " joga=", joga, " garrafas ", eq.garrafas, "/", eq.total, " em ", guarda / 60.0, " s")
			ok(eq._done, "equilibra sempre termina")
			if joga: ok(float(eq.garrafas) / eq.total >= 0.7, "equilibra: quem acompanha a pilha se dá bem")
			else: ok(float(eq.garrafas) / eq.total < 0.6, "equilibra: largar o dedo custa garrafa")
			eq.queue_free()
	# espetinho (23/12): bote no tempo certo pega, fora do tempo não custa chance; parado o Cícero não vê
	for certo in [true, false]:
		var es = load("res://scripts/minigames/espetinho.gd").new(); add_child(es); es.size = Vector2(780, 360)
		es.x = es.TABLE + es.LADO; es._muda("oferta")
		es._of = 1.0 if certo else 0.0
		es._aperta(true)
		for i in 60: es._process(1.0 / 60.0)
		ok(es.carrying == certo and es.lives == 3, "espetinho: bote %s" % ("na hora pega" if certo else "fora da hora só erra"))
		es.queue_free()
	var est = load("res://scripts/minigames/espetinho.gd").new(); add_child(est); est.x = 0.6; est._plan("olhando")
	for i in 30: est._process(1.0 / 60.0)
	ok(est.lives == 3, "espetinho: Fiado parado passa despercebido")
	est.holding = true; est._plan("olhando")
	for i in 30: est._process(1.0 / 60.0)
	ok(est.lives == 2, "espetinho: andar na cara do Cícero custa chance")
	est.queue_free()
	# vassourada no Naldo (23/12, 2ª versão): largar o dedo perde; quem se posiciona expulsa as 3 vezes
	for modo in ["parado", "joga", "joga", "joga", "joga"]:
		var vs = load("res://scripts/minigames/vassourada.gd").new()
		vs.autoplay = modo == "joga"
		add_child(vs)
		var gv := 0
		while not vs._fim and gv < 9000: vs._passo(1.0 / 60.0); gv += 1
		print("  vassourada ", modo, ": ", vs.rodada, " expulsões, ", vs.golpes, " golpes, música ", snappedf(vs.cantou, 0.1), " em ", gv / 60.0, " s")
		ok(vs._fim, "vassourada sempre termina")
		if modo == "joga": ok(vs.rodada >= 3, "vassourada: quem se posiciona expulsa o Naldo")
		else: ok(vs.rodada == 0, "vassourada: parado perde")
		vs.queue_free()
	# Cotinha, Cícero e Rubão (27/12): sempre terminam, parado perde e quem joga ganha
	for nm in ["janela", "laco", "passinho"]:
		GS.setf("mgv_laco", 9); GS.setf("mg_handicap", 0.48)      # com a dificuldade no alto
		for modo in ["parado", "joga", "joga", "joga"]:
			var nv3 = load("res://scripts/minigames/%s.gd" % nm).new(); nv3.autoplay = modo == "joga"
			var res3 := []; nv3.finished.connect(func(r): res3.append(r))
			add_child(nv3); nv3.size = Vector2(844, 390); var g3 := 0
			while not nv3.done and g3 < 18000: nv3._process(1.0 / 60.0); g3 += 1
			print("  ", nm, " ", modo, ": ", res3, " em ", g3 / 60.0, " s")
			ok(nv3.done, nm + " sempre termina")
			if not res3.is_empty(): ok(bool(res3[0].get("win", false)) == (modo == "joga"), "%s %s: resultado certo" % [nm, modo])
			nv3.queue_free()
	GS.setf("mg_handicap", 0.0)
	# janela: toda conversa tem gente com sprite e 3 pares certo/torto diferentes
	for cv in load("res://scripts/minigames/janela.gd").CONVERSAS:
		ok(ResourceLoader.exists("res://assets/chars/%s.png" % cv[0]) and ResourceLoader.exists("res://assets/chars/%s.png" % cv[1]), "janela: sprites de %s e %s" % [cv[0], cv[1]])
		ok(cv[2].size() == 3 and cv[2].all(func(q): return q[0] != q[1]), "janela: pares de %s" % cv[0])
	# todo minigame do cartão PRIMEIRA VEZ tem texto de PC
	for mk in load("res://scripts/main.gd").MG_PRIMEIRA:
		var tx3 := String(Pc.COMO.get(mk, load("res://scripts/main.gd").MG_PRIMEIRA[mk][1])).to_lower()
		if not Pc.COMO.has(mk): ok(not ("dedo" in tx3 or "polegar" in tx3 or "deslize" in tx3), "versão PC: instrução de %s sem falar de dedo (%s)" % [mk, tx3])
	# narrador: texto da virada igual à gravação
	for kp in story_pontes(): ok(Sfx.vox_do_texto("narrador", kp) != "", "narrador tem a voz da virada: " + kp.left(40))
	# dedo que nunca sai da tela continua mandando nas viagens 2 e 3 (achado do revisor)
	var eqd = load("res://scripts/minigames/equilibra.gd").new([1, 2, 3])
	add_child(eqd); eqd.size = Vector2(780, 360)
	var td := InputEventScreenTouch.new(); td.pressed = true; td.position = Vector2(300, 200); eqd._gui_input(td)
	var dx := 300.0; var g2 := 0
	while not eqd._done and g2 < 6000:
		dx += clampf((eqd.topo + eqd.vt * 0.75 - eqd.foot) / 1.25, -7.0, 7.0)
		var dr := InputEventScreenDrag.new(); dr.position = Vector2(dx, 200); eqd._gui_input(dr)
		eqd._passo(1.0 / 60.0); g2 += 1
	print("  dedo segurado: ", eqd.garrafas, "/", eqd.total)
	ok(eqd.garrafas >= 25, "equilibra: dedo sempre na tela não perde o controle")
	# truco: melhor de 3 rodadas (0 = eu, 1 = ele, -1 = cangou)
	var trc = load("res://scripts/minigames/truco.gd").new(6, false, "x")
	for cs in [[[0], -1], [[0, 0], 0], [[1, 1], 1], [[0, 1], -1], [[0, 1, 1], 1], [[1, 0, 0], 0], [[-1], -1], [[-1, 1], 1],
			[[0, -1], 0], [[0, 1, -1], 0], [[1, 0, -1], 1], [[-1, -1], -1], [[-1, -1, 0], 0], [[-1, -1, -1], -2]]:
		trc.tricks = cs[0]; ok(trc._hand_decided() == cs[1], "truco: rodadas %s" % str(cs[0]))
	var sem_audio := []
	for pid_t in trc.FALAS:
		for tp in trc.FALAS[pid_t]:
			for flt in trc.FALAS[pid_t][tp]:
				if not ResourceLoader.exists("res://assets/audio/vox/%s/%s.ogg" % [pid_t, flt[1]]): sem_audio.append(flt[1])
	ok(sem_audio.is_empty(), "truco: toda fala da mesa tem gravação")
	trc.free()
	eqd.queue_free()
	GS.new_game()
	# 27/12: jogar de novo + final secreto do caramelo, truco e fofoca sorteados, cenário vivo
	var CA_ = load("res://scripts/semana/caramelo.gd"); var guardado: Dictionary = CA_.meta()
	GS.new_game(); GS.fama = 700; GS.achieve("Teste"); GS.setf("final_nome", "IRMÃOS DE GRAXA"); CA_.terminou()
	ok(CA_.zerou(), "zerar libera o Jogar de novo")
	CA_.recomeca()
	ok(GS.fama >= 700 and GS.achievements.has("Teste") and CA_.ng() and GS.chars["adilson"]["money"] == 12.5, "jogar de novo guarda título e conquistas e recomeça o resto")
	GS.step = "semana"; GS.setf("dia", 3)
	ok(CA_.pode() and not CA_.tem_pergunta(), "jogando de novo o Fiado mostra uma prova por dia e a pergunta ainda não existe")
	GS.setf("ng_provas", 4); ok(CA_.tem_pergunta(), "com quatro provas a pergunta aparece")
	GS.setf("ng_plus", false); ok(not CA_.tem_pergunta() and not CA_.pode(), "na primeira semana o final secreto não existe")
	CA_._guarda({"zerou": 1, "fama": 900, "conquistas": ["A", "B"]}); GS.new_game(); GS.achieve("C"); CA_.terminou(); CA_.recomeca()
	ok(GS.fama == 900 and GS.achievements.has("A") and GS.achievements.has("C"), "zerar outra vez não apaga conquista antiga")
	CA_._guarda(guardado)
	Sfx.music("flashback2"); await get_tree().create_timer(1.5).timeout
	var dz = load("res://scripts/minigames/danca.gd").new("adilson", 3, "naldo"); add_child(dz); dz.size = Vector2(780, 360)
	await get_tree().process_frame; await get_tree().process_frame
	ok(dz._now() < 1.0 and dz.miss == 0, "a dança começa do começo mesmo com a música dela já tocando")
	dz.vazios = 150; dz.hits = dz.notes.size() - 5; var rz := []; dz.finished.connect(func(x): rz.append(x)); dz._finish(); await get_tree().create_timer(2.4).timeout
	ok(rz.size() == 1 and not rz[0]["win"], "martelar a tela não ganha o baile"); dz.queue_free()
	var mudos := []
	for tx_ in CA_.PLANTADA.values() + [CA_.ABRE, CA_.TEXTO_FINAL, CA_.EPILOGO]:
		if Sfx.vox_do_texto("narrador", tx_) == "": mudos.append(tx_)
	var VD_ = load("res://scripts/semana/vardeci.gd")
	for i in VD_.DESCULPAS.size():
		if not ResourceLoader.exists("res://assets/audio/vox/vardeci/desc%d.ogg" % i) or (i > 7 and Sfx.vox_do_texto("vardeci", VD_.DESCULPAS[i]) != "desc%d" % i): mudos.append(VD_.DESCULPAS[i])
	var TJ_ = load("res://scripts/minigames/tijolo.gd"); var MA_ = load("res://scripts/minigames/massa.gd")
	for L_ in [TJ_.FALAS_PERFEITO, TJ_.FALAS_OK, TJ_.FALAS_CAIU, TJ_.FALAS_PAPO, TJ_.FALA_FIM, MA_.F_JAN]:
		for par in L_:
			if not ResourceLoader.exists("res://assets/audio/vox/vardeci/%s.ogg" % par[1]): mudos.append(par[1])
	ok(mudos.is_empty(), "falas novas têm gravação com o mesmo texto: " + str(mudos))
	GS.new_game(); var sem_ = load("res://scripts/semana/semana.gd").new(); var a_ := {}; var b_ := {}; var dif := false
	for rod in 6:
		GS.setf("fof_v", {})
		for x_ in sem_.FOFOCAS: a_[x_["id"]] = sem_._verdade(x_["id"])
		if not b_.is_empty() and b_ != a_: dif = true
		b_ = a_.duplicate()
	ok(dif and sem_._verdade("beto_galo") == a_["beto_galo"], "a verdade da fofoca muda de uma semana pra outra e não muda no meio")
	if not sem_ is RefCounted: sem_.free()
	var jeitos := {}; var perus := {}
	for i in 60:
		var tqx = load("res://scripts/minigames/truco.gd").new(6, false, "x"); tqx._sorteia_mesa(); jeitos[tqx.jeito] = 1; perus[tqx.peru] = 1
		if tqx.peru == GS.current or tqx.peru == "firmino": falhas += 1
		tqx.free()
	ok(jeitos.size() == 4 and perus.size() >= 4, "truco sorteia o jeito do adversário e quem fica dando palpite")
	_donos()
	GS.new_game()
	print("== falhas: %d ==" % falhas)
	get_tree().quit(falhas)


class _FalsoMain extends RefCounted:
	var state := "busy"
	var auto := false
	var demo := false
	var touch = null
	var sessao := 0
	var _mostrando_nivel := false
	var _niveis := []

func story_pontes() -> Array: return load("res://scripts/semana/semana.gd").PONTES.values()


## Donos do Pedaço (31/12): poderes, bugigangas, chefes, Causo do Dia
func _donos() -> void:
	GS.new_game(); GS.step = "semana"
	Poderes.enche(null, "adilson", 60); ok(Poderes.barra("adilson") == 60 and not Poderes.cheio("adilson"), "trapalhada enche a barra")
	Poderes.enche(null, "adilson", 60); ok(Poderes.cheio("adilson"), "barra cheia para em 100")
	Poderes.gasta("adilson"); ok(Poderes.barra("adilson") == 0, "usar o poder esvazia a barra")
	ok(Poderes.perdeu({"win": false}) and not Poderes.perdeu({"win": true}) and Poderes.perdeu({"score": 1, "tries": 3}) and not Poderes.perdeu({"win": false, "apagao": true}), "poder sabe o que é derrota")
	ok(Poderes.remenda("conserto", {"score": 0, "tries": 3})["score"] == 3 or Poderes.remenda("conserto", {"score": 0, "tries": 3})["score"] == 2, "gambiarra segura o conserto")
	GS.give("Mala", "adilson"); GS.give("Cueca da sorte", "adilson"); GS.give("Óculos do Brutão", "adilson")
	ok(Itens.alterna("adilson", "Mala") == "" and Itens.alterna("adilson", "Cueca da sorte") == "", "cabem duas bugigangas")
	ok(Itens.alterna("adilson", "Óculos do Brutão") != "", "a terceira não cabe")
	ok(is_equal_approx(Itens.teste("adilson", "labia"), 0.08) and Itens.teste("adilson", "coragem") < 0.0, "bugiganga ajuda e atrapalha")
	ok(Itens.segunda("adilson") and not Itens.segunda("adilson"), "cueca da sorte vale uma vez por dia")
	GS.take("Mala", "adilson"); ok(is_equal_approx(Itens.teste("adilson", "labia"), 0.0), "item perdido para de valer")
	for n in Itens.I:
		var d: Dictionary = Itens.I[n]; if String(d["bom"]) == "" or String(d["ruim"]) == "": ok(false, "item sem defeito: " + n)
	for k in Chefes.C: ok(ResourceLoader.exists(Chefes.C[k]["arte"]) and (Chefes.C[k]["item"] == "" or Itens.I.has(Chefes.C[k]["item"])), "dono completo: " + k)
	var CB = load("res://scripts/donos/chefe_beto.gd"); var mud := []
	for k in CB.L: if not ResourceLoader.exists("res://assets/audio/vox/beto/%s.ogg" % CB.L[k][1]) or Sfx.vox_do_texto("beto", CB.L[k][0]) != CB.L[k][1]: mud.append(k)
	ok(mud.is_empty(), "falas do Beto chefe gravadas: " + str(mud))
	for r in CB.CONTRATO: ok(r.filter(func(x): return x[1] != "").size() == 1, "cada contrato tem uma pegadinha só")
	var vistos := {}
	for i in Causo.L.size(): vistos[Causo.de(20000 + i)["t"]] = 1
	ok(vistos.size() == Causo.L.size(), "causo do dia passa por todos antes de repetir")
	ok(Causo.de(20001) == Causo.de(20001), "o causo é igual pra todo mundo no mesmo dia")
	for x in Causo.L: ok(ResourceLoader.exists(Causo.MG % x[2]), "minigame do causo existe: " + x[2])
	ok(Emocao.de("adilson", "Ai, meu Deus... onde é que eu me escondo?") == "susto" and Emocao.de("osvaldo", "Bom dia.") == "", "rosto só muda com sinal claro")
	for d in Gancho.G: for q in Gancho.G[d][0]: ok(Gancho.ARTE.has(q) or Chefes.C.has(q), "gancho tem silhueta: " + q)
