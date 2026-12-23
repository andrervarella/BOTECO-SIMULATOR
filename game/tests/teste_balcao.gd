extends Node
## Teste do balcão (dinâmica do Fiado Só Amanhã). Rodar: godot --headless --path . res://tests/teste_balcao.tscn
## Com "-- --fotos=/pasta" (e tela de verdade ou xvfb) salva fotos de uma partida.

const Balcao := preload("res://scripts/minigames/balcao.gd")
const Atendimento := preload("res://scripts/minigames/atendimento.gd")
var falhas := 0
var fotos := ""

func ok(cond: bool, nome: String) -> void:
	print(("  OK   " if cond else "  FALHOU ") + nome)
	if not cond: falhas += 1

func _novo(mg: Control, tam := Vector2(854, 394)) -> Control:
	var pai := Control.new(); pai.size = tam; add_child(pai); pai.add_child(mg)
	return mg

## roda até acabar; devolve [resultado, segundos de jogo]
func _joga(mg: Control, limite := 400.0, cada := Callable()) -> Array:
	var r := [{}]
	mg.finished.connect(func(x: Dictionary) -> void: r[0] = x)
	while (r[0] as Dictionary).is_empty() and float(mg._t) < limite:
		if cada.is_valid(): cada.call(mg)
		await get_tree().process_frame
	var t: float = mg._t
	mg.get_parent().queue_free()
	return [r[0], t]

func _toque(mg: Control, p: Vector2, id: int, baixo: bool) -> void:
	var e := InputEventScreenTouch.new(); e.index = id; e.position = p; e.pressed = baixo; mg._gui_input(e)
	var m := InputEventMouseButton.new(); m.button_index = MOUSE_BUTTON_LEFT; m.position = p; m.pressed = baixo; mg._gui_input(m)   # o eco do mouse

func _arrasta(mg: Control, p: Vector2, id: int) -> void:
	var e := InputEventScreenDrag.new(); e.index = id; e.position = p; mg._gui_input(e)

