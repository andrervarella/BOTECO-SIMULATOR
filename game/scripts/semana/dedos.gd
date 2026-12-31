extends RefCounted
## BICOS E ENRASCADAS DE DEDO (25/12/2026): cobrador da geladeira, grau com a marmita, bandeja do samba e chorar a carta.
## Cada um entra na história de um personagem e tem o final bom e o ruim prontos, os dois engraçados.

const MG := "res://scripts/minigames/%s.gd"
static func _hoje(k: String) -> bool: return int(GS.f(k, 0)) == int(GS.f("dia", 2))
static func _marca(k: String) -> void: GS.setf(k, int(GS.f("dia", 2)))

# ------------------------------------------------------------------ O CARNÊ DA GELADEIRA (Adilson, quinta de manhã; volta no sábado se escapou)
static func carne_pode(d: int) -> bool:
	return (d == 4 and not GS.f("carne_feito", false)) or (d == 6 and GS.f("carne_escapou", false) and not GS.f("carne_volta", false))

static func carne(S, M) -> void:
	var volta: bool = GS.f("carne_feito", false)
	GS.setf("carne_feito", true); M.clima("tensao")
	if volta:
		GS.setf("carne_volta", true)
		await M.narrate("Sábado. O Expedito voltou. Dessa vez ele alongou, tomou água e trouxe o sobrinho pra segurar o fio do microfone.")
	else:
		await M.narrate("Quinta de manhã. A loja que vendeu a geladeira pro Adilson descobriu que cobrador custa caro. Repórter com fome sai de graça.")
	var c: int = await M.choose("adilson", "O Expedito vem vindo com o microfone numa mão e o seu carnê na outra. Rosa. Com o seu nome completo.", [
		{"t": "Correr. Dívida cansada não alcança."}, {"t": "Pagar uma parcela e manter a dignidade (R$ 10)"}, {"t": "Oferecer a ex como fiadora, ao vivo", "tag": "METE O LOUCO"}])
	if c == 1:
		var p: float = minf(10.0, float(GS.c("adilson")["money"]))
		if p >= 10.0:
			GS.add_money(-p, "adilson", "parcela da geladeira")
			await M.desfecho("Faltam só quarenta e quatro", "Você pagou. O Expedito mostrou o recibo pra câmera e pediu palmas. A geladeira continua com a ex. A ex postou foto dela com a porta aberta.", {"moral": 6, "coragem": 2})
			return
		await M.narrate("Você abriu a carteira. Saiu um grampo e uma foto três por quatro. Sobrou correr.")
	elif c == 2:
		if await S._check("adilson", "coragem", 0.4, 0.1, "Fiadora ao vivo"):
			GS.setf("carne_escapou", false)
			await M.desfecho("Transferência de dívida", "O Expedito ligou pra ela no ar. Ela atendeu. Ela gritou tanto que a loja perdoou a parcela, a multa e o repórter. O Expedito pediu férias.", {"coragem": 14, "moral": 6, "malandragem": 4})
			return
		await M.narrate("O Expedito ligou pra ex. Ela disse que não conhece nenhum Adilson. E que ele ronca. Sobrou correr.")
	if not volta: await Chefes.entrada(M, "expedito")
	var r: Dictionary = await M.run_minigame(load(MG % "cobrador").new())
	if not volta: Chefes.sai(M)
	if r.get("win", false):
		GS.setf("carne_escapou", not volta)
		await M.desfecho("Notícia de última hora", "O Expedito parou no meio da rua, sem ar, e terminou a reportagem deitado. Manchete: 'DEVEDOR FOGE A PÉ, REPÓRTER FICA A PÉ'. Você ganhou %s." % ("a semana inteira de paz" if volta else "dois dias de paz"), {"coragem": 10, "malandragem": 6, "moral": 3})
		if not volta: await Chefes.vence(M, "expedito", "adilson")
	else:
		GS.setf("carne_escapou", false)
		var p2: float = minf(15.0, float(GS.c("adilson")["money"]))
		if p2 > 0.0: GS.add_money(-p2, "adilson", "carnê da geladeira, ao vivo")
		if p2 < 1.0: await M.desfecho("Pobre ao vivo", "O Expedito revirou seu bolso com o microfone ligado. Saiu um botão, uma bala e um boleto. A audiência ligou pra oferecer ajuda. A loja também chorou.", {"moral": 2, "coragem": 3}); return
		await M.desfecho("Pago ao vivo", "Você pagou %s com o microfone na boca, chorando, e o som ficou ótimo. A Dona Cotinha assistiu da janela e pela televisão. Disse que na televisão você tá mais gordo." % GS.brl(p2), {"moral": -4, "coragem": 3})

