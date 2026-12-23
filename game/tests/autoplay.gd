extends Node
## Teste automático de ponta a ponta: percorre o capítulo inteiro chamando as interações
## da história, com escolhas aleatórias (semente via --autotest=SEMENTE) e minigames jogados por IA simples.

var M
var seed_v := 1
var errors := []

func _ready() -> void:
	M = get_parent()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--autotest="):
			seed_v = int(a.split("=")[1])
	seed(seed_v)
	Engine.time_scale = 25.0
	M.auto_choice = func(opts: Array) -> int:
		var ok := []
		for i in opts.size():
			if not opts[i].get("disabled", false): ok.append(i)
		# --jeito=cuida: jogador que pensa na lata; --jeito=larga: ignora a lata (pra medir o equilíbrio)
		for i in ok:
			var tx: String = String(opts[i]["t"]) + String(opts[i].get("tag", ""))
			if OS.get_cmdline_user_args().has("--jeito=cuida") and ("Metade do caixa" in tx or "SALVE O BAR" in tx or "Botar R$ 20" in tx or "Botar dinheiro na lata" in tx and randf() < 0.5): return i
			if OS.get_cmdline_user_args().has("--jeito=larga") and ("Nada hoje" in tx or "Deixa pra depois" in tx or "Não abrir" in tx or "Cada um com o seu" in tx): return i
		return ok[randi() % ok.size()]
	_run.call_deferred()

func _ia(id: String) -> void:
	print("> interage: ", id, "  (", GS.current, " em ", M.map_id, ", passo ", GS.step, ")")
	if M.story.label_for(id) == "" and not M.npcs.has(id):
		errors.append("sem rótulo para %s no passo %s" % [id, GS.step])
	M.state = "busy"
	await M.story.interact(id)
	if M.state == "busy": M.state = "play"

func _go(map: String, spawn := "") -> void:
	if M.map_id != map:
		await M.go_map(map, spawn)

