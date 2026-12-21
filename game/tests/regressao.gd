extends Node
## Testes de regressão (20/12/2026): cada bug ou regra de sensação de jogo corrigida ganha um teste aqui.
## Rodar: godot --headless --path . res://tests/regressao.tscn   (sai com o número de falhas)

var falhas := 0

func ok(cond: bool, nome: String) -> void:
	print(("  OK   " if cond else "  FALHOU ") + nome)
	if not cond: falhas += 1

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
	# 3) conserto: toque um pouco antes do verde conta (toque guardado)
	var C = load("res://scripts/minigames/conserto.gd")
	var mg = C.new("teste", 3, 3)
	add_child(mg)
	mg.zone_c = 0.5; mg.zone_w = 0.2; mg.speed = 1.0
	# ponteiro em 0.37 subindo (fora do verde, que começa em 0.4): t tal que 0.5-0.5cos(tπ)=0.37
	mg.t = acos(1.0 - 2.0 * 0.37) / PI
	mg._hit()
	ok(mg.hits == 1, "toque logo antes do verde conta como acerto")
	mg.zone_c = 0.5; mg.t = 0.0   # ponteiro no começo, longe do verde
	mg._hit()
	ok(mg.hits == 1, "toque longe do verde continua sendo erro")
	mg.queue_free()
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
	print("== falhas: %d ==" % falhas)
	get_tree().quit(falhas)
