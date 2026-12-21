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
	print("== falhas: %d ==" % falhas)
	get_tree().quit(falhas)
