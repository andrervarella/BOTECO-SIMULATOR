extends RefCounted
## DEMO (25/12/2026, pedido do André): link separado, até ~20 min, pra pessoa jogar no celular e querer mandar pra outra.
## Começa no começo de verdade do jogo (mala, cueca, bicicleta, engradados, cobrar o Tonhão). Quando o Adilson sai da
## oficina, em vez dos capítulos 2 e 3 ela costura os melhores momentos numa história só, sem tempo morto:
## desculpa do Tonhão > lupa no Tico > vira paisagem > Genivaldo no gol > dobro ou nada > Del Rey > aviso de despejo (gancho).
## No fim: "que figura do bairro é você?", com cartão pra mandar no grupo. Liga com GS.demo_jogo.

const P := preload("res://scripts/semana/palco.gd")
const Abre := preload("res://scripts/semana/abre_cena.gd")
const RL := preload("res://scripts/semana/rolos.gd")
const TZ := preload("res://scripts/semana/tiozada.gd")
const MG := "res://scripts/minigames/%s.gd"
const ETAPAS := ["dj_desculpa", "dj_tico", "dj_sargento", "dj_goleiro", "dj_moeda", "dj_conserto", "dj_final"]
const TITULOS := {"dj_desculpa": "Tá pronto, só falta montar", "dj_tico": "Procedência duvidosa", "dj_sargento": "Três meses de pensão",
	"dj_goleiro": "O goleiro que sobrou", "dj_moeda": "Dobro ou nada", "dj_conserto": "Agora vai", "dj_final": "Sete da manhã"}
const HORAS := [930, 960, 990, 1020, 1060, 1070, 420]      # minutos do dia: tudo na mesma tarde, e a manhã seguinte
static func R(x: float, y: float) -> Vector2: return Vector2(x * 1.5, y * 1.5)

# ------------------------------------------------------------------ CONTADOR (26/12/2026, igual ao da demo do Fiado, BF-DEC-046)
## Passos: "jogou" (tocou em começar), "terminou", "compartilhou", "de-novo". Anônimo; a página soma cada um 1 vez por visita.
static func marca(passo: String) -> void:
	if GS.demo_jogo and OS.has_feature("web"): JavaScriptBridge.eval("window.demoMarca&&demoMarca('%s')" % passo, true)
	elif GS.demo_jogo: print("MARCA ", passo)      # fora da web só aparece no teste

## Até onde a pessoa chegou (28/12/2026): conta quando cada parte COMEÇA. Numerado pra ler em ordem no painel; entre um número e o seguinte está quem desistiu.
const PARTES := {"a1_mala": "p01-mala", "a1_cueca": "p02-cueca", "a1_intro": "p03-rua", "a1_bico": "p04-osvaldo", "a1_crates": "p05-engradados", "a1_pagar": "p06-pagamento", "a1_cobrar": "p07-cobrar-tonhao", "dj_desculpa": "p08-desculpa", "dj_tico": "p09-tico", "dj_sargento": "p10-sargento", "dj_goleiro": "p11-goleiro", "dj_moeda": "p12-moeda", "dj_conserto": "p13-delrey", "dj_final": "p14-final"}
static func parte(passo: String) -> void:
	if PARTES.has(passo): marca(PARTES[passo])

# ------------------------------------------------------------------ PLACAR (pra dizer que figura do bairro é o jogador)
static func soma(k: String, n := 1) -> void: GS.setf("dj_n_" + k, int(GS.f("dj_n_" + k, 0)) + n)
static func n(k: String) -> int: return int(GS.f("dj_n_" + k, 0))
static func conta(op: Dictionary) -> void:
	var tag: String = String(op.get("tag", ""))
	soma("louco" if tag == "METE O LOUCO" else ("calmo" if tag == "" or tag == "HONESTO" else "pilha"))
