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
