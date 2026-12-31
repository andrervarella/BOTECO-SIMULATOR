extends RefCounted
class_name FilaLata
## DOMINGO, SETE E MEIA: O BAIRRO FAZ FILA NA LATA (22/12/2026).
## Antes do Beto chegar, até 4 vizinhos entram no bar por causa do que VOCÊ fez na semana.
## Quem você ajudou põe dinheiro; quem você enrolou vem só pra dizer que não vai pôr.
## Formato: [quem, condição, fala, reais na lata, comentário de quem tá no balcão]

const P := preload("res://scripts/semana/palco.gd")
const DP := preload("res://scripts/semana/despejo.gd")
const MAXIMO := 4

static func _tr(id: String) -> String: return String(GS.f("tr_" + id, ""))
static func _dom(q: String, d: int) -> int: return int(GS.f("dom_%s_%d" % [q, d], -1))

static func candidatos() -> Array:
	var L := []
	if GS.f("bike_socio", false): L.append(["uelinton", "Primeira semana da firma, tio! Lucro: sete reais. E um processo.", 7.0])
	elif GS.f("bike_dono_feito", false): L.append(["uelinton", "Achei cinco conto dentro do pneu da minha bike. Deve ser teu, tio. Põe aí.", 5.0])
	if _dom("m", 3) == 0: L.append(["nelsinho", "Tu devolveu meu avestruz, mermão. Toma cinco conto. Não acostuma.", 5.0])
	elif _dom("m", 3) == 1: L.append(["nelsinho", "Eu ia ajudar, rapá. Mas alguém sumiu com meu avestruz. Né, Adilson?", 0.0])
	if _dom("m", 6) == 0: L.append(["cotinha", "É pro rapaz que entregou meu bolo inteiro. Inteiro! Hoje em dia ninguém entrega nada inteiro.", 6.0])
	elif _dom("m", 6) == 1: L.append(["cotinha", "Eu ia dar dez reais. Aí eu lembrei do pão de forma. Boa noite.", 0.0])
	if _dom("m", 5) == 0: L.append(["naldo", "Tu me deu aquela caixa de som de graça, irmão. Hoje a serenata é pra lata, sô.", 5.0])
	elif _dom("m", 5) == 1 and _dom("t", 5) == 0: L.append(["naldo", "Eu paguei oitenta numa caixa que era de graça. Minha parte já foi, sô.", 0.0])
	if _tr("padre") == "bem": L.append(["padre", "Da coleta de hoje, meu filho. Deus sabe. O bispo não.", 6.0])
	if _tr("dentadura") == "bem": L.append(["firmino", "Ocês acharam meus dente. Sem bar, eu vou sorrir pra quem, uai?", 6.0])
	if _tr("vassoura") == "mal": L.append(["padre", "Vocês acusaram inocente por causa de vassoura. Eu vim só abençoar. De longe.", 0.0])
	if int(GS.f("familia_pontos", 0)) >= 1: L.append(["nalva", "É do cofrinho dos trigêmeos. Eles não sabem. E NINGUÉM aqui vai contar.", 6.0])
	elif int(GS.f("familia_pontos", 0)) <= -1: L.append(["nalva", "Vim só ver se tem túnel aqui também, Tonhão.", 0.0])
	if GS.f("volta_cliente_bom", false): L.append(["gumercindo", "Bah, o bairro inteiro viu o Tonhão consertar um carro. Isso merece registro e cinco pila, tchê.", 5.0])
	if GS.f("rubao_amigo", false): L.append(["rubao", "É nóis. Toma pra lata. Tchau brigadu.", 5.0])
	return L

static func _plateia(M, a, pos: Vector2) -> void:
	await P.vai(a, pos, 120.0)
	if is_instance_valid(a): a.face("w")

## No máximo 4: primeiro alterna quem dá e quem não dá, sem repetir pessoa.
static func escolhe(L: Array) -> Array:
	var da := L.filter(func(x): return float(x[2]) > 0.0)
	var nao := L.filter(func(x): return float(x[2]) <= 0.0)
	da.shuffle(); nao.shuffle()
	var out := []; var quem := {}
	for x in da.slice(0, MAXIMO - mini(1, nao.size())) + nao.slice(0, 1) + da.slice(MAXIMO - mini(1, nao.size())):
		if out.size() >= MAXIMO or quem.has(x[0]): continue
		quem[x[0]] = true; out.append(x)
	# quem recusa entra no meio, nunca por último: a fila termina pra cima
	out.sort_custom(func(a, b): return float(a[2]) < float(b[2]))
	if out.size() >= 3 and float(out[0][2]) <= 0.0:
		var x = out.pop_front(); out.insert(1, x)
	return out

## O Osvaldo na frente do balcão, a câmera nele (na porta, a caixa de fala tapava tudo). Vale pra noite inteira.
static func palco(M) -> void:
	if not P.liga(M) or M.map_id != "bar": return
	for i in 6: await M.get_tree().physics_frame   # a colisão do mapa anterior ainda existe por uns quadros e empurrava ele pra fora
	M.player.global_position = P.R(74, 104); M.player.face("e")
	M.cam_alvo = P.R(118, 128)
	# os outros dois também estão no bar: o povo fala com eles
	for x in [["adilson", P.R(62, 132)], ["tonhao", P.R(40, 150)]]:
		if M.npc(x[0]) == null and GS.current != x[0]: M.add_npc(x[0], x[1], "e")

static func cena(S, M) -> void:
	if GS.f("fila_feita", false): return
	GS.setf("fila_feita", true)
	await palco(M); Freguesia.livra_balcao(M)
	var L := escolhe(candidatos())
	if L.is_empty():
		await M.narrate("Domingo, sete e meia. A lata em cima do balcão. O Osvaldo olhou pra porta a noite toda. Só entrou vento. O vento também não botou nada.")
		return
	await M.narrate("Domingo, sete e meia. Falta meia hora pro Beto. A porta do bar abre. E não é o Beto.")
	var lata: Vector2 = P.R(84, 98)
	var total := 0.0
	for x in L:
		var pid: String = x[0]
		var a = null
		var ja: bool = M.npc(pid) != null
		var casa: Vector2 = M.npc(pid).global_position if ja else Vector2.ZERO
		if P.liga(M) and ResourceLoader.exists("res://assets/chars/%s.png" % pid):   # a Dona Cotinha fala da janela
			a = await P.entra(M, pid, casa if ja else P.R(128, 250), lata + Vector2(26, 4), 130.0)
			a.face("w")
		await M.say(pid, String(x[1]))
		var v: float = float(x[2])
		if v > 0.0:
			if a != null: P.joga(M, "nota", a.global_position + Vector2(0, -46), P.R(92, 56), 34.0, 0.4, 16.0)
			total += v
			GS.setf("lata_bar", DP.lata() + v)
			Sfx.play("moedas", -3)
			GS.toast.emit("+%s na lata. %s" % [GS.brl(v), DP.barra()], "xp")
			if a != null: await P.pula(a, 1, 8.0)
		else:
			Sfx.play("meme_grilo", -8)
			if a != null: await M.wait(0.7)
		if a != null:
			if ja: P.vai(a, casa, 120.0)
			else:
				_plateia(M, a, P.R(146 + 24 * L.find(x), 134))   # fica pra assistir
	GS.setf("fila_total", total)
	var deu := L.filter(func(x): return float(x[2]) > 0.0).size()
	if deu >= 2: await M.say("osvaldo", "Eu não tô chorando. É a fumaça da estufa. A estufa tá desligada, mas é a fumaça.")