static func placar(mk: String, r: Dictionary) -> void:
	soma("jogos")
	if bool(r.get("win", int(r.get("score", 0)) >= 2)): soma("vitorias")
	if mk == "equilibra": GS.setf("dj_cacos", int(r.get("total", 0)) - int(r.get("score", 0)))
	elif mk == "goleiro": GS.setf("dj_defesas", int(r.get("defesas", 0)))
	elif mk == "lupa": GS.setf("dj_lupa", int(r.get("score", 0)))

# ------------------------------------------------------------------ ROTEIRO
static func segue(S, M, de := "dj_desculpa") -> void:
	for i in range(maxi(0, ETAPAS.find(de)), ETAPAS.size()):
		var e: String = ETAPAS[i]
		GS.step = e; GS.minutes = HORAS[i]; GS.changed.emit()
		if e != "dj_desculpa": GS.save_game()
		M.state = "busy"; M.refresh_objective()
		match e:
			"dj_desculpa": await _desculpa(S, M)
			"dj_tico": await _tico(S, M)
			"dj_sargento": await _sargento(S, M)
			"dj_goleiro": await _goleiro(S, M)
			"dj_moeda": await _moeda(S, M)
			"dj_conserto": await _conserto(S, M)
			"dj_final": await _final(S, M)

## Continuar uma demo salva: volta no começo da etapa.
static func retoma(S, M) -> void:
	M.fader.color.a = 0.0
	if GS.f("dj_fim", false): M.menus.open_demo_fim(); return      # já terminou: direto pro resultado
	if GS.step != "dj_desculpa" and GS.current != "adilson":
		GS.current = "adilson"; M._make_player("adilson")
	await M.go_map("oficina" if GS.step in ["dj_desculpa", "dj_conserto"] else ("bar" if GS.step in ["dj_goleiro", "dj_moeda"] else "rua"), "porta" if GS.step in ["dj_desculpa", "dj_conserto", "dj_goleiro", "dj_moeda"] else "oficina", false, false)
	await segue(S, M, GS.step)

static func _desculpa(S, M) -> void:
	if GS.current != "tonhao":
		await M.switch_to("tonhao", "oficina", "porta", "O Adilson saiu bufando. E lá vem outro freguês com outro carro atrasado.")
	M.state = "busy"
	M.player.global_position = R(186, 130); M.player.face("s")
	var b = M.add_npc("beto", R(128, 236), "n")
	await b.walk_to(R(128, 176), 80)
	b.face("e"); M.player.face_to(b.global_position)
	await M.say("beto", "Ô, Tonhão! Cadê minha caminhonete? Tá lá fora há três dias afogando que nem pato!", "f_caminhonete")
	var r: Dictionary = await M.run_minigame(load(MG % "desculpa").new("beto", 3))
	if r.get("win", false):
		await M.desfecho("O sinal da enrolação", "O Beto deixou dez de sinal e foi embora feliz. Amanhã volta. Depois de amanhã também. É um relacionamento.", {"labia": 15, "honestidade": -10})
	else:
		Sfx.play("fracasso", -4)
		await M.desfecho("Não colou", "O Beto gravou a desculpa no celular e mandou no grupo do bairro. Já virou figurinha. Tem até versão remix.", {"labia": -5, "moral": -5})
	await S._beto_capinha(b)
	await b.walk_to(R(128, 250), 100)
	M.remove_npc("beto")

