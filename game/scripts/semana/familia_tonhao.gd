extends RefCounted
## FAMÍLIA DO TONHÃO (21/12/2026): Dona Nalva (a esposa, braba), Kellyane (16, quer dinheiro pra tudo),
## Tonhão Júnior (12, desmonta tudo "igual o pai") e os trigêmeos Wesley, Wellington e Wanderson,
## que ninguém sabe diferenciar, nem a mãe. A Nalva liga uma vez por tarde, no meio do serviço.
## Toda escolha tem os dois desfechos prontos; o Tonhão sempre entra numa fria.

const LIGACOES := [
	{"id": "mistura",
	 "fala": "TONHÃO! Cadê a mistura? Os meninos tão comendo arroz com Ki-Suco. O Wanderson já tá chamando o Ki-Suco de 'carne de uva'!",
	 "a": ["Prometer frango assado hoje (R$ 15)", "Fingir que a ligação tá caindo: 'tchhhh... Nalva... túnel...'"],
	 "bem_a": ["Frango de padaria", "O Tonhão chegou com um frango assado. Os cinco atacaram antes da Nalva pôr na mesa. Sobrou o pescoço pro Tonhão. Ele chamou de 'a parte nobre'."],
	 "bem_b": ["Túnel imaginário", "A Nalva acreditou no túnel. A oficina não tem túnel. O bairro não tem túnel. Mas a Nalva desligou."],
	 "mal_b": ["Ao vivo na Bira FM", "A Nalva ligou na Bira FM: 'TONHÃO, EU SEI QUE NÃO TEM TÚNEL NA OFICINA!'. O bairro inteiro ouviu. O Firmino pediu pra repetir."]},
	{"id": "excursao",
	 "fala": "A Kellyane tá aqui do lado chorando. A excursão da escola pro zoológico é amanhã e custa vinte. Ela disse que se não for, vai morar com a tia em Cuiabá.",
	 "a": ["Mandar os vinte (R$ 20)", "Dizer que o zoológico fechou porque a girafa fugiu"],
	 "bem_a": ["Pai do ano", "A Kellyane foi pro zoológico, tirou 200 fotos e postou só uma: o macaco. Legenda: 'parecido com meu pai'. Mas marcou ele. Isso é amor."],
	 "bem_b": ["A girafa fugitiva", "A Kellyane acreditou e contou pra escola toda. A diretora ligou no zoológico pra confirmar. A girafa tá lá. A diretora agora acha que a escola toda é mentirosa."],
	 "mal_b": ["Status da filha", "A Kellyane postou no status: 'meu pai inventa girafa pra não pagar excursão'. 300 visualizações. Uma é da Nalva. Outra é do Beto, que mandou um emoji de risada."]},
	{"id": "juninho",
	 "fala": "A diretora ligou. O Tonhão Júnior desmontou o ventilador da sala 'pra ver como funciona'. Igualzinho você. Vai lá buscar esse menino AGORA.",
	 "a": ["Largar a oficina e ir buscar (gasta 1 ação)", "Mandar o Adilson buscar no seu lugar"],
	 "bem_a": ["Pai presente", "O Tonhão foi, olhou o ventilador desmontado e montou de volta na frente da diretora. Sobrou um parafuso. Ele botou no bolso. 'É reserva', disse. A diretora aplaudiu de medo."],
	 "bem_b": ["Tio Adilson", "O Adilson buscou o menino certo, de Del Rey, com a buzina tocando sozinha. O Juninho achou o máximo e agora quer ser 'divorciado igual o tio Adilson'."],
	 "mal_b": ["Menino errado", "O Adilson buscou o menino errado. Devolveu. Buscou outro errado. Na terceira, a diretora chamou o Conselho Tutelar e o Adilson saiu correndo com o Juninho certo no colo."]},
	{"id": "trigemeos",
	 "fala": "Os trigêmeos quebraram a janela do Seu Dirceu jogando bola. Ele tá aqui na porta dizendo que no tempo dele janela durava trinta anos. Qual dos três foi? NÃO SEI, TONHÃO, ELES SÃO IGUAIS!",
	 "a": ["Pagar a janela do Dirceu (R$ 20)", "Dizer que foi o vento"],
	 "bem_a": ["Vidraceiro da família", "O Tonhão pagou a janela. O Dirceu deu um sermão de quarenta minutos sobre vidro temperado. Os trigêmeos dormiram. O Tonhão também."],
	 "bem_b": ["Vento traiçoeiro", "O Dirceu aceitou que foi o vento. Saiu falando do vento de 1987 que levou a caixa d'água dele. Os trigêmeos ganharam folga. O vento levou a culpa."],
	 "mal_b": ["Vento com chuteira", "O Dirceu achou a bola dentro da sala, com 'WESLEY' escrito. Os três juram que são o Wellington. O Tonhão pagou a janela e um chinelo novo pra Nalva usar neles."]},
	{"id": "casamento",
	 "fala": "Tonhão, que dia é hoje? Pensa bem antes de responder. Pensa MUITO bem. Eu tô com um bolo na mão, e bolo também voa.",
	 "a": ["Arriscar: 'aniversário de casamento!' (flor, R$ 10)", "Responder 'domingo', com firmeza"],
	 "bem_a": ["Vinte e dois anos de chinelo", "Acertou. Mandou uma flor do Zizico. Era de plástico. A Nalva gostou: 'essa pelo menos você não mata'."],
	 "bem_b": ["Domingo é todo dia", "Ele disse 'domingo' e emendou: 'com você, todo dia é domingo'. A Nalva ficou sem resposta pela primeira vez em vinte e dois anos. O Tonhão também."],
	 "mal_b": ["O bolo voou", "O bolo chegou na oficina antes da Nalva. Pela janela. Era de cenoura. O Tonhão disse que tava bom, e isso piorou."]},
]

