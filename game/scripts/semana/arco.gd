extends RefCounted
## Arco do Adilson (37 anos): a semana dele em capítulos, um por dia.
## Cada capítulo abre com um cartão de arte e uma meta curta, e fecha à meia-noite
## com um desfecho engraçado (bom ou ruim). Roda junto com a meta do bar (despejo),
## a fofoca, o Expedito e todo o resto da semana.

const ART := "res://assets/ui/capitulos/%s.png"
const TR := preload("res://scripts/semana/trilha.gd")

## dia -> capítulo
const CAPS := {
	2: {"m": "arrumar o 1º bico", "n": 1, "t": "Largado com a mala", "img": "cap1_largado",
		"meta": "Arrumar o primeiro bico. Qualquer dinheiro que entrar hoje conta.",
		"intro": "Terça. A ex ficou com a casa, a geladeira e o cachorro. O Adilson ficou com uma mala, um barraco de lona no terreno que era do avô e uma bicicleta que nem é dele."},
	3: {"m": "fazer R$ 30 hoje", "n": 2, "t": "Bico é bico", "img": "cap2_bico",
		"meta": "Fazer R$ 30 hoje: obra do Vardeci, corrida de Del Rey, aposta... vale tudo.",
		"intro": "Quarta. Currículo do Adilson: dirige Del Rey, carrega tijolo, sabe abrir cerveja com isqueiro. Hora de usar tudo."},
	4: {"m": "R$ 60 até a noite (pensão)", "n": 3, "t": "A pensão bateu na porta", "img": "cap3_pensao",
		"meta": "Ter R$ 60 no bolso até a noite pra pagar a pensão. Senão, o bar vai ter que te esconder.",
		"intro": "Quinta. Chegou o aviso: o Sargento Moreira vem hoje à noite cobrar três meses de pensão atrasada."},
	5: {"m": "tirar o Del Rey do guincho", "n": 4, "t": "Cadê o Del Rey?", "img": "cap4_guincho",
		"meta": "Recuperar o Del Rey do guincho.",
		"intro": "Sexta. O Adilson acorda, escova os dentes e olha pela janela. O Del Rey está indo embora pendurado num guincho."},
	6: {"m": "chamar a Sandra pro baile", "n": 5, "t": "Coração de segunda mão", "img": "cap5_baile",
		"meta": "Chamar a Sandra Furacão pro baile flashback sem passar vergonha.",
		"intro": "Sábado. Seis meses sem ninguém. Aí a Sandra Furacão passou na calçada e o coração do Adilson pegou no tranco."},
	7: {"m": "fechar a semana de cabeça erguida", "n": 6, "t": "Recomeço", "img": "cap6_recomeco",
		"meta": "Último dia: fechar a semana de cabeça erguida.",
		"intro": "Domingo. Uma semana atrás o Adilson desceu do ônibus sem nada. Hoje ele pelo menos tem dívida no bairro inteiro. Isso é raiz."},
}

static func _a() -> Dictionary: return GS.c("adilson")
static func dinheiro() -> float: return float(_a()["money"])

## Título curto para a HUD do Adilson.
static func meta_hud(dia: int) -> String:
	var c: Dictionary = CAPS.get(dia, {})
	if c.is_empty(): return ""
	return "CAP. %d: %s." % [c["n"], c["m"]]

## Abertura do capítulo do dia (manhã do Adilson).
static func abre(S, M, dia: int) -> void:
	var c: Dictionary = CAPS.get(dia, {})
	if c.is_empty() or GS.f("cap_aberto_%d" % dia): return
	GS.setf("cap_aberto_%d" % dia, true)
	GS.setf("cap_din0_%d" % dia, dinheiro())
	await M.chapter_card(int(c["n"]), c["t"], c["intro"], c["meta"], ART % c["img"])
	match dia:
		5: await _guincho(S, M)
		6: await _sandra(S, M)