# ------------------------------------------------------------------ GRAU COM A MARMITA (Uélinton, a partir de quinta)
static func grau(S, M) -> void:
	_marca("grau_dia")
	var me: String = GS.current
	var r: Dictionary = await M.run_minigame(load(MG % "grau").new())
	var n: int = int(r.get("marmitas", 0)); var emo: float = float(r.get("emocao", 0.0)); var g: float = 3.0 * n + (5.0 if emo >= 0.45 and n > 0 else 0.0)
	var asp: String = {"adilson": "coragem", "tonhao": "marra", "osvaldo": "pulso"}[me]
	if g > 0.0: GS.add_money(g, me, "marmita no grau"); Sfx.play("moedas", -4)
	if n >= 2 and emo >= 0.45:
		await M.desfecho("Comida com emoção", "A Dona Neusa recebeu a marmita na porta, aplaudiu e pediu bis. Do grau. A comida ela nem abriu. Gorjeta: %s e um santinho." % GS.brl(g), {asp: 12, "moral": 4})
	elif n > 0:
		await M.desfecho("Marmita desmontada", "%s de 3. O feijão ficou espalhado em quatro quarteirões e o Fiado almoçou em todos. O Uélinton cobrou taxa de 'comida com vista'. Sobrou %s pra você." % ["Chegou 1" if n == 1 else "Chegaram %d" % n, GS.brl(g)], {asp: 6, "moral": -1})
	else:
		await M.desfecho("Entregou o cheiro", "Não chegou nenhuma. O Uélinton tocou a campainha, abriu a mochila vazia e falou: 'sente o aroma, senhora'. Ela deu duas estrelas. Uma era pelo sorriso.", {asp: 3, "moral": -4})
	if g > 0.0: await S.RL.oferece(S, M, g)
	await S._acao("levou marmita no grau")

# ------------------------------------------------------------------ BANDEJA DO SAMBA (Osvaldo, a partir de quarta)
static func bandeja_pode(me: String) -> bool: return me == "osvaldo" and int(GS.f("dia", 2)) >= 3 and not _hoje("bandeja_dia")

static func bandeja(S, M) -> void:
	_marca("bandeja_dia")
	await M.narrate("O Naldo juntou um pandeiro, um cavaquinho e três primos no fundo do bar. Entre o balcão e a mesa deles tem quarenta pessoas dançando. O garçom faltou. O garçom nunca existiu.")
	var r: Dictionary = await M.run_minigame(load(MG % "bandeja").new())
	var n: int = int(r.get("copos", 0)); var ch: float = float(r.get("cerveja", 0.0)); var rb: int = int(r.get("roubados", 0))
	var g: float = snappedf(3.0 * n * (0.5 + 0.5 * (ch * 6.0 / maxf(1.0, n))), 0.5)
	if g > 0.0: GS.add_money(g, "osvaldo", "rodada do samba"); Sfx.play("moedas", -4)
	if n >= 4 and ch >= 0.45:
		await M.desfecho("Bandeja de respeito", "Chegaram %d chopes de pé. O samba parou, fez um minuto de silêncio e voltou com uma música chamada 'Osvaldo não derrama'. Renderam %s. A música já tem três versões." % [n, GS.brl(g)], {"paciencia": 12, "resenha": 8, "moral": 4})
	elif n > 0:
		await M.desfecho("Chope espalhado", "%s, com mais espuma que história. O resto o pessoal que estava dançando usou de perfume.%s Rendeu %s." % ["Chegou 1" if n == 1 else "Chegaram %d" % n, " O Genivaldo bebeu %d no caminho e disse que foi evaporação." % rb if rb > 0 else "", GS.brl(g)], {"paciencia": 5, "resenha": 5})
	else:
		await M.desfecho("Chope de chão", "Não chegou nenhum. O Osvaldo passou o rodo, torceu no balde e ficou olhando pro balde tempo demais. O Genivaldo ofereceu dois reais.", {"paciencia": -4, "resenha": 10})
	await S._acao("levou a bandeja pro samba")