static func _tico(_S, M) -> void:
	await M.switch_to("adilson", "rua", "oficina", "Quatro da tarde. O Tonhão te chamou da porta da oficina. Ele tá sorrindo. Isso nunca é bom.")
	M.state = "busy"
	var pj: Vector2 = M.player.global_position
	var t = M.add_npc("tonhao", pj + Vector2(-60, 0), "e"); M.player.face("w")
	await M.say("tonhao", "Adilson! Achei o defeito, meu rei. É a bobina. Me arruma um aspirador velho, que eu tiro o motor e faço uma.")
	await M.say("adilson", "Aspirador? No meu carro, Tonhão?")
	await M.say("tonhao", "Carro, aspirador... tudo é motor, véi. Só muda a poeira.")
	await P.vai(t, pj + Vector2(-60, -30), 90.0); M.remove_npc("tonhao")
	Sfx.play("meme_scratch", -6)
	var tc = await P.entra(M, "tico", pj + Vector2(230, 20), pj + Vector2(64, 4), 130.0)
	P.vira(tc, M.player); P.vira(M.player, tc)
	await M.say("tico", "Ó, ó, chega aí, cachorro. Tico Desapego, empreendedor do bairro. Tudo que tu precisar eu arrumo. Tudo que tu não precisar eu arrumo também. Satisfação, é nós.", "n01")
	var it: Dictionary = TZ.TICO_ITENS[0]
	await M.say("tico", String(it["pitch"]), "pitch_aspirador")
	await M.say("tico", "Nem pra mim nem pra você: me dá cento e vinte conto e o bagulho é teu.", "pede_aspirador")
	var c: int = await M.choose("adilson", "Cento e vinte. Você tem %s." % GS.brl(float(GS.c("adilson")["money"])), [
		{"t": "Isso aí não é roubado não, né, Tico?"},
		{"t": "Tá caro, hein! Tá caro, nossa!", "tag": "DUVIDO!"},
		{"t": "Oferecer meio pastel mordido", "tag": "METE O LOUCO"}])
	match c:
		0:
			await M.say("adilson", "Isso aí não é roubado não, né, Tico?", "pg_roubo")
			await M.say("tico", TZ.DESCULPAS[0], "desc0")
		1:
			await M.say("adilson", "Tá caro, hein! Tá caro, nossa!", "pg_caro")
			await M.say("tico", "Tu gosta de me humilhar, né, mano?")
		2: await M.say("tico", "Meio pastel?! Mordido?! Tá me achando com cara de quê, mano?")
	await M.narrate("Você tira do bolso a lupa de ler jornal que o Seu Firmino esqueceu no balcão. O Tico para de roer a unha.")
	var r: Dictionary = await M.run_minigame(load(MG % "lupa").new("aspirador", 120.0))
	var pr: float = float(r.get("preco", 120.0)); var tem: float = floor(float(GS.c("adilson")["money"])); var furos: int = int(r.get("score", 0))
	if pr > tem:
		await M.say("tico", "Não tem? Nem isso? Me dá o que tiver, cachorro, eu aceito até moeda.", "n07")
	var paga: float = maxf(0.0, minf(pr, maxf(0.0, tem - 5.0)))      # sempre sobra o dinheiro da passagem
	if paga > 0.0: GS.add_money(-paga, "adilson", "comprou o aspirador do Tico")
	if paga <= 0.0:
		await M.desfecho("Comprou no fiado do Tico", "O Tico olhou o seu bolso, suspirou e te deu o aspirador. 'Leva, cachorro. Me paga em respeito.' Você acaba de dever até pra quem não tem nota.", {"malandragem": 8, "moral": 2})
	elif furos >= 2:
		await M.desfecho("Perito em porcaria", "Você provou, com documento e lupa, que o aspirador não presta. E comprou. %s por uma máquina que só sopra. O Tico chorou, mas era alergia ao pó que ela espalhou." % GS.brl(paga), {"malandragem": 12, "moral": 3})
	else:
		await M.desfecho("Freguês ideal", "Você pagou %s, agradeceu e ainda recomendou pros amigos. O Tico tirou uma foto sua pra colocar na parede. Ele não tem parede." % GS.brl(paga), {"moral": 2, "malandragem": 3})
	M.remove_npc("tico")