## Fecho do capítulo do dia (meia-noite). Devolve true se deu bom.
static func fecha(S, M, dia: int) -> void:
	var c: Dictionary = CAPS.get(dia, {})
	if c.is_empty() or GS.f("cap_fechado_%d" % dia): return
	GS.setf("cap_fechado_%d" % dia, true)
	var ganho := dinheiro() - float(GS.f("cap_din0_%d" % dia, dinheiro()))
	var ok := false
	match dia:
		2:
			ok = ganho > 0.0
			if ok: await M.desfecho("Primeiro salário", "%s no bolso. O Adilson comprou um pastel e uma esperança. A esperança veio sem recheio." % GS.brl(ganho), {"moral": 5, "coragem": 5}, "", "adilson")
			else: await M.desfecho("Desempregado de carteirinha", "Passou o dia procurando bico. Achou três chicletes embaixo do colchão do barraco e um boleto da ex.", {"moral": -3}, "", "adilson")
		3:
			ok = ganho >= 30.0
			if ok: await M.desfecho("Bico é bico", "Fez %s num dia só. O Vardeci quis cobrar comissão de 'mestre do bico'. O Adilson disse que o mestre era ele. Os dois foram dormir ofendidos." % GS.brl(ganho), {"labia": 10, "moral": 5}, "", "adilson")
			else: await M.desfecho("Bico furado", "Fez %s. Pagou %s de pastel. O lucro foi a azia." % [GS.brl(maxf(ganho, 0.0)), GS.brl(6.0)], {"moral": -2}, "", "adilson")
		4:
			ok = GS.f("pensao_paga") or GS.f("pensao_escondido")   # o desfecho já saiu na cena do bar
		5:
			ok = GS.f("delrey_resgatado")
		6:
			ok = GS.f("sandra_ok")
			if ok: await M.desfecho("Sábado de flashback", "A Sandra dançou três músicas com ele. Na quarta ele pisou no pé dela. Ela riu. O Naldo cantou 'Coração de Segunda Mão' e o bar inteiro fez 'uuuuh'.", {"paquera": 15, "moral": 5}, "", "adilson")
			else: await M.desfecho("Sábado de sofrência", "A Sandra dançou com o Gumercindo. O Adilson dançou com a vassoura do Osvaldo. Nota da vassoura: 7.", {"paquera": 3}, "", "adilson")
	GS.setf("cap_ok_%d" % dia, ok)

static func capitulos_ok() -> int:
	var n := 0
	for d in [2, 3, 4, 5, 6]:
		if GS.f("cap_ok_%d" % d): n += 1
	return n

## Linha para o final da semana.
static func linha_final() -> String:
	var n := capitulos_ok()
	var t: String = ["Recomeço? Ainda não. Mas o colchão do barraco já tem o formato dele.",
		"Recomeço torto, mas recomeço. Igual a parede do Vardeci.",
		"Metade da vida no lugar. A outra metade tá na caderneta.",
		"Quase lá: carro, bico e coração pegando no tranco.",
		"Recomeço de respeito. O bairro já fala 'o Adilson' e não 'o largado'.",
		"Vida nova completa. A ex viu no grupo da família e mandou 'parabéns' com ponto final."][clampi(n, 0, 5)]
	return "Arco do Adilson: %d de 5 capítulos bem resolvidos. %s" % [n, t]

# --------------------------------------------------------------- Cap. 4: guincho
static func _guincho(S, M) -> void:
	TR.marca("pensao", not bool(GS.f("pensao_escondido", false)))
	await TR.eco(M, "guincho")
	if not GS.f("delrey_ok"):
		GS.setf("delrey_resgatado", true)
		return
	GS.setf("dr_guinchado", true); GS.setf("dr_pendente", false)
	await M.say("adilson", "Ô moço! Moço do guincho! Esse carro tem dono! O dono sou eu! De cueca, mas sou eu!", "v19_01")
	var tem := dinheiro() >= 40.0
	var opts := [
		{"t": "Ir no pátio e pagar a multa (R$ 40)" if tem else "Ir no pátio e pagar a multa (R$ 40: você não tem)"},
		{"t": "Pedir pro Tonhão resgatar na gambiarra", "tag": "METE O LOUCO"},
		{"t": "O Nelsinho diz que 'conhece um cara' no pátio"},
	]
	var c: int = await M.choose("adilson", "O Del Rey foi guinchado por estar em cima da calçada. Como recuperar?", opts)
	match c:
		0:
			if tem:
				GS.add_money(-40.0, "adilson", "multa do guincho")
				GS.setf("delrey_resgatado", true); GS.setf("dr_guinchado", false)
				await M.desfecho("Pátio do Detran", "Três horas de fila, duas senhas e um carimbo. O Del Rey voltou com um adesivo novo: 'VEÍCULO RECOLHIDO'. O Adilson achou bonito e deixou.", {"moral": 8}, "", "adilson")
			else:
				await M.desfecho("Pátio sem dinheiro", "O moço do pátio olhou a carteira do Adilson, olhou pra cara dele e ofereceu um copo d'água. Volta quando tiver R$ 40.", {"moral": -3}, "", "adilson")
		1:
			if randf() < 0.55 + 0.08 * GS.attr("tonhao", "gambiarra"):
				GS.setf("delrey_resgatado", true); GS.setf("dr_guinchado", false)
				Sfx.play("risada", -4)
				await M.desfecho("Resgate na gambiarra", "O Tonhão pulou o muro do pátio, fez ligação direta com um grampo de cabelo e saiu buzinando. O segurança acenou. Achou que era o dono. Tecnicamente era.", {"coragem": 15, "moral": -5}, "", "adilson")
				S._amz(5, "resgatou o Del Rey")
			else:
				Sfx.play("fracasso", -2)
				await M.desfecho("Guinchado de novo", "A gambiarra deu certo por 200 metros. Aí o guincho voltou e levou o Del Rey de novo. E o Tonhão junto, sentado no banco.", {"coragem": 5, "moral": -5}, "", "adilson")
		_:
			if randf() < 0.35 + 0.08 * GS.attr("adilson", "labia"):
				GS.setf("delrey_resgatado", true); GS.setf("dr_guinchado", false)
				await M.desfecho("O cara do Nelsinho", "O 'cara' era o primo do Nelsinho, que trabalha no pátio. Liberou o Del Rey por uma gelada e uma promessa de churrasco. O churrasco nunca vai acontecer.", {"labia": 12}, "", "adilson")
			else:
				Sfx.play("meme_trombone", -4)
				await M.desfecho("Ninguém conhece ninguém", "O Nelsinho 'conhecia um cara'. O cara não conhecia o Nelsinho. O Del Rey continua no pátio e o Nelsinho pediu R$ 5 pela consultoria.", {"labia": 3, "moral": -2}, "", "adilson")