static func ja_ligou_hoje() -> bool: return int(GS.f("nalva_dia", 0)) == int(GS.f("dia", 2))

## A Nalva liga no meio da tarde do Tonhão (depois da 1ª ação), uma vez por dia, de quarta em diante.
static func pode(S) -> bool:
	return GS.current == "tonhao" and int(GS.f("dia", 2)) >= 3 and not ja_ligou_hoje() and int(GS.f("acoes", 3)) == 2

static func liga(S, M) -> void:
	GS.setf("nalva_dia", int(GS.f("dia", 2)))
	var n: int = int(GS.f("nalva_n", 0))
	GS.setf("nalva_n", n + 1)
	var L: Dictionary = LIGACOES[4 if int(GS.f("dia", 2)) == 7 else n % 4]   # domingo é o aniversário de casamento
	Sfx.play("meme_boing", -6)
	M.shake(3.0, 0.25)
	if not M.auto and M.player:   # o Tonhão pula de susto a cada toque do telefone
		for i in 3:
			var tw: Tween = M.create_tween()
			tw.tween_property(M.player, "position:y", M.player.position.y - 8.0, 0.08)
			tw.tween_property(M.player, "position:y", M.player.position.y, 0.08)
			await tw.finished
			await M.wait(0.18)
	await M.say("tonhao", "TRIIIIM! TRIIIIM! ...Oxe, é a Nalva. Se eu não atender é pior, meu rei. Se eu atender também.")
	await M.say("nalva", String(L["fala"]))
	var c: int = await M.choose("tonhao", "A Nalva tá esperando. O cliente também. O Fiado também, mas ele espera qualquer coisa.", [
		{"t": String(L["a"][0])},
		{"t": String(L["a"][1]), "tag": "METE O LOUCO"}])
	var id: String = String(L["id"])
	if c == 0:
		var custo: float = {"mistura": 15.0, "excursao": 20.0, "trigemeos": 20.0, "casamento": 10.0}.get(id, 0.0)
		if custo > 0.0: GS.add_money(-custo, "tonhao", "família")
		if id == "juninho": GS.setf("acoes", maxi(1, int(GS.f("acoes", 2)) - 1))
		await M.desfecho(String(L["bem_a"][0]), String(L["bem_a"][1]), {"moral": 8, "honestidade": 5}, "família", "tonhao")
		GS.setf("familia_pontos", int(GS.f("familia_pontos", 0)) + 1)
	else:
		var ok: bool = await S._check("tonhao", "labia", 0.4, 0.08, "Enrolar a Nalva")
		if ok:
			if id == "juninho": S._amz(3, "buscou o Juninho")
			await M.desfecho(String(L["bem_b"][0]), String(L["bem_b"][1]), {"labia": 10, "moral": 2}, "família", "tonhao")
		else:
			Sfx.play("fracasso", -2)
			if id == "juninho": S._amz(-3, "buscou o menino errado")
			await _nalva_chega(M)
			await M.desfecho(String(L["mal_b"][0]), String(L["mal_b"][1]), {"labia": 3, "moral": -6}, "família", "tonhao")
			GS.setf("familia_pontos", int(GS.f("familia_pontos", 0)) - 1)

## Epílogo do Tonhão no domingo (depende de como ele tratou a família na semana).
static func epilogo() -> String:
	var p: int = int(GS.f("familia_pontos", 0))
	if p >= 2:
		return "TONHÃO: a Nalva pendurou na parede da oficina um quadro: 'Melhor marido do bairro (empatado com ninguém)'. Os trigêmeos desenharam. Parece um macaco de macacão."
	if p >= 0:
		return "TONHÃO: domingo de almoço em família. O frango veio, a Kellyane postou, o Juninho desmontou o liquidificador. A Nalva disse 'pelo menos tá em casa'. É o máximo de elogio que existe."
	return "TONHÃO: a Nalva trocou o toque do celular dele por 'Tonhão, atende!' gravado por ela. Toca alto, no meio da missa, no meio do truco, no meio do conserto. Ele nunca mais deixou de atender."


## Enrolou e não colou: a Nalva aparece em pessoa, de chinelo na mão. Tonhão foge em círculo.
static func _nalva_chega(M) -> void:
	if M.auto or M.player == null: return
	var p: Vector2 = M.player.global_position
	var n = M.add_npc("nalva", p + Vector2(-150, 0), "e")
	n.set_meta("cena", true)
	Sfx.play("porta", -4)
	await n.walk_to(p + Vector2(-24, 0), 120.0)
	for i in 3:
		Sfx.play("meme_bonk", -4); M.shake(4.0, 0.15)
		var tw: Tween = M.create_tween()
		tw.tween_property(M.player, "position:x", M.player.position.x + 10.0, 0.07)
		tw.tween_property(M.player, "position:x", M.player.position.x, 0.07)
		await tw.finished
		await M.wait(0.15)
	await M.say("nalva", "TONHÃO! Em casa a gente conversa. Conversa eu, você escuta.")
	await n.walk_to(p + Vector2(-170, 0), 110.0)
	M.remove_npc("nalva")
