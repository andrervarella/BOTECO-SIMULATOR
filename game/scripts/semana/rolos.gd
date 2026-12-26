extends RefCounted
## ROLOS DO DIA (25/12/2026): a bancada do Beto (bico) e o dobro ou nada do Nelsinho (depois de um bico pago).

const TETO_APOSTA := 8.0        # o Nelsinho não banca mais que isso: não pode decidir a semana sozinho

# ------------------------------------------------------------------ BANCADA DO BETO
static func bancada_pode(me: String) -> bool:
	return me != "osvaldo" and int(GS.f("dia", 2)) >= 3 and int(GS.f("bancada_dia", 0)) != int(GS.f("dia", 2))      # o Osvaldo não trabalha pra quem quer tomar o bar dele

static func bancada(S, M) -> void:
	var me: String = GS.current
	GS.setf("bancada_dia", int(GS.f("dia", 2)))
	await M.say("beto", "Bem legal, fii! Tô montando estoque pra loja. Cê me ajuda, eu pago por aparelho.", "gb_bico")
	var prim: bool = int(GS.f("mgv_bancada", 0)) == 0
	if prim: await M.narrate("A bancada fica na carroceria da caminhonete. Tem peça de quarenta celulares e nenhum celular.")
	var r: Dictionary = await M.run_minigame(load("res://scripts/minigames/bancada.gd").new(2 if prim else 3))
	var g: float = float(r.get("money", 0.0)); var v: int = int(r.get("vendidos", 0)); var n: int = int(r.get("total", 3))
	var asp: String = {"adilson": "malandragem", "tonhao": "gambiarra"}.get(me, "moral")
	if g > 0.0:
		GS.add_money(g, me, "bico na bancada do Beto"); Sfx.play("moedas", -4)
		await M.say("beto", "Toma aqui o seu. E não conta pro Osvaldo que cê trabalhou pra mim.", "gb_fim")
	if v >= n and (r.get("defeitos", []) as Array).is_empty():
		await M.desfecho("Técnico formado na carroceria", "Todos funcionaram. O Beto te pagou %s e ficou olhando pros celulares, emocionado: era a primeira vez que ele vendia uma coisa que prestava. O dinheiro dele cabe direitinho na lata do bar. Ele não pensou nisso." % GS.brl(g), {asp: 14, "moral": 3})
	elif v > 0:
		await M.desfecho("Defeito é função", "Você montou %d, %d saíram da bancada vendidos e pelo menos um voltou a pé. O Beto te pagou %s e anotou os defeitos no cardápio da loja, com preço." % [n, v, GS.brl(g)], {asp: 8, "moral": 1})
	else:
		Sfx.play("meme_trombone", -6)
		await M.desfecho("Assistência técnica zero", "Não vendeu nenhum. Um deles ligou sozinho de madrugada e pediu socorro. O Beto não te pagou, mas também não cobrou as peças. Ele não sabe de quem eram.", {asp: 3, "moral": -2})
	if g > 0.0: await oferece(S, M, g)      # antes do _acao: ele pode virar o turno
	await S._acao("montou celular na bancada do Beto")

# ------------------------------------------------------------------ DOBRO OU NADA
## Chamado depois de um bico pago. Aparece no máximo uma vez por dia, e nem todo dia.
static func oferece(S, M, ganhou: float, sempre := false) -> void:
	var d: int = int(GS.f("dia", 2)); var me: String = GS.current
	if ganhou < 3.0 or d < 3 or int(GS.f("dobro_dia", 0)) == d: return
	if not sempre and randf() > 0.5: return
	var ap: float = floor(minf(minf(ganhou, TETO_APOSTA), float(GS.c(me)["money"])))
	if ap < 2.0: return
	GS.setf("dobro_dia", d)
	await M.narrate("Você nem guardou o dinheiro ainda. O Nelsinho já está do seu lado, com uma moeda rodando entre os dedos.")
	var a: String = await S._menu("nelsinho", "Coé, sangue bom! Vi que tu ganhou um trocado. Bora no dobro ou nada? Só tu, eu e a moeda.", [
		{"t": "Bora! Aposto %s" % GS.brl(ap), "id": "sim"}, {"t": "Tô fora, Nelsinho", "id": "nao"}])
	if a != "sim":
		GS.toast.emit("Você guardou o dinheiro no bolso da frente e a mão no bolso de trás", "info")
		return
	await joga(S, M, ap)

## A partida em si (a demo também usa).
static func joga(_S, M, ap: float) -> void:
	var me: String = GS.current
	var mg = load("res://scripts/minigames/moeda.gd").new(ap)
	mg.tem_conta = me != "osvaldo" and float(GS.fiado.get("Nelsinho Caô", 0.0)) > 0.0
	var r: Dictionary = await M.run_minigame(mg)
	var g: float = float(r.get("ganho", 0.0)); var como: String = String(r.get("como", "perdeu"))
	var asp: String = {"adilson": "malandragem", "tonhao": "marra", "osvaldo": "resenha"}.get(me, "moral")
	if g > 0.0:
		GS.add_money(g - ap, me, "dobro ou nada do Nelsinho"); Sfx.play("moedas", -3)
		if como == "quebrou": await M.desfecho("Quebrou a banca", "Três seguidas. O Nelsinho pagou em moeda, vale-coxinha e uma nota de três reais. Você só reparou na de três quando já tinha agradecido. Ele foi embora a pé, contando que deixou você ganhar.", {asp: 14, "moral": 6})
		else: await M.desfecho("Parou na hora certa", "Você embolsou %s e saiu andando. É a única regra do jogo, e ninguém no bairro conhece." % GS.brl(g), {asp: 9, "moral": 3})
		return
	GS.add_money(-ap, me, "perdeu no dobro ou nada")
	match como:
		"fiado": await M.desfecho("Investimento de longo prazo", "O Fiado engoliu a sua nota de %s com a calma de quem já fez isso antes. O dinheiro volta amanhã cedo, no canteiro. Ninguém se ofereceu pra buscar." % GS.brl(ap), {asp: 4, "moral": 2})
		"conta":
			GS.fiado["Nelsinho Caô"] = maxf(0.0, float(GS.fiado.get("Nelsinho Caô", 0.0)) - ap)
			await M.desfecho("Pagou a conta dos outros", "O Nelsinho pegou a sua nota e, sem soltar o seu ombro, pagou o fiado dele com ela. O Osvaldo riscou o nome na caderneta e agradeceu a ele.", {asp: 4, "moral": -1})
		"deitou": await M.desfecho("A casa sempre ganha", "A moeda deitou e o Nelsinho recolheu tudo. A 'casa' é ele, em pé, na calçada, sem casa.", {asp: 3, "moral": -1})
		_: await M.desfecho("Nada, nada e nada", "Era dobro ou nada. Você ficou com a parte do nada. O Nelsinho te deu um tapinha nas costas e, por garantia, você conferiu se o relógio continuava aí.", {asp: 3, "moral": -1})