# --------------------------------------------------------------- Cap. 5: Sandra
static func _sandra(S, M) -> void:
	TR.marca("guincho", bool(GS.f("delrey_resgatado", false)))
	await TR.eco(M, "sandra")
	await M.narrate("Na frente da padaria, a Sandra Furacão: cabelo ruivo, argola dourada, campeã de flashback do bairro. Olhou pro Adilson. Ou pro pão. Não dá pra saber.")
	var opts := [
		{"t": "Pedir pro Bira FM mandar uma dedicatória (R$ 5)"},
		{"t": "Usar a cantada que o Zé Maria ensinou", "tag": "METE O LOUCO"},
		{"t": "Ser sincero: 'tô quebrado, mas danço flashback'"},
	]
	var c: int = await M.choose("adilson", "Como chamar a Sandra pro baile de hoje?", opts)
	var ok := false
	match c:
		0:
			GS.add_money(-5.0, "adilson", "dedicatória na Bira FM")
			ok = randf() < 0.45 + 0.1 * GS.attr("adilson", "paquera")
			await M.say("bira", "Atenção, bairro! Uma dedicatória do Adilson... ex-Del Rey, ex-marido, ex-tudo... pra Sandra Furacão: 'te espero no flashback'. Que lindo. Que triste. Que lindo.")
			if ok: await M.say("adilson", "Ela riu! Riu de nervoso ou riu de mim? Tanto faz, riu!", "v19_02")
			else: await M.say("adilson", "Ela trocou de calçada. A calçada de lá nem tem sombra.", "v19_03")
		1:
			ok = randf() < 0.2
			await M.say("adilson", "Ô Sandra... teu pai é mecânico? Porque tu deixou meu motor batendo.", "v19_04")
			if ok: await M.say("adilson", "Ela gargalhou! Disse que foi a cantada mais ruim que ela já ouviu. Ruim de um jeito bom!", "v19_05")
			else: await M.say("adilson", "Ela disse que o pai dela é pastor. E que o meu motor é problema meu.", "v19_06")
		_:
			ok = randf() < 0.5 + 0.08 * GS.attr("adilson", "moral")
			await M.say("adilson", "Sandra, vou ser sincero: tô quebrado, durmo numa obra e meu carro foi guinchado ontem. Mas dois pra lá, dois pra cá eu ainda sei.", "v19_07b")
			if ok: await M.say("adilson", "Ela disse que homem sincero no bairro é mais raro que fiado pago. Hoje à noite tem flashback!", "v19_08")
			else: await M.say("adilson", "Ela disse que sinceridade demais também assusta. E foi comprar pão.", "v19_09")
	GS.setf("sandra_ok", ok)
	if ok: GS.toast.emit("A Sandra topou o baile flashback!", "level")