func _ready() -> void:
	seed(7)
	GS.setf("mg_handicap", 0.0)
	for a in OS.get_cmdline_user_args(): if a.begins_with("--fotos="): fotos = a.trim_prefix("--fotos=")
	if fotos != "": await _fotografa(); get_tree().quit(); return
	Engine.time_scale = 12.0; Engine.max_fps = 0
	print("== teste do balcão ==")
	# 1) partidas inteiras com o robô, nos formatos que o jogo chama
	var casos := [["história", 4, false, "", ["cerveja", "pinga"], 0.0], ["semana", 6, false, "genivaldo", [], 0.0], ["pagode", 7, true, "", [], 0.0], ["intervalo", 8, true, "zemaria", [], 0.4], ["difícil", 6, false, "naldo", [], 1.5], ["fácil", 6, false, "", [], -0.6]]
	for q: Array in casos:
		var oks := 0; var din := 0.0; var tt := 0.0; var perf := 0; var bom := true
		for i in 4:
			GS.setf("mg_handicap", q[5])
			var mg: Control = _novo(Balcao.new(3, q[1], q[2], q[3], q[4])); mg.autoplay = true
			var r: Array = await _joga(mg)
			var d: Dictionary = r[0]
			bom = bom and d.has_all(["ok", "total", "money", "perfeitos"]) and int(d.get("total", -1)) == int(q[1]) and int(d.get("ok", 99)) <= int(q[1])
			oks += int(d.get("ok", 0)); din += float(d.get("money", 0)); tt += float(r[1]); perf += int(d.get("perfeitos", 0))
		ok(bom, "robô termina 4 partidas: %s (média ok %.1f/%d, perfeitos %.1f, R$ %.1f, %.0f s)" % [q[0], oks / 4.0, q[1], perf / 4.0, din / 4.0, tt / 4.0])
	GS.setf("mg_handicap", 0.0)
	var at: Control = _novo(Atendimento.new(2)); at.autoplay = true
	var ra: Array = await _joga(at)
	ok((ra[0] as Dictionary).has_all(["ok", "total", "money"]) and int(ra[0]["total"]) == 5, "atendimento.gd mantém construtor e resultado")
	# 2) ninguém joga: todos cansam e o turno acaba sozinho
	var par: Array = await _joga(_novo(Balcao.new(3, 6)))
	ok(not (par[0] as Dictionary).is_empty() and int(par[0]["ok"]) == 0, "sem tocar em nada o turno acaba (%.0f s)" % par[1])
	# 3) dedo esquecido na tela o tempo todo (canto) + jogo com o outro dedo
	var esq: Control = _novo(Balcao.new(3, 4, false, "", ["cerveja"]))
	await get_tree().process_frame
	_toque(esq, Vector2(5, 200), 0, true)
	var fez := [0]
	var re: Array = await _joga(esq, 400.0, func(m: Control) -> void: fez[0] += _humano(m, 1))
	ok(int((re[0] as Dictionary).get("ok", 0)) >= 3, "dedo esquecido na tela não trava: %d de 4 com o outro dedo" % int((re[0] as Dictionary).get("ok", 0)))
	# 4) dedo que nunca levanta no meio do gesto e no meio do arrasto
	for modo in ["cerveja", "coxinha"]:
		var g: Control = _novo(Balcao.new(3, 2, false, "", [modo]))
		var rg: Array = await _joga(g, 400.0, func(m: Control) -> void:
			if m.gesto.is_empty() and m._dedo < 0 and m.clientes.size() > 0 and m.clientes[0]["est"] == "espera":
				var p: Vector2 = m._p(Vector2(m.EST_RECT[modo].get_center().x, 300)); _toque(m, p, 0, true); _toque(m, p, 0, false); _toque(m, Vector2(420, 150), 0, true); _arrasta(m, Vector2(420, 260), 0))
		ok(not (rg[0] as Dictionary).is_empty(), "dedo que não levanta no gesto (%s): o turno termina" % modo)
	# 5) toque e mouse duplicados contam uma vez; entrega errada; arrasto solto no vazio volta
	var u: Control = _novo(Balcao.new(3, 4))
	await get_tree().process_frame
	while u.clientes.is_empty() or u.clientes[0]["est"] != "espera": await get_tree().process_frame
	var c: Dictionary = u.clientes[0]
	var pe: Vector2 = u._p(u.BRASA[0]); _toque(u, pe, 0, true); _toque(u, pe, 0, false)
	ok(not u.brasa[0].is_empty() and u.brasa[1].is_empty(), "toque + eco do mouse põe um espeto só")
	u._bota_pronto("coxinha", "ok"); u._bota_pronto("cerveja", "colarinho")
	var a0: Vector2 = u._p(Vector2(u.prontos[0]["p"]) + Vector2(0, -14))
	_toque(u, a0, 0, true); _arrasta(u, a0 + Vector2(0, -20), 0); _toque(u, Vector2(20, 60), 0, false)
	ok(u.prontos.size() == 2 and u.arr.is_empty(), "solto no vazio, o item volta pro balcão")
	c["pat"] = 30.0
	_toque(u, a0, 0, true); u._t += 0.5; _arrasta(u, u._p(Vector2(c["p"]) + Vector2(0, -60)), 0); _toque(u, u._p(Vector2(c["p"]) + Vector2(0, -60)), 0, false)
	ok(u.prontos.size() == 2 and float(c["pat"]) < 30.0, "pedido errado: freguês recusa e perde paciência")
	_toque(u, u._p(Vector2(c["p"]) + Vector2(0, -80)), 0, true); _toque(u, Vector2.ZERO, 0, false)
	ok(u.prontos.size() == 1 and c["come"] == ["cerveja"], "tocar no freguês serve o que ele pediu")
	u.get_parent().queue_free()
	# 6) fiado: os dois desfechos
	for anota in [true, false]:
		var f: Control = _novo(Balcao.new(3, 6)); await get_tree().process_frame
		var cf: Dictionary = f._novo("naldo", ["pinga"]); f._senta(cf, 2); cf["cam"] = []; cf["p"] = Vector2(424, 307); cf["est"] = "fiado"; cf["fia_t"] = 8.0; cf["pago"] = 9.0; f.clientes.append(cf)
		var bt: Vector2 = (f._botoes_fiado(cf)[0 if anota else 1] as Rect2).get_center()
		_toque(f, bt, 0, true); _toque(f, bt, 0, false)
		ok(cf["est"] == "sai" and (not anota or (f.money == 5.0 and f.fiado_total == 4.0)), "fiado %s: caixa %.0f, caderneta %.0f" % ["anotado" if anota else "negado", f.money, f.fiado_total])
		f.get_parent().queue_free()
	# 7) falas com voz: o arquivo existe
	var faltam: Array = []
	for T: Dictionary in [Balcao.V_FORA, Balcao.V_BEM, Balcao.V_RUIM, Balcao.V_FIADO, Balcao.V_CHA]:
		for pid: String in T: _ve_voz(pid, T[pid], faltam)
	for pid: String in Balcao.V_PEDE:
		for it: String in Balcao.V_PEDE[pid]: for x: Array in Balcao.V_PEDE[pid][it]: _ve_voz(pid, x, faltam)
	ok(faltam.is_empty(), "toda fala com voz tem gravação %s" % str(faltam))
	# 8) formatos de tela: estações e fregueses dentro da tela
	for tam: Vector2 in [Vector2(640, 360), Vector2(780, 360), Vector2(854, 394), Vector2(900, 400), Vector2(640, 480)]:
		var s: Control = _novo(Balcao.new(3, 4), tam); await get_tree().process_frame
		var dentro := true; var minimo := 999.0
		for it: String in Balcao.EST_RECT:
			var r0: Rect2 = Balcao.EST_RECT[it]; var a1: Vector2 = s._p(r0.position); var b1: Vector2 = s._p(r0.end)
			dentro = dentro and a1.x >= 0 and b1.x <= tam.x and b1.y <= tam.y and a1.y > 100
			minimo = minf(minimo, minf(b1.x - a1.x, b1.y - a1.y))
		for x: float in Balcao.LUGARES: dentro = dentro and s._p(Vector2(x, 307 - 134)).y > 100
		ok(dentro and minimo >= 48.0, "tela %dx%d: tudo visível, menor área de toque %.0f px" % [tam.x, tam.y, minimo])
		s.get_parent().queue_free()
	Engine.time_scale = 1.0
	print("== falhas: %d ==" % falhas)
	get_tree().quit(falhas)