# ------------------------------------------------------------------ CHORAR A CARTA (Firmino)
static func chorar(S, M) -> void:
	_marca("chorar_dia")
	var me: String = GS.current
	var v: float = minf(8.0, floor(float(GS.c(me)["money"])))
	if v < 2.0:
		await M.say("firmino", "Sem um trocado não tem graça, sô. Volta quando tiver o que perder.")
		return
	await M.narrate("O Firmino puxou uma cadeira. O Nelsinho puxou outra, só pra 'ver'. Nesse bar ninguém nunca viu nada de graça. Valendo %s." % GS.brl(v))
	var r: Dictionary = await M.run_minigame(load(MG % "chorar").new())
	var asp: String = {"adilson": "malandragem", "tonhao": "marra", "osvaldo": "resenha"}[me]; var p: int = int(r.get("pontos", 0))
	if p > 0:
		var g: float = v * (2.0 if p >= 7 else 1.0)
		GS.add_money(g, me, "chorou a carta")
		await M.desfecho("Cara de paisagem", "Você ganhou %s sem mexer um músculo do rosto. O Firmino pediu pra encostar no seu pulso, pra ver se você tava vivo." % GS.brl(g), {asp: 12, "moral": 3})
	elif p == 0:
		await M.desfecho("Empate de mentiroso", "Ninguém ganhou, ninguém perdeu e ninguém falou a verdade. O Firmino chamou isso de 'uma tarde honesta'.", {asp: 6})
	else:
		GS.add_money(-v, me, "chorou a carta")
		await M.desfecho("Sobrancelha dedo-duro", "Perdeu %s. A sua cara mostrou a carta antes da sua mão. O Nelsinho já está vendendo aula de blefe com uma foto sua escrito 'ANTES'." % GS.brl(v), {asp: 4, "moral": -2})
	await S._acao("chorou a carta com o Firmino")

# ------------------------------------------------------------------ PNEU NA LADEIRA (freguês do Tonhão, dia sim, dia não)
static func pneu_hoje() -> bool: return int(GS.f("dia", 2)) >= 3 and int(GS.f("dia", 2)) % 2 == 1
static func pneu(M) -> Dictionary:
	await M.narrate("O carro parou no meio da ladeira, de roda murcha. O Tonhão calçou com um tijolo, uma melancia e um pedido pra Nossa Senhora.")
	return await M.run_minigame(load(MG % "pneu").new())

# ------------------------------------------------------------------ MASSA NA PAREDE (bico da obra do Vardeci, alternando com o tijolo)
static func massa_hoje() -> bool: return int(GS.f("dia", 2)) >= 3 and int(GS.f("dia", 2)) % 2 == 0
## Devolve quanto a obra andou.
static func massa(S, M, asp: String) -> int:
	var me: String = GS.current
	var r: Dictionary = await M.run_minigame(load(MG % "massa").new())
	var n: int = int(r.get("score", 0)); var z: int = int(r.get("zoio", 0)); var cb: float = float(r.get("cobertura", 0.0))
	var g: float = snappedf([3.0, 8.0, 12.0, 16.0][n], 0.5)
	if cb < 0.15: g = 0.0
	if g > 0.0:
		GS.add_money(g, me, "bico de massa na obra"); Sfx.play("moedas", -4)
		Sfx.say("vardeci", "comissao")
		await M.say("vardeci", "Bão sirviço! As outra metade é as comissão do mestre. O mestre é eu.")
	var oi: String = " O Vardeci levou %d na cara e chamou de máscara de beleza." % z if z > 0 else ""
	if n >= 3: await M.desfecho("Parede de novela", "Ficou tão reta que o Vardeci não reconheceu. Perguntou de quem era a casa.%s Já sem a comissão, sobrou %s. Ele pediu pra você não acostumar os outros." % [oi, GS.brl(g)], {asp: 12, "moral": 4})
	elif n == 2: await M.desfecho("Reboco com emoção", "Ficou boa de longe, no escuro e de costas. A tomada ficou dentro da parede, mas ainda dá choque, então funciona.%s Rendeu %s." % [oi, GS.brl(g)], {asp: 8, "moral": 2})
	elif n == 1: await M.desfecho("Arte moderna", "A parede ficou com onda. O Expedito quis cobrar ingresso.%s Rendeu %s e uma dor no pescoço em quem olha." % [oi, GS.brl(g)], {asp: 4})
	else: await M.desfecho("Queijo suíço", "Cobriu %d%% da parede. O resto cobriu o chão, a sua bota e o Fiado, que endureceu sentado e ficou bonito no jardim por dez minutos.%s Rendeu %s." % [int(cb * 100), oi, GS.brl(g)], {asp: 2, "moral": -3})
	return [1, 3, 6, 9][n]