static func _sargento(S, M) -> void:
	Sfx.play("meme_apito", -4)
	await M.narrate("Você não andou dez passos com o aspirador e ouviu o apito. Do outro lado da rua, um quepe. Era pior que o dono do aspirador: era a pensão.")
	await M.go_map("bar", "porta")
	M.state = "busy"
	var os = P.quem(M, "osvaldo")
	M.player.global_position = R(96, 132); M.player.face("n")
	if os: os.face("s")
	M.clima("tensao")
	await M.say("adilson", "Osvaldo! Me esconde! O sargento tá vindo com o mandado da pensão! Três meses atrasada!", "x02")
	await M.say("osvaldo", "Três meses? Tu deve mais pra mim do que pra tua ex! ...Tá, entra. Mas isso vai pra caderneta.", "x15")
	await M.say("genivaldo", "Pega a caixa de fantasia do carnaval, Adilson! Vira enfeite. Enfeite ninguém cobra.", "pz_caixa")
	var r: Dictionary = await M.run_minigame(load(MG % "pensao").new())
	GS.setf("dj_sarg", r.get("win", false))
	if r.get("win", false):
		await M.desfecho("O bar protege os seus", "O sargento pendurou o quepe em você, olhou de longe, achou bonito e foi embora careca. O quepe ficou no bar. O Osvaldo anotou 'enfeite' na caderneta e cobrou aluguel.", {"malandragem": 10, "moral": 4})
	else:
		Sfx.play("fracasso", -2)
		var PP: Dictionary = S.semana.PAISAGEM_PERDEU
		await M.desfecho("Pensão não perdoa", String(PP.get(String(r.get("disfarce", "")), PP["santo"])) + " O bar fez vaquinha e pagou. Agora você deve pro bar inteiro, e a ex mandou print no grupo da família.", {"moral": 5, "coragem": 3})

static func _goleiro(_S, M) -> void:
	if M.map_id != "bar": await M.go_map("bar", "porta")
	M.state = "busy"
	await M.say("osvaldo", "Te escondi. Agora tu me deve. O goleiro do time foi num batizado e só sobrou o Genivaldo.")
	await M.narrate("Semifinal da várzea: Unidos do Fiado contra Real Matismo. Botaram uma luva no Genivaldo. Ele botou na mão errada e não largou a latinha.")
	await M.say("genivaldo", "Eu não tô bêbado... eu tô concentrado. Pode chutar que eu pego. Qual das três bolas é a de verdade?", "gol")
	var c: int = await M.choose("adilson", "A torcida tá apostando. Em quem você bota fé?", [
		{"t": "No Genivaldo. Ele merece uma chance."}, {"t": "No juiz. Ele também tá bêbado.", "tag": "DUVIDO!"}, {"t": "Na cara do Genivaldo. Especificamente.", "tag": "METE O LOUCO"}])
	if c == 2: await M.narrate("O bairro achou a aposta técnica. O banqueiro anotou: 'cara, três ou mais'.")
	var r: Dictionary = await M.run_minigame(load(MG % "goleiro").new())
	var d: int = int(r.get("defesas", 0)); var ganhou: float = 8.0 if d >= 3 else 4.0
	GS.add_money(ganhou, "adilson", "aposta na várzea" if d >= 3 else "carregar o goleiro")
	if d >= 3:
		var art := "res://assets/endings/desfecho_genivaldo_heroi.jpg"
		if ResourceLoader.exists(art): M.DESFECHO_ART_EXTRA["Herói sem dente"] = art
		await M.desfecho("Herói sem dente", "O Genivaldo pegou %d com a cara. Foi carregado no ombro e derrubado duas vezes. Perguntou quanto tava o jogo e quem era ele. A aposta te rendeu %s." % [d, GS.brl(ganhou)], {"moral": 10, "coragem": 5})
	else:
		await M.desfecho("Goleiro intacto", "O Genivaldo pegou %d de 6. Em compensação, a cara dele tá novinha. Ele acha que isso é vitória. Te deram %s pra carregar ele pra casa." % [d, GS.brl(ganhou)], {"moral": 3, "coragem": 3})