func _ve_voz(pid: String, x: Array, faltam: Array) -> void:
	var k: String = x[1]
	if k == "": return
	var cam := "%svox/%s%s.ogg" % [Balcao.DIR, pid, k] if k.begins_with("_") else "res://assets/audio/vox/%s/%s.ogg" % [pid, k]
	if not ResourceLoader.exists(cam): faltam.append(pid + "/" + k)

## jogador sintético só com eventos de toque (não usa o robô do jogo)
var _h := {}
func _humano(m: Control, id: int) -> int:
	if _h.get("mg") != m: _h = {"mg": m, "prox": 0.0, "fase": 0}
	if not m.gesto.is_empty():
		var g: Dictionary = m.gesto; var r: Rect2 = m._painel()
		if float(g["fim"]) >= 0.0: return 0
		if not g["seg"]: _toque(m, r.get_center(), id, true); return 1
		if float(g["liq"]) + float(g["esp"]) > 0.87: _toque(m, r.get_center(), id, false); return 1
		_arrasta(m, r.get_center() + Vector2(0, r.size.y * 0.42 * 0.86), id); return 1
	if m._t < float(_h["prox"]): return 0
	_h["prox"] = m._t + 0.25
	if not m.prontos.is_empty():
		for c: Dictionary in m.clientes:
			if c["est"] == "espera" and (c["pedido"] as Array).has(m.prontos[0]["item"]):
				var a: Vector2 = m._p(Vector2(m.prontos[0]["p"]) + Vector2(0, -14)); var b: Vector2 = m._p(Vector2(c["p"]) + Vector2(0, -70))
				_toque(m, a, id, true); m.arr["pts"] = [[a, m._t - 0.4]]; _arrasta(m, b, id); _toque(m, b, id, false); return 1
		return 0
	for c: Dictionary in m.clientes:
		if c["est"] == "espera" and not (c["pedido"] as Array).is_empty():
			var p: Vector2 = m._p(Vector2(64, 290)); _toque(m, p, id, true); _toque(m, p, id, false); return 1
	return 0

func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [fotos, nome])

func _fotografa() -> void:
	get_window().size = Vector2i(1708, 788)
	await get_tree().process_frame; await get_tree().process_frame
	var tam := get_viewport().get_visible_rect().size
	print("tela lógica ", tam)
	var mg: Control = _novo(Balcao.new(3, 7, false, "genivaldo"), tam); mg.autoplay = true
	var r := [false]; mg.finished.connect(func(_x: Dictionary) -> void: r[0] = true)
	var n := 0; var prox := 1.5
	var vistos := {}
	while not r[0]:
		await get_tree().process_frame
		if not mg.gesto.is_empty() and float(mg.gesto["fluxo"]) > 0.3 and not vistos.has("g" + mg.gesto["modo"]) and float(mg.gesto["liq"]) > 0.3: vistos["g" + mg.gesto["modo"]] = 1; await _foto("gesto_" + mg.gesto["modo"])
		if not mg.gesto.is_empty() and mg.gesto["modo"] == "coxinha" and float(mg.gesto["feche"]) > 0.5 and not vistos.has("gc"): vistos["gc"] = 1; await _foto("gesto_coxinha")
		if not mg.arr.is_empty() and mg.arr["moveu"] and not vistos.has("arr"): vistos["arr"] = 1; await _foto("arrasto")
		for c: Dictionary in mg.clientes: if c["est"] == "fiado" and not vistos.has("fiado"): vistos["fiado"] = 1; await get_tree().create_timer(0.5).timeout; await _foto("fiado")
		if mg._fim and not vistos.has("fim"): vistos["fim"] = 1; await get_tree().create_timer(0.5).timeout; await _foto("fim")
		if mg._t > prox: prox += 3.0; await _foto("t%02d" % n); n += 1
	mg.get_parent().queue_free()
	# intervalo lotado sem ninguém servir: fila na porta, bravos, indo embora
	var b: Control = _novo(Balcao.new(3, 8, true, "nelsinho"), tam); b.autoplay = true
	for i in 34:
		if i == 20: b.autoplay = false
		await get_tree().create_timer(1.6).timeout
		await _foto("r%02d" % i)
	b.get_parent().queue_free()