# ------------------------------------------------------------------ OLHO NA JANELA (Dona Cotinha, a partir de quarta)
static func janela_pode() -> bool: return int(GS.f("dia", 2)) >= 3 and not _hoje("janela_dia")
static func janela(S, M) -> void:
	_marca("janela_dia")
	var me: String = GS.current
	var r: Dictionary = await M.run_minigame(load(MG % "janela").new())
	var asp: String = {"adilson": "labia", "tonhao": "labia", "osvaldo": "resenha"}[me]
	var mch: String = String(r.get("manchete", ""))
	if r.get("win", false):
		GS.setf("fofoca_pts", int(GS.f("fofoca_pts", 0)) + 12)
		await M.desfecho("Repórter de cortina", "Você ouviu quase tudo, e a Dona Cotinha ligou pra irmã na mesma hora. A irmã é meio surda e já espalhou assim: \"%s\"" % String(r.get("torta", mch)), {asp: 12, "moral": 4})
	elif int(r.get("pegos", 0)) >= 2:
		await M.desfecho("Ia chover", "Te viram atrás da cortina mais de uma vez. Em todas você disse que tava olhando o tempo. Fazia sol. Agora a rua inteira fala baixo quando você passa.", {asp: 3, "moral": -5})
	else:
		await M.desfecho("Edição criativa", "O que a Dona Cotinha não ouviu direito, ela entendeu torto. E espalhou assim: \"%s\" Metade do bairro acreditou. A outra metade pediu detalhes." % mch, {asp: 5, "moral": -2})
	if int(r.get("inteiras", 0)) > 0: await S._fofoca_quente()      # conversa inteira = uma fofoca que é verdade, pra usar na rádio
	await S._acao("espiou com a Dona Cotinha")

# ------------------------------------------------------------------ LAÇO DO CÍCERO (bico, uma vez por dia)
static func laco_pode() -> bool: return not _hoje("laco_dia")
static func laco(S, M) -> void:
	_marca("laco_dia")
	var me: String = GS.current
	await M.narrate("O moço da granja deixou a gaiola aberta. As galinhas olharam pra churrasqueira, fizeram a conta e foram embora a pé.")
	var r: Dictionary = await M.run_minigame(load(MG % "laco").new())
	var n: int = int(r.get("score", 0)); var g := 2.5 * n
	var asp: String = {"adilson": "coragem", "tonhao": "marra", "osvaldo": "pulso"}[me]
	if g > 0.0: GS.add_money(g, me, "laçou galinha pro Cícero"); Sfx.play("moedas", -4)
	if r.get("win", false):
		await M.desfecho("Vaqueiro de asfalto", "Você laçou %d bichos no meio da rua. O Cícero tirou o chapéu, chorou de saudade do sertão e pagou %s. Uma galinha pediu pra voltar." % [n, GS.brl(g)], {asp: 12, "moral": 4})
	else:
		await M.desfecho("Pão diferenciado", "As galinhas atravessaram na faixa, olhando pros dois lados. O Cícero serviu espeto de pão com farofa e vendeu tudo. Ninguém reclamou, por medo.%s" % (" Você ainda ganhou %s." % GS.brl(g) if g > 0.0 else ""), {asp: 4, "moral": -2})
	if g > 0.0: await S.RL.oferece(S, M, g)
	await S._acao("laçou galinha com o Cícero")