func _run() -> void:
	await M.new_game()
	var guard := 0
	while GS.step != "livre" and guard < 80:
		guard += 1
		var s := GS.step
		match s:
			"a1_mala": await _ia("mala")
			"a1_intro":
				if randf() < 0.5: await _ia("gumercindo")
				if randf() < 0.5: await _ia("bira")
				await _ia("nelsinho")
			"a1_bico":
				await _go("bar", "porta"); await _ia("osvaldo")
			"a1_crates":
				await _go("rua", "bar"); await _ia("picape")
				await _go("bar", "porta"); await _ia("deposito")
			"a1_cobrar":
				await _go("rua", "bar"); await _go("oficina", "porta"); await _ia("tonhao")
			"t2_chave":
				for sp in ["bancada", "caixa", "mesa"]:
					if GS.step == "t2_chave": await _ia(sp)
				if GS.step == "t2_chave":
					await _go("rua", "oficina"); await _ia("fiado")
			"t3_conserto":
				await _go("oficina", "porta"); await _ia("delrey")
			"t4_bobina":
				await _go("rua", "oficina"); await _go("bar", "porta")
			"o1_atender":
				if randf() < 0.5: await _ia("radio")
				await _ia("balcao")
			"o2_tonhao":
				await _ia("tonhao")
			"o3_cobrar":
				if not GS.f("cobrou_geni"): await _ia("genivaldo")
				elif not GS.f("cobrou_nel"): await _ia("nelsinho")
			"f1_truco":
				await _ia("firmino")
			_:
				errors.append("passo desconhecido " + s)
				break
		if GS.step == s and s not in ["a1_crates", "o3_cobrar", "t2_chave"]:
			errors.append("passo não avançou: " + s)
	if GS.step != "livre": errors.append("não chegou ao fim (passo %s)" % GS.step)
	if not GS.f("delrey_ok"): errors.append("Del Rey não foi consertado")
	# modo livre: dirigir e revanche
	M.menus._clear(); M.state = "play"
	await _ia("delrey")
	await M.story.leave_car()
	# ---------------- A SEMANA NO BAIRRO
	if not OS.get_cmdline_user_args().has("--so-dia1"):
		M.menus._clear()
		await M.story.semana.comecar()
		var g2 := 0
		var acoes_feitas := 0
		while GS.step == "semana" and g2 < 600:
			g2 += 1
			var cand := _candidatos()
			var pick: Array = cand[randi() % cand.size()]
			await _go(pick[0], "inicio" if pick[0] == "rua" else "porta")
			# o Del Rey some do mapa quando está no guincho: o robô só toca nele se ele estiver lá
			if pick[1] == "delrey" and M.story.label_for("delrey") == "": continue
			if pick[1] in ["sinuca", "balcao", "radio", "delrey", "bira", "primas", "obra"] or M.npcs.has(pick[1]):
				var antes: int = GS.f("acoes", 0)
				var dia_antes: int = GS.f("dia", 0)
				await _ia(pick[1])
				if GS.f("acoes", 0) != antes or GS.f("dia", 0) != dia_antes: acoes_feitas += 1
		print("SEMANA: %d interações, %d ações, passo final %s, final: %s" % [g2, acoes_feitas, GS.step, GS.f("final_nome", "")])
		if GS.step != "fim_semana": errors.append("semana não terminou (passo %s, dia %s)" % [GS.step, GS.f("dia", 0)])
		print("amizade %d, fofoca %d, fama %d (%s)" % [GS.f("amizade", 0), GS.f("fofoca_pts", 0), GS.fama, GS.fama_title()])
	print("=== RESULTADO semente %d ===" % seed_v)
	for pid in ["adilson", "tonhao", "osvaldo"]:
		var c: Dictionary = GS.chars[pid]
		print("%s: nível %d, XP %d, %s, rep %d" % [pid, c["level"], c["xp"], GS.brl(c["money"]), c["rep"]])
	print("conquistas: ", GS.achievements)
	print("fiado: ", GS.fiado)
	print("tempo de jogo simulado: %.1f s reais x%.0f" % [Time.get_ticks_msec() / 1000.0, Engine.time_scale])
	for e in GS.log_choices: print("  - ", e["who"], ": ", e["text"])
	print("ERROS: ", errors.size())
	for e in errors: print("  !! ", e)
	get_tree().quit(1 if errors.size() > 0 else 0)


func _candidatos() -> Array:
	match GS.current:
		"adilson":
			return [["oficina", "tonhao"], ["oficina", "tonhao"], ["bar", "osvaldo"], ["bar", "sinuca"], ["bar", "firmino"],
				["rua", "bira"], ["rua", "nelsinho"], ["rua", "gumercindo"], ["rua", "delrey"], ["rua", "genivaldo"], ["rua", "expedito"], ["bar", "zemaria"], ["bar", "primas"], ["rua", "obra"], ["rua", "obra"], ["rua", "dirceu"], ["rua", "cicero"], ["rua", "tico"]]
		"tonhao":
			return [["oficina", "adilson"], ["oficina", GS.f("cliente", "beto")], ["oficina", GS.f("cliente", "beto")], ["bar", "osvaldo"],
				["bar", "sinuca"], ["rua", "bira"], ["bar", "firmino"], ["rua", "gumercindo"], ["rua", "expedito"], ["bar", "zemaria"], ["bar", "primas"], ["rua", "obra"], ["rua", "obra"], ["rua", "dirceu"], ["rua", "cicero"], ["rua", "tico"]]
		_:
			return [["bar", "balcao"], ["bar", GS.f("chato", "naldo")], ["bar", "radio"], ["bar", "gumercindo"], ["bar", "genivaldo"],
				["bar", "nelsinho"], ["bar", "sinuca"], ["bar", "firmino"], ["bar", "tonhao"], ["bar", "zemaria"], ["bar", "primas"], ["rua", "obra"], ["rua", "obra"]]