static func _moeda(_S, M) -> void:
	if M.map_id != "bar": await M.go_map("bar", "porta")
	M.state = "busy"
	var me: float = floor(float(GS.c("adilson")["money"])); var ap: float = clampf(minf(me, RL.TETO_APOSTA), 2.0, RL.TETO_APOSTA)
	if me < 2.0: return
	await M.narrate("Você nem guardou o dinheiro ainda. O Nelsinho já está do seu lado, com uma moeda rodando entre os dedos.")
	var c: int = await M.choose("nelsinho", "Coé, sangue bom! Vi que tu ganhou um trocado. Bora no dobro ou nada? Só tu, eu e a moeda.", [
		{"t": "Bora! Aposto %s." % GS.brl(ap)}, {"t": "Tá maluco? Esse dinheiro é da passagem."}, {"t": "Só se tu apostar o chapéu", "tag": "METE O LOUCO"}])
	if c == 1: await M.narrate("O Nelsinho disse 'então é só pra treinar'. Quando você viu, a sua nota já estava em cima do balcão.")
	elif c == 2:
		await M.narrate("O Nelsinho segurou o chapéu com as duas mãos. 'O chapéu não. Mas o resto eu topo.'")
	GS.fiado["Nelsinho Caô"] = maxf(62.0, float(GS.fiado.get("Nelsinho Caô", 0.0)))
	var antes: float = float(GS.c("adilson")["money"])
	await RL.joga(null, M, ap)
	GS.setf("dj_moeda", float(GS.c("adilson")["money"]) > antes)

static func _conserto(_S, M) -> void:
	await M.switch_to("tonhao", "oficina", "porta", "Fim de tarde na oficina. Uma bobina feita de aspirador, fita isolante e fé.")
	M.state = "busy"
	if GS.f("dog_key", false): await M.narrate("O Fiado devolveu a chave treze. Mastigada, mas devolveu.")
	var r: Dictionary = await M.run_minigame(load(MG % "conserto").new("Botar o motor do aspirador no Del Rey", 3, 3))
	GS.setf("conserto_bom", int(r.get("score", 0)) >= 3)
	await M.fade_out()
	GS.current = "adilson"; GS.setf("delrey_ok"); M._make_player("adilson")
	await M.go_map("rua", "oficina", false, false)
	M.state = "busy"
	var carro := Vector2(1010, 470)
	M.player.global_position = Vector2(930, 520); M.player.face("e")
	var t = M.add_npc("tonhao", Vector2(1100, 520), "w")
	var o = M.add_npc("osvaldo", Vector2(1060, 560), "n")
	var nl = M.add_npc("nelsinho", Vector2(850, 524), "e")
	await M.fade_in()
	await M.say("tonhao", "Vai. Liga. Com fé.", "v19_33")
	if not GS.f("conserto_bom", true):
		Sfx.play("motor_falha"); M.shake(4, 0.6); await M.wait(2.2)
		await M.say("tonhao", "...Calma.", "v19_34")
		Sfx.play("soco_mesa")
	Sfx.play("motor_pega"); M.shake(5, 0.8)
	await M.wait(2.0)
	await M.say("adilson", "AGORA VAI! Seis meses! SEIS MESES!", "f_agoravai")
	# a bobina é de aspirador: o carro anda e SUGA
	if P.liga(M):
		Sfx.play("desliza", 0); M.shake(8, 1.2)
		var cano := carro + Vector2(-64, 26)
		P.joga(M, "pombo", carro + Vector2(-190, -150), cano, 20.0, 0.55, 30.0, false, 2.0)
		await M.wait(0.35)
		P.joga(M, "cueca" if GS.has("Cueca da sorte", "adilson") else "nota", M.player.global_position + Vector2(0, -40), cano, 30.0, 0.5, 28.0, false, 3.0)
		await M.wait(0.35)
		P.grita(M, nl, "MEU CHAPÉU!", 1.4, Color("ff9d6b"))
		await P.joga(M, "chapeu", nl.global_position + Vector2(0, -78), cano, 50.0, 0.55, 34.0, false, 2.0)
		Sfx.play("meme_boing", 0)
		P.pula(nl, 2); P.pula(o, 1)
		await M.wait(0.6)
	await M.say("tonhao", "Tá puxando, meu rei! Tá puxando até pombo!")
	await M.say("adilson", "Tonhão... por que o meu escapamento engoliu o chapéu do Nelsinho?")
	await M.narrate("Mistério resolvido: o aspirador do Tico só soprava. O Tonhão montou ao contrário.")
	await M.desfecho("SEIS MESES!", "O Del Rey voltou a rodar. E a aspirar. A rua nunca esteve tão limpa. O Nelsinho quer o chapéu de volta, o pombo já se acostumou.", {"coragem": 10, "moral": 20}, "", "adilson")
	M.remove_npc("tonhao"); M.remove_npc("osvaldo"); M.remove_npc("nelsinho")

static func _final(S, M) -> void:
	await M.fade_out()
	await M.go_map("rua", "oficina", false, false)
	M.state = "busy"; M.player.global_position = Vector2(560, 470); M.player.face("n")
	Sfx.music("rua")
	await M.fade_in()
	await M.narrate("Sete da manhã. Pela primeira vez em seis meses, tudo deu certo. Durou uma noite.")
	await Abre.terca(S.semana, M)
	await M.narrate("E domingo, o bar fecha ou não fecha? Isso aí já é outra rodada.")
	await M.fade_out()
	M.fader.color.a = 0.0
	GS.setf("dj_fim", true); GS.save_game(); marca("terminou")
	M.menus.open_demo_fim()

# ------------------------------------------------------------------ QUE FIGURA DO BAIRRO É VOCÊ?
const FIGURAS := {
	"tonhao": ["O TONHÃO", "Tá pronto. Só falta montar.", "Promete pra hoje desde março. E o pior: todo mundo acredita."],
	"nelsinho": ["O NELSINHO", "Paga na sexta. Não diz qual.", "Tem rolo com todo mundo, deve pra metade e é amigo da outra."],
	"osvaldo": ["O SEU OSVALDO", "Fiado só amanhã.", "Reclama de tudo, paga a conta de todos e abre de novo no dia seguinte."],
	"genivaldo": ["O GENIVALDO", "Eu não tô bêbado, eu tô concentrado.", "Não acertou quase nada. É o mais querido do grupo."],
	"firmino": ["O SEU FIRMINO", "Senta aí e aprende, sô.", "Ganha de todo mundo e ainda dá conselho que ninguém pediu."],
	"adilson": ["O ADILSON", "Agora vai!", "Se lasca em tudo, mete o louco e volta rindo."]}

static func figura() -> String:
	var j: int = maxi(1, n("jogos")); var v: float = float(n("vitorias")) / j
	var p := {"adilson": n("louco") * 2.0, "nelsinho": n("pilha") * 1.8 + (2.0 if GS.f("dj_moeda", false) else 0.0), "osvaldo": n("calmo") * 1.3,
		"tonhao": n("louco") + n("pilha") * 0.8 + (1.5 if v < 0.7 else 0.0), "firmino": 9.0 if v >= 0.85 else 0.0, "genivaldo": 11.0 if v <= 0.34 else 0.0}
	var m := "adilson"
	for k in p: if float(p[k]) > float(p[m]): m = k
	return m

static func numeros() -> Array:
	return ["Garrafas quebradas: %d" % int(GS.f("dj_cacos", 0)), "Defesas com a cara: %d de 6" % int(GS.f("dj_defesas", 0)),
		"Sargento: %s" % ("nem te viu" if GS.f("dj_sarg", false) else "te achou"), "No bolso: %s" % GS.brl(float(GS.c("adilson")["money"]))]
