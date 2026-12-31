extends RefCounted
## MOMENTOS DO BAIRRO (aprovados pelo André em 19/12): "menos sistema, mais momento".
## Apelido do bairro, grupo do zap, caderneta do fiado, carro do ovo, velório do devedor,
## Padre Quirino (bingo e confessionário), Dona Zuleide (previsão e búzios),
## Seu Lourival (Unidos do Fiado, futebol de várzea) e Uélinton (entregas).
## Personagens originais. Toda conversa nova tem a resposta educada e a "METE O LOUCO".

const VO := preload("res://scripts/semana/volta.gd")
const Penalti := preload("res://scripts/minigames/penalti.gd")
const Bingo := preload("res://scripts/minigames/bingo.gd")
const Buzios := preload("res://scripts/minigames/buzios.gd")
const Goleiro := preload("res://scripts/minigames/goleiro.gd")
const ART_HEROI := "res://assets/endings/desfecho_genivaldo_heroi.jpg"

const POS := {"padre": Vector2(2320, 396), "zuleide": Vector2(420, 396), "lourival": Vector2(1960, 724), "uelinton": Vector2(1110, 664)}
const ART_IGREJA := "res://assets/ui/cenas/igreja_quermesse.png"
const ART_TIME := "res://assets/ui/cenas/time_unidos.png"
const ART_CAMPO := "res://assets/ui/cenas/campo_varzea.png"
const ART_VELORIO := "res://assets/ui/cenas/velorio.png"
const CARRO_OVO := "res://assets/props/carro_ovo.png"
const ART_OVO_COBRA := "res://assets/ui/cenas/ovo_cobranca.png"
const CORAGEM := {"adilson": "coragem", "tonhao": "marra", "osvaldo": "pulso"}

# ================================================================== APELIDO DO BAIRRO
const APELIDOS := [["Zé Maria", "Cai na Pilha"], ["Perdeu", "Pé-Frio"], ["Multado", "Multado"], ["cabo eleitoral", "Cabo Eleitoral"],
	["Desmentido", "Boca de Sacola"], ["vassoura", "Varrido"], ["BUM", "Estoura-Motor"], ["recusou", "Iogurte Vencido"],
	["placa", "Fita Cortada"], ["W.O.", "W.O."], ["Isolou", "Pé de Rato"], ["Penitência", "Pecador"], ["defunto", "Cobrador de Defunto"],
	["viúva", "Cobrador de Defunto"], ["arruda", "Cheiro de Arruda"], ["Entrega", "Endereço Errado"], ["bingo", "Ladrão de Pedra"],
	["Apagão", "Mão Boba"], ["fora", "Leva-Fora"], ["Guincho", "do Guincho"], ["pensão", "Três Meses"]]

static func apelido(pid: String) -> String: return String(GS.f("apelido_" + pid, ""))

## Chamado a cada desfecho: se a burrada foi feia, o bairro batiza (ou rebatiza, se foi pior que a anterior).
static func batiza(M, titulo: String, moral: int, pid: String) -> void:
	if GS.step != "semana" or moral > -6: return
	if moral > int(GS.f("apelido_peso_" + pid, 0)) - 2 and apelido(pid) != "": return
	var novo := ""
	for a in APELIDOS:
		if String(a[0]).to_lower() in titulo.to_lower():
			novo = String(a[1]); break
	if novo == "": novo = "\"%s\"" % titulo
	if novo == apelido(pid): return
	GS.setf("apelido_" + pid, novo); GS.setf("apelido_peso_" + pid, moral)
	var nome: String = String(GS.NAMES.get(pid, pid)).split(" ")[0]
	GS.toast.emit("O bairro te batizou: %s %s" % [nome, novo], "loss")
	zap_add("Zé Maria", "Tá batizado! De hoje em diante é %s %s. Pode anotar na caderneta, Osvaldo." % [nome, novo])

static func nome_com_apelido(pid: String) -> String:
	var a := apelido(pid)
	return String(GS.NAMES.get(pid, pid)) if a == "" else "%s %s" % [String(GS.NAMES.get(pid, pid)).split(" ")[0], a]

# ================================================================== GRUPO DO BAIRRO NO ZAP
const ZAP_COR := {"Dona Cotinha": Color("e07ab0"), "Zé Maria": Color("e0a040"), "Genivaldo": Color("8ab0e0"), "Bira FM": Color("b08ae0"),
	"Seu Osvaldo": Color("e06a50"), "Expedito": Color("60c0a0"), "Tonhão": Color("d0c060"), "Prefeito Zé Promessa": Color("70c070"),
	"Zizico": Color("c09060"), "Padre Quirino": Color("d0d0d0"), "Uélinton": Color("f07070"), "Seu Lourival": Color("90d060")}

static func zap_add(quem: String, texto: String) -> void:
	var L: Array = GS.f("zap_log", [])
	L.append({"q": quem, "t": texto})
	while L.size() > 7: L.pop_front()
	GS.setf("zap_log", L)

## Comentário do bairro sobre um desfecho (bom ou ruim), pra tela do grupo no fim do dia.
static func zap_comenta(titulo: String, moral: int, pid: String) -> void:
	if GS.step != "semana": return
	var nome: String = String(GS.NAMES.get(pid, pid)).split(" ")[0]
	if moral <= -5:
		var r: Array = [["Dona Cotinha", "Gente, vocês viram o %s? '%s'. Eu não falo nada. Só observo. E conto."],
			["Zé Maria", "kkkkkkkk o %s: '%s'. Printei. Vai pro status."],
			["Genivaldo", "[áudio de 7 segundos] (só respiração, um arroto e no fim: 'o %s... %s... coitado')"],
			["Seu Osvaldo", "O %s e essa história de '%s'. Isso vai pra caderneta. Com juros."]][randi() % 4]
		zap_add(String(r[0]), String(r[1]) % [nome, titulo])
	elif moral >= 8 and randf() < 0.6:
		var r2: Array = [["Dona Cotinha", "Hoje eu vou elogiar: o %s, '%s'. Mas amanhã eu volto ao normal."],
			["Bira FM", "A Bira FM manda um alô pro %s: '%s'. Essa vai com música de corno, mas é de coração."]][randi() % 2]
		zap_add(String(r2[0]), String(r2[1]) % [nome, titulo])

## Tela do grupo: aparece no fim do dia com o que rolou. Toque pra fechar.
static func zap_tela(M) -> void:
	var L: Array = GS.f("zap_log", [])
	var fixas := [["Dona Cotinha", "Bom dia, grupo! [figurinha de flor com glitter: 'Que Deus abençoe quem paga o que deve']"],
		["Genivaldo", "[áudio de 7 segundos] (dá pra ouvir o freezer do bar e alguém gritando TRUCO)"],
		["Prefeito Zé Promessa", "Bom dia, meu povo! A obra da praça começa segunda. Não disse de qual mês."],
		["Zizico", "Égua, macho! Chegou iogurte. Quer dizer... chegou em 2019. Mas tá maturado."],
		["Bira FM", "Sábado tem evento! Quem não for, eu anuncio o nome no rádio."]]
	fixas.shuffle()
	var msgs: Array = [{"q": String(fixas[0][0]), "t": String(fixas[0][1])}]
	msgs.append_array(L)
	if msgs.size() < 3: msgs.append({"q": String(fixas[1][0]), "t": String(fixas[1][1])})
	GS.setf("zap_log", [])
	if M.auto:
		print("  ZAP: %d mensagens" % msgs.size())
		return
	M.state = "busy"
	M.touch.release_all()
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.7)
	M.overlay.add_child(dim); dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cc := CenterContainer.new(); M.overlay.add_child(cc); cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card := PanelContainer.new()
	var st := UiTheme.box(Color("e8ddd0"), Color("1f3b33"), 3, 14, 1.0); st.set_content_margin_all(0)
	card.add_theme_stylebox_override("panel", st)
	cc.add_child(card)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); card.add_child(v)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var head := PanelContainer.new()
	var hs := UiTheme.box(Color("1f5c4a"), Color("1f5c4a"), 0, 10, 1.0); hs.set_content_margin_all(8)
	head.add_theme_stylebox_override("panel", hs); head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hv := VBoxContainer.new(); hv.add_theme_constant_override("separation", 0); head.add_child(hv)
	hv.add_child(UiTheme.label("Bairro do Boteco (OFICIAL) - proibido cobrar aqui", 14, Color.WHITE))
	hv.add_child(UiTheme.label("Cotinha, Zé Maria, Genivaldo, Osvaldo, Bira e mais 43", 10, Color(1, 1, 1, 0.7)))
	v.add_child(head)
	var body := VBoxContainer.new(); body.add_theme_constant_override("separation", 5)
	var mc := MarginContainer.new()
	for s in ["left", "right", "top", "bottom"]: mc.add_theme_constant_override("margin_" + s, 8)
	mc.add_child(body); mc.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(mc)
	var hora := 18 + randi() % 3
	var mi := randi() % 40
	for m in msgs.slice(maxi(0, msgs.size() - 4)):
		var b := PanelContainer.new()
		var bs := UiTheme.box(Color("ffffff"), Color("c8bfb0"), 1, 8, 1.0); bs.set_content_margin_all(6)
		b.add_theme_stylebox_override("panel", bs); b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bv := VBoxContainer.new(); bv.add_theme_constant_override("separation", 1); b.add_child(bv)
		bv.add_child(UiTheme.label(String(m["q"]), 13, (ZAP_COR.get(String(m["q"]), Color("808080")) as Color).darkened(0.25)))
		var t := UiTheme.label(String(m["t"]), 16, Color("2a2018"))
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.custom_minimum_size = Vector2(520, 0); bv.add_child(t)
		mi += 1 + randi() % 6
		var h := UiTheme.label("%02d:%02d" % [hora, mi % 60], 9, Color("8a8078")); h.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; bv.add_child(h)
		body.add_child(b)
	var hint := UiTheme.label(Pc.t("toque para continuar"), 10, Color("6a6058")); hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	body.add_child(hint)
	card.scale = Vector2(0.9, 0.9)
	card.resized.connect(func(): card.pivot_offset = card.size / 2)
	M.create_tween().tween_property(card, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK)
	Sfx.play("carta", -4)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	await M.get_tree().create_timer(0.5).timeout
	await M._tap_on(dim, cc, card)
	dim.queue_free(); cc.queue_free()

# ================================================================== CADERNETA DO FIADO (placar do fim da semana)
static func caderneta_linhas() -> Array:
	var L: Array = []
	var nomes: Array = GS.fiado.keys()
	nomes.sort_custom(func(a, b): return float(GS.fiado[a]) > float(GS.fiado[b]))
	for n in nomes:
		if float(GS.fiado[n]) > 0.0: L.append([String(n), float(GS.fiado[n])])
	return L

static func caderneta_tela(M) -> void:
	var L := caderneta_linhas()
	if M.auto:
		print("  CADERNETA: %d devedores" % L.size())
		return
	M.state = "busy"
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.75)
	M.overlay.add_child(dim); dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cc := CenterContainer.new(); M.overlay.add_child(cc); cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card := PanelContainer.new()
	var st := UiTheme.box(Color("f3e7c4"), Color("5a3a20"), 4, 4, 1.0); st.set_content_margin_all(14)
	card.add_theme_stylebox_override("panel", st); cc.add_child(card)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 3); card.add_child(v)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(UiTheme.label("CADERNETA DO SEU OSVALDO", 18, Color("7a1e1e")))
	v.add_child(UiTheme.label("\"Fiado só amanhã. E amanhã também não.\"", 11, Color("6a5a40")))
	var total := 0.0
	var k := 0
	for it in L.slice(0, 7):
		k += 1; total += float(it[1])
		var row := HBoxContainer.new(); row.custom_minimum_size = Vector2(400, 0)
		var a := UiTheme.label("%d. %s" % [k, String(it[0])], 16, Color("2a2a6a")); a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(a); row.add_child(UiTheme.label(GS.brl(float(it[1])), 16, Color("a01818")))
		v.add_child(row)
	if L.is_empty(): v.add_child(UiTheme.label("Ninguém deve nada. O Osvaldo tá desconfiado.", 13, Color("2a2a6a")))
	v.add_child(UiTheme.label("TOTAL PENDURADO: %s" % GS.brl(total), 17, Color("7a1e1e")))
	for pid in ["adilson", "tonhao", "osvaldo"]:
		if apelido(pid) != "": v.add_child(UiTheme.label("Obs.: %s agora atende por \"%s\"." % [String(GS.NAMES[pid]).split(" ")[0], apelido(pid)], 14, Color("3a3a3a")))
	var hint := UiTheme.label(Pc.t("toque para continuar"), 10, Color("6a6058")); hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(hint)
	Sfx.play("carta", -4)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	await M.get_tree().create_timer(0.5).timeout
	await M._tap_on(dim, cc, card)
	dim.queue_free(); cc.queue_free()

# ================================================================== CARRO DO OVO (interrompe conversa séria)
const OVO_SERIO := {"prefeito": "Maninho, deixa eu te falar uma coisa séria, do fundo do meu mandato...",
	"padre": "Meu filho, senta. Eu preciso te dizer uma coisa muito importante sobre a tua alma...",
	"dico": "Égua, macho, escuta aqui, que isso é assunto sério de dinheiro...",
	"lourival": "Escuta aqui, que eu vou te explicar a tática. Presta atenção, que é só uma vez...",
	"zuleide": "Meu filho, as conchas me mostraram uma coisa muito grave sobre o teu futuro...",
	"expedito": "Atenção! Eu tenho uma revelação exclusiva, que vai mudar esse bairro pra sempre..."}
const OVO_VOLTA := {"prefeito": "...Onde é que eu tava? Ah! Eu tava prometendo.", "padre": "...Perdi o fio. Não devia ser tão importante assim. Vai com Deus.",
	"dico": "...Esqueci. Mas se era de dinheiro, tu me deve.", "lourival": "...Pronto, esqueci a tática. Então é bola pro mato que o jogo é de campeonato.",
	"zuleide": "...As conchas se assustaram com a buzina. Agora só amanhã.", "expedito": "...Perdi o furo! Corta! Grava de novo!"}

static func ovo_pode(S, M, id: String) -> bool:
	return M.map_id == "rua" and OVO_SERIO.has(id) and int(GS.f("ovo_dia", 0)) != int(GS.f("dia", 2)) and (randf() < 0.3 or M.demo_cilada == "ovo")

static func carro_do_ovo(S, M, id: String) -> void:
	GS.setf("ovo_dia", int(GS.f("dia", 2)))
	await M.say(id, String(OVO_SERIO[id]), "ovo_a")
	Sfx.play("carro_ovo", -2)
	if not M.auto and ResourceLoader.exists(CARRO_OVO):
		var sp := Sprite2D.new()
		sp.texture = load(CARRO_OVO); sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.scale = Vector2(1.15, 1.15); sp.z_index = 3
		var y := 476.0
		sp.position = Vector2(M.player.global_position.x - 760, y)
		(M.map_data["node"] as Node).add_child(sp)
		var tw: Tween = M.create_tween()
		tw.tween_property(sp, "position:x", M.player.global_position.x + 760, 5.2)
		tw.parallel().tween_property(sp, "position:y", y + 4, 0.25).set_trans(Tween.TRANS_SINE)
		tw.tween_callback(sp.queue_free)
	await M.say("ovo", "Olha o ovo! Trinta ovo é dez real! Ovo branco, ovo vermelho, ovo de granja e ovo de procedência duvidosa! Corre, Dona Maria, que o motorista não tem freio!", "olha")
	var zo2: int = randi() % 2
	await M.say("zemaria", ["Ô do ovo! Me diz uma coisa: teu ovo é grande mesmo ou é o megafone que aumenta?", "Ô, moço do ovo! Esse teu ovo aí é fresco? Porque o meu, faz tempo que ninguém confere."][zo2], "ovo%d" % zo2)
	await M.say("ovo", "Meu ovo é caipira, tio! Pequeno, mas honesto! E o do senhor, pela cor, já passou da validade!", "caipira")
	Sfx.play("ooh", -4)
	await M.say(id, String(OVO_VOLTA[id]), "ovo_b")
	zap_add("Dona Cotinha", "O carro do ovo passou bem na hora que o %s ia falar coisa séria. Nunca vamos saber. Eu vou descobrir." % String(GS.NAMES.get(id, id)))

# ================================================================== VELÓRIO DO SEU JUVÊNCIO (devia pra todo mundo)
static func velorio(S, M) -> void:
	GS.setf("velorio_feito", true)
	var me: String = GS.current
	if ResourceLoader.exists(ART_VELORIO): S._fundo_cena(ART_VELORIO)
	await M.narrate("Sexta de manhã. Morreu o Seu Juvêncio Pindura, o homem que devia pra todo mundo. O bairro inteiro foi no velório. De luto? Não. De caderneta na mão.")
	await M.say("osvaldo" if me != "osvaldo" else "zemaria", "Cento e doze reais de cachaça. Ele dizia: bota na conta que eu não fujo. Olha aí onde ele tá: fugiu.", "vel")
	var opts: Array = [{"t": "Dar os pêsames pra viúva e comer um salgadinho", "id": "pesames"},
		{"t": "Fazer um discurso emocionado", "id": "discurso", "tag": "DUVIDO!"},
		{"t": "Cobrar a viúva ali mesmo, do lado do caixão", "id": "cobrar", "tag": "METE O LOUCO"}]
	var id: String = await S._menu(me, "O que fazer no velório do maior devedor do bairro?", opts)
	match id:
		"pesames":
			S._comer(me, 2)
			await M.desfecho("Coxinha de velório", "Você abraçou a viúva, falou 'ele era um homem bom' e comeu sete coxinhas. Ninguém acreditou na primeira parte. A segunda, todo mundo viu.", {"moral": 8})
		"discurso":
			if await S._check(me, S._asp_papo(me), 0.4, 0.1, "Discurso no velório"):
				await M.desfecho("Não ficou um olho seco", "Você falou tão bonito que até quem veio cobrar chorou. O Nelsinho perdoou a dívida. Depois lembrou que era ele que devia.", {"moral": 14, S._asp_papo(me): 12})
			else:
				await M.desfecho("Nome errado do defunto", "Você chamou o Juvêncio de 'Jurandir' três vezes. O Jurandir, vivo, do lado de fora, se benzeu e foi embora correndo.", {"moral": -8, S._asp_papo(me): 4})
		"cobrar":
			if await S._check(me, String(CORAGEM[me]), 0.35, 0.1, "Cobrar a viúva"):
				GS.add_money(20.0, me, "a viúva pagou pra você ir embora")
				await M.desfecho("Cobrador de defunto", "A viúva tirou vinte reais do sutiã e falou: 'toma, e some'. Você foi o único que recebeu. O bairro nunca vai esquecer. Nem perdoar.", {"moral": -12, String(CORAGEM[me]): 12})
			else:
				await M.desfecho("Expulso pela viúva", "A viúva te botou pra fora com a coroa de flores. Na faixa da coroa estava escrito 'saudades eternas'. Agora tá escrito na tua testa.", {"moral": -15, String(CORAGEM[me]): 4})
	await M.narrate("No fim, o agente funerário chegou com um papel: o Juvêncio estava devendo o caixão. Parcelado. Em dez vezes. No nome do Nelsinho.")
	S._fundo_fora()

# ================================================================== PADRE QUIRINO (bingo e confessionário)
const PADRE_OI := ["A paz, meu filho. E a paz custa cinco reais a cartela, que a quermesse não se paga sozinha.",
	"Bem-vindo à casa do Senhor! A do Senhor é essa. A do bingo é aquela mesa ali.",
	"Meu filho, eu sei de tudo que acontece nesse bairro. Infelizmente, eu não posso contar. Infelizmente pra você."]

static func padre(S, M) -> void:
	var me: String = GS.current
	if ResourceLoader.exists(ART_IGREJA): S._fundo_cena(ART_IGREJA)
	var oi: int = randi() % PADRE_OI.size()
	await M.say("padre", PADRE_OI[oi], "oi%d" % oi)
	var d: int = int(GS.f("dia", 2))
	var opts: Array = []
	if int(GS.f("bingo_dia", 0)) != d: opts.append({"t": "Jogar o bingo da quermesse (cartela R$ 5, prêmio R$ 30)", "id": "bingo", "tag": "BICO"})
	if int(GS.f("confessou_dia", 0)) != d:
		opts.append({"t": "Confessar os pecados (os seus)", "id": "confessar"})
		opts.append({"t": "Entrar no confessionário pelo lado do padre e ouvir os pecados dos outros", "id": "ouvir", "tag": "METE O LOUCO"})
	opts.append({"t": "Só pedir a bênção.", "id": "nada"})
	Sfx.say("padre", "menu")
	var id: String = await S._menu("padre", "Veio se confessar, jogar o bingo ou só fugir do sol?", opts)
	match id:
		"bingo":
			GS.setf("bingo_dia", d)
			S._pagar(me, 5.0, "", "cartela do bingo")
			var r: Dictionary = await M.run_minigame(Bingo.new())
			if bool(r["win"]):
				GS.add_money(30.0, me, "prêmio do bingo")
				await M.desfecho("BINGO!", "Você gritou tão alto que acordou o sacristão. Levou trinta reais e o olhar de ódio da Dona Cotinha, que joga nessa mesa desde 1994.", {"moral": 6, S._asp_papo(me): 8})
			else:
				await M.desfecho("Bateu na trave do bingo", "Faltou uma pedra. A Dona Cotinha levou o liquidificador pela nona vez. Ela não tem nem tomada pra tanto liquidificador.", {"moral": 0, S._asp_papo(me): 4})
			S._fundo_fora()
			await S._acao("jogou o bingo da quermesse")
			return
		"confessar":
			GS.setf("confessou_dia", d)
			await M.say("padre", "Pode falar, meu filho... Hum... Hum... Rapaz! Isso tudo foi só essa semana? Vou precisar de outro bloco.", "confessa")
			await M.desfecho("Alma lavada (a seco)", "Penitência: dez ave-marias e parar de dever no bar. Você rezou as dez. A segunda parte ficou pra depois.", {"moral": 10})
			S._fundo_fora()
			await S._acao("se confessou com o Padre Quirino")
			return
		"ouvir":
			GS.setf("confessou_dia", d)
			if await S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Ouvir o confessionário"):
				await M.narrate("Você sentou do lado do padre, puxou a cortina e engrossou a voz. Entrou gente. Muita gente. Esse bairro peca que é uma beleza.")
				await S._ouvir("padre", 2, false)
				var g: String = await S._menu(me, "E agora, com o pecado dos outros na mão?", [{"t": "Guardar o segredo. Isso é coisa de confessionário.", "id": "guarda"},
					{"t": "Isso aqui vale ouro no Plantão do Expedito!", "id": "usa", "tag": "METE O LOUCO"}])
				if g == "guarda":
					await M.desfecho("Túmulo de boteco", "Você guardou o segredo. Durou até a segunda cerveja, mas a intenção é o que conta. O Padre te deu uma medalhinha.", {"moral": 12})
				else:
					await M.desfecho("Pecado alheio", "Você saiu da igreja com a fofoca mais quente do ano. O Padre Quirino ainda tá procurando quem era o 'padre substituto de voz grossa'.", {"moral": -6, S._asp_papo(me): 14})
			else:
				S._pagar(me, 5.0, "", "dízimo de castigo")
				await M.desfecho("Penitência", "O Padre te pegou de batina emprestada dentro do confessionário. Penitência: cinco reais de dízimo e varrer a igreja. Com a vassoura do Osvaldo.", {"moral": -8, String(CORAGEM[me]): 4})
			S._fundo_fora()
			await S._acao("aprontou no confessionário")
			return
		_:
			await M.say("padre", "Vai com Deus. E volta com a cartela, que sábado o prêmio é um frango.", "tchau")
	S._fundo_fora()

# ================================================================== DONA ZULEIDE (previsão do dia e búzios)
const PREVISOES := [[1, "Hoje a tua sorte tá boa, meu filho. Aposta, que o santo tá olhando.", "Sorte boa: seus testes ficam mais fáceis hoje"],
	[1, "Vai entrar dinheiro. Pouco. Mas vai. Não gasta tudo em gelada.", "Sorte boa: seus testes ficam mais fáceis hoje"],
	[-1, "Ih... hoje não sai de casa. Já saiu? Então não aposta.", "Olho gordo: seus testes ficam mais difíceis hoje"],
	[-1, "Tem alguém de olho em você. É a Cotinha. Mas hoje o olho dela tá mais gordo.", "Olho gordo: seus testes ficam mais difíceis hoje"],
	[0, "Hoje vai acontecer alguma coisa. Ou não. As conchas tão com preguiça.", "Dia comum: a previsão não muda nada"],
	[0, "Vejo uma viagem longa... não, espera, é o Del Rey. Não vai a lugar nenhum.", "Dia comum: a previsão não muda nada"]]

static func sorte() -> int:
	return int(GS.f("sorte_val", 0)) if int(GS.f("sorte_dia", 0)) == int(GS.f("dia", 2)) else 0

static func zuleide(S, M) -> void:
	var me: String = GS.current
	var d: int = int(GS.f("dia", 2))
	var zo: int = randi() % 2
	await M.say("zuleide", ["Chega mais, meu filho. Devagar. Na minha idade, até a pressa cansa.", "Eu benzo esse bairro há cinquenta anos. Só não consegui benzer o Del Rey."][zo], "oi%d" % zo)
	var opts: Array = []
	if int(GS.f("sorte_dia", 0)) != d: opts.append({"t": "Pedir a previsão do dia (de graça)", "id": "prev"})
	if int(GS.f("buzios_dia", 0)) != d: opts.append({"t": "Jogar os búzios (R$ 3)", "id": "buzios", "tag": "BICO"})
	opts.append({"t": "Pedir uma simpatia pra ganhar no truco", "id": "simpatia", "tag": "METE O LOUCO"})
	opts.append({"t": "Só tomar a bênção.", "id": "nada"})
	Sfx.say("zuleide", "menu")
	var id: String = await S._menu("zuleide", "Quer saber do teu dia, jogar as conchas ou só a bênção?", opts)
	match id:
		"prev":
			var pi: int = randi() % PREVISOES.size()
			var p: Array = PREVISOES[pi]
			GS.setf("sorte_dia", d); GS.setf("sorte_val", int(p[0]))
			await M.say("zuleide", String(p[1]), "p%d" % pi)
			GS.toast.emit(String(p[2]), "xp" if int(p[0]) > 0 else ("loss" if int(p[0]) < 0 else "info"))
		"buzios":
			GS.setf("buzios_dia", d)
			S._pagar(me, 3.0, "", "búzios da Dona Zuleide")
			var r: Dictionary = await M.run_minigame(Buzios.new())
			if bool(r["win"]):
				GS.setf("sorte_dia", d); GS.setf("sorte_val", 2)
				await M.say("zuleide", "As conchas gostaram de você. E quando elas gostam, elas contam coisa...", "conchas")
				await S._ouvir("zuleide", 1, false)
				await M.desfecho("Caminho aberto", "A Dona Zuleide te deu um banho de arruda, um patuá e um segredo do bairro. Hoje tudo que você tentar tem mais chance de dar certo.", {"moral": 6, S._asp_papo(me): 8})
			else:
				GS.setf("sorte_dia", d); GS.setf("sorte_val", -1)
				await M.desfecho("Concha de costas", "As conchas viraram todas de costas pra você. A Dona Zuleide falou 'nunca vi isso' com uma calma que deu mais medo ainda.", {"moral": -3})
			await S._acao("jogou os búzios da Dona Zuleide")
		"simpatia":
			if await S._check(me, S._asp_papo(me), 0.4, 0.1, "Simpatia do truco"):
				GS.setf("sorte_dia", d); GS.setf("sorte_val", 2)
				await M.desfecho("Simpatia do zap", "Ela mandou você dormir com o zap debaixo do travesseiro e uma cueca virada do avesso. Não faz sentido nenhum. Mas você tá se sentindo invencível.", {"moral": 2, S._asp_papo(me): 10})
			else:
				GS.setf("sorte_dia", d); GS.setf("sorte_val", -1)
				await M.desfecho("Banho de arruda", "Ela falou que truco é coisa do capeta e te deu um banho de arruda ali mesmo, na calçada. Você vai passar o dia cheirando a tempero.", {"moral": -6, S._asp_papo(me): 3})
			await S._acao("pediu simpatia pra Dona Zuleide")
		_:
			await M.say("zuleide", "Deus te acompanhe, meu filho. E se Ele cansar, eu acompanho.", "tchau")

# ================================================================== UÉLINTON (bico de entrega: endereço de várzea)
## onde fica cada endereço na rua (x), pra entrega acontecer de verdade
const ENTREGA_X := {"Casa da Dona Cotinha": 2064.0, "Casa das Primas": 300.0, "Vendinha do Zizico": 1420.0, "Oficina do Tonhão": 1012.0, "Ferro-velho": 2500.0,
	"Bar do Osvaldo": 642.0, "Igreja do Padre Quirino": 2320.0, "Obra do Vardeci": 1650.0, "Praça do Coreto": 2130.0, "Prefeito Zé Promessa": 2150.0, "Seu Osvaldo": 642.0, "Padre Quirino": 2320.0}
const ENTREGA_OK := ["%s. Endereço certo, marmita quente e cliente desconfiado: 'chegou no prazo? Tá envenenada?'. Pagou e ainda deu gorjeta: um conselho.",
	"%s. Entregou certinho. O cliente conferiu o lacre, cheirou a sacola e disse: 'o outro motoboy sempre come a batata'. Você só comeu duas.",
	"%s. Chegou antes do Uélinton conseguir te ligar pra perguntar onde você tava. Recorde do bairro."]
const ENTREGA_ERRO := ["%s. Endereço errado. O morador recebeu um almoço que não pediu, agradeceu a Deus e bateu a porta. O cliente de verdade tá esperando até hoje.",
	"%s. Não era aqui. Você descobriu quando o cachorro da casa já tinha aberto a sacola. Ele deu cinco estrelas.",
	"%s. Errou de novo. O dono da casa assinou o recibo como 'Xuxa' e ficou com o pedido. Tecnicamente foi entregue."]
const ENTREGAS := [["Rua de baixo, casa rosa, a da janela que tem olho.", "Casa da Dona Cotinha", ["Casa das Primas", "Vendinha do Zizico"]],
	["Depois do pé de manga, onde tem um carro que nunca sai.", "Oficina do Tonhão", ["Ferro-velho", "Bar do Osvaldo"]],
	["Lá onde o almoço dura desde oitenta e sete.", "Vendinha do Zizico", ["Bar do Osvaldo", "Igreja do Padre Quirino"]],
	["Na casa que tá em obra desde dois mil e dezenove.", "Obra do Vardeci", ["Oficina do Tonhão", "Praça do Coreto"]],
	["Pro homem que promete pagar na próxima entrega.", "Prefeito Zé Promessa", ["Seu Osvaldo", "Padre Quirino"]],
	["Pro lugar onde todo mundo deve e ninguém nega.", "Bar do Osvaldo", ["Vendinha do Zizico", "Casa das Primas"]],
	["Entrega pra moça, mas é pra bater palma, que a campainha é o cachorro.", "Casa das Primas", ["Casa da Dona Cotinha", "Obra do Vardeci"]]]

static func uelinton(S, M) -> void:
	var me: String = GS.current
	var d: int = int(GS.f("dia", 2))
	var uo: int = randi() % 2
	await M.say("uelinton", ["Fala, tio! Tô com entrega atrasada desde ontem. Mas o cliente nem sabe, eu desliguei o celular.", "Qual foi, coroa! Eu conheço cada buraco dessa rua. Uns eu que fiz."][uo], "oi%d" % uo)
	var opts: Array = []
	if int(GS.f("entrega_dia", 0)) != d:
		opts.append({"t": "Fazer 3 entregas de bicicleta (R$ 6 cada)", "id": "bico", "tag": "BICO"})
		opts.append({"t": "Fazer as 3 entregas de olho fechado, valendo o dobro", "id": "louco", "tag": "METE O LOUCO"})
	if int(GS.f("dia", 2)) >= 4 and not S.DD._hoje("grau_dia"): opts.append({"t": "Levar três marmitas no grau", "id": "grau", "tag": "BICO"})
	opts.append({"t": "Só mandando um salve.", "id": "nada"})
	Sfx.say("uelinton", "menu")
	var id: String = await S._menu("uelinton", "E aí, tio? Quer pegar umas entregas? O endereço é meio na base da fé.", opts)
	if id == "nada":
		await M.say("uelinton", "Valeu, tio! Se precisar de atalho, eu sei um que passa por dentro da casa do Firmino.", "tchau")
		return
	if id == "grau": await S.DD.grau(S, M); return
	GS.setf("entrega_dia", d)
	var louco := (id == "louco")
	var lista: Array = ENTREGAS.duplicate(); lista.shuffle()
	var certas := 0
	for i in 3:
		var e: Array = lista[i]
		var alts: Array = [{"t": String(e[1]), "id": "ok"}]
		for w in (e[2] as Array): alts.append({"t": String(w), "id": "x"})
		alts.shuffle()
		var r: String = await S._menu("uelinton", "Entrega %d: \"%s\"" % [i + 1, String(e[0])], alts)
		var acertou := (r == "ok")
		if louco and acertou and not await S._check(me, String(CORAGEM[me]), 0.45, 0.1, "Pedalar de olho fechado"): acertou = false
		# a entrega acontece na tela: ele pedala até o endereço que você escolheu e o narrador conta no que deu
		var esc: String = String(e[1])
		for al in alts:
			if String(al["id"]) == r: esc = String(al["t"])
		var xd: float = float(ENTREGA_X.get(esc, 1500.0))
		if acertou:
			certas += 1
			Sfx.play("moedas", -6)
			await M.cena_ida(xd, "bike", ENTREGA_OK[i % ENTREGA_OK.size()] % esc)
		else:
			Sfx.play("fracasso", -6)
			await M.cena_ida(xd, "bike", ENTREGA_ERRO[i % ENTREGA_ERRO.size()] % esc)
	var grana: float = certas * (12.0 if louco else 6.0)
	if grana > 0.0: GS.add_money(grana, me, "entregas do Uélinton")
	if certas == 3:
		await M.desfecho("Motoboy honorário", "Três entregas, três acertos. O Uélinton te deu um capacete rachado de presente e falou: 'tio, o senhor nasceu pra isso'. Não era um elogio.", {"moral": 6, String(CORAGEM[me]): 10})
	elif certas > 0:
		await M.desfecho("Entrega meia-boca", "Acertou %d de 3. A marmita que foi pro lugar errado virou almoço do Fiado. Ele deu cinco estrelas." % certas, {"moral": 0, String(CORAGEM[me]): 5})
	else:
		await M.desfecho("Entrega no endereço errado", "Errou as três. Uma pizza foi parar na missa, outra no ferro-velho e a terceira ninguém sabe. O Uélinton te bloqueou.", {"moral": -8, String(CORAGEM[me]): 2})
	await S.RL.oferece(S, M, grana)
	await S._acao("fez entrega com o Uélinton")

# ================================================================== SEU LOURIVAL E O UNIDOS DO FIADO F.C.
const LANCES := [["A bola foi parar no telhado da Dona Cotinha. Ela só devolve depois da novela.", "Subir no telhado e pegar", "Pedir com educação e esperar a novela"],
	["O Fiado invadiu o campo, pegou a bola e saiu correndo. É o melhor em campo.", "Correr atrás do cachorro", "Oferecer um espetinho em troca"],
	["O time adversário chegou de Kombi. Desceram catorze. E todos entraram em campo.", "Contar os jogadores em voz alta pro juiz", "Botar o Tonhão em campo também"],
	["O juiz apita tudo contra. Dizem que foi comprado com duas geladas.", "Comprar o juiz de volta com três geladas", "Reclamar no grito"],
	["O artilheiro do time veio de chinelo. E o chinelo arrebentou.", "Emprestar o seu sapato", "Amarrar o chinelo com arame"]]

static func forca() -> int: return int(GS.f("var_time", 0))
static func torcida() -> int: return int(GS.f("var_torcida", 0))

static func lourival(S, M) -> void:
	var me: String = GS.current
	var d: int = int(GS.f("dia", 2))
	if not GS.f("var_inscrito", false):
		await M.say("lourival", "Ô, pé de rato! Domingo tem jogo do Unidos do Fiado contra o Real Matismo. Tá faltando gente. Tá faltando bola. Tá faltando tudo. Tu joga?", "convite")
		var id0: String = await S._menu(me, "Entrar pro Unidos do Fiado?", [{"t": "Tô dentro, professor.", "id": "sim"},
			{"t": "Só entro se for o camisa dez e capitão", "id": "louco", "tag": "METE O LOUCO"}, {"t": "Meu joelho não deixa.", "id": "nao"}])
		if id0 == "nao":
			await M.say("lourival", "Joelho! No meu tempo a gente jogava sem joelho. Vai lá, volta quando virar homem.", "joelho")
			return
		GS.setf("var_inscrito", true)
		if id0 == "louco":
			if await S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Pedir a dez"):
				GS.setf("var_capitao", true); GS.setf("var_time", forca() + 1)
				await M.desfecho("Camisa dez", "O Lourival te deu a dez. Ela é a única camisa que sobrou, é tamanho P e tem o nome 'Marlene'. Mas é a dez.", {"moral": 6, String(CORAGEM[me]): 10})
			else:
				await M.desfecho("Camisa doze", "O Lourival te deu a doze. O time só tem onze camisas. A tua é um colete de obra do Vardeci.", {"moral": -4, String(CORAGEM[me]): 4})
		else:
			await M.say("lourival", "Boa! Futebol é simples, meu filho. O difícil é vocês. Agora me ajuda a montar esse time até domingo.", "boa")
		GS.toast.emit("Você entrou pro Unidos do Fiado! Monte o time até domingo.", "xp")
		zap_add("Seu Lourival", "ATENÇÃO: domingo tem jogo contra o Real Matismo. Quem faltar paga a gelada. Quem for também.")
		return
	if GS.f("var_jogado", false):
		var lo: int = randi() % 2
		await M.say("lourival", ["Ano que vem a gente ganha. Eu falo isso desde noventa e quatro.", "Futebol é simples. O difícil é vocês."][lo], "pos%d" % lo)
		return
	if d >= 7:
		await jogo(S, M)
		return
	await M.say("lourival", "Time: %d de 5. Torcida: %d de 5. Domingo tá chegando e eu só tenho um goleiro, que é o Genivaldo. E ele joga segurando a latinha." % [forca(), torcida()])
	var opts: Array = []
	if int(GS.f("var_conv", -1)) != d * 3 + int(GS.f("turno", 0)): opts.append({"t": "Convocar gente no bar pra jogar domingo", "id": "conv", "tag": "DUVIDO!"})
	if not GS.f("var_bola", false): opts.append({"t": "Comprar uma bola que não seja oval (R$ 10)", "id": "bola"})
	if not GS.f("var_churras", false): opts.append({"t": "Prometer churrasco pra torcida toda (R$ 20)", "id": "churras", "tag": "METE O LOUCO"})
	opts.append({"t": "Só ouvindo a preleção.", "id": "nada"})
	Sfx.say("lourival", "menu")
	var id: String = await S._menu("lourival", "Vai ajudar ou vai ficar olhando que nem zagueiro?", opts)
	match id:
		"conv":
			GS.setf("var_conv", d * 3 + int(GS.f("turno", 0)))
			if await S._check(me, S._asp_papo(me), 0.45, 0.1, "Convocar o time"):
				GS.setf("var_time", mini(5, forca() + 1)); GS.setf("var_torcida", mini(5, torcida() + 1))
				await M.desfecho("Reforço de peso", ["O Gumercindo topou jogar de zagueiro. Avisou que não corre, só encara.", "O Nelsinho topou ser ponta. Disse que já jogou no Bangu. Ninguém conferiu.", "O Naldo Serenata entrou no time. Vai cantar o hino e bater os escanteios."][randi() % 3], {"moral": 5, S._asp_papo(me): 10})
			else:
				await M.desfecho("Ninguém quis", "Você chamou todo mundo. Um tinha batizado, outro tinha churrasco e o Firmino tinha 'compromisso com a cadeira'.", {"moral": -2, S._asp_papo(me): 4})
			await S._acao("convocou gente pro time")
		"bola":
			if GS.c(me)["money"] >= 10.0:
				GS.add_money(-10.0, me, "bola do Unidos do Fiado")
				GS.setf("var_bola", true); GS.setf("var_time", mini(5, forca() + 1))
				await M.say("lourival", "Uma bola redonda! Faz trinta anos que eu não vejo uma. Guarda longe do Fiado.")
			else:
				await M.say("lourival", "Sem dinheiro? Então a gente joga com a de sempre: a de capotão remendada com fita isolante.")
		"churras":
			if GS.c(me)["money"] >= 20.0:
				GS.add_money(-20.0, me, "churrasco da torcida")
				GS.setf("var_churras", true); GS.setf("var_torcida", mini(5, torcida() + 3))
				zap_add("Bira FM", "URGENTE: tem churrasco grátis no jogo de domingo! Quem prometeu foi o %s. Tá gravado." % String(GS.NAMES[me]).split(" ")[0])
				await M.desfecho("Torcida organizada pela barriga", "O bairro inteiro confirmou presença. Ninguém perguntou contra quem é o jogo. Só perguntaram se tem farofa.", {"moral": 10})
			else:
				await M.say("lourival", "Prometer churrasco sem dinheiro? Isso é coisa do Prefeito. Aqui não.")
		_:
			await M.say("lourival", "Tática de hoje: bola pro mato, que o jogo é de campeonato. E ninguém passa do meio de campo, que lá tem um formigueiro.", "tatica")

## DOMINGO É DIA DE JOGO: 5 momentos curtos.
static func jogo(S, M) -> void:
	var me: String = GS.current
	GS.setf("var_jogado", true)
	var pap: String = S._asp_papo(me)
	var bonus := 0
	# foto posada do Unidos do Fiado (lote 04, ChatGPT): aparece limpa um instante, depois o narrador apresenta
	S._fundo_cena(ART_TIME)
	Sfx.music("varzea")
	if not M.auto:
		M.state = "busy"; M.touch.release_all(); M.touch.hide()
		await M.wait(2.2)
		M.touch.show()
	await M.narrate("DOMINGO, CAMPO DO BURACÃO. SEMIFINAL da Copa do Buracão: Unidos do Fiado x Real Matismo. Quem passar pega o Atlético Pindura na final.")
	await M.narrate("Tem %s na torcida, um cachorro em campo e uma trave mais torta que a outra." % ("o bairro inteiro" if torcida() >= 3 else "meia dúzia de gato pingado"))
	if ResourceLoader.exists(ART_CAMPO): S._fundo_cena(ART_CAMPO)
	# 1. preleção
	await M.say("lourival", "Escuta aqui, bando de perna de pau! Hoje é guerra! Quem não correr, eu boto o Fiado no lugar. E ele corre mais que vocês tudo.", "prelecao")
	var p: String = await S._menu(me, "A preleção do Lourival pede uma resposta:", [{"t": "Pode deixar, professor. A gente vai honrar a camisa.", "id": "ok"},
		{"t": "Professor, e se a gente jogasse... bem?", "id": "louco", "tag": "METE O LOUCO"}])
	if p == "louco":
		if await S._check(me, pap, 0.4, 0.1, "Responder o professor"):
			bonus += 1
			await M.say("lourival", "...Rapaz. Nunca ninguém tinha pensado nisso. Vamo tentar.")
		else:
			bonus -= 1
			await M.say("lourival", "Tá de gracinha? Vai aquecer! Dez voltas no campo! No campo, não, no bairro!")
	# 2. lance de várzea
	var l: Array = LANCES[randi() % LANCES.size()]
	await M.narrate("LANCE DE VÁRZEA: " + String(l[0]))
	var q: String = await S._menu(me, "O que você faz?", [{"t": String(l[2]), "id": "ok"}, {"t": String(l[1]), "id": "louco", "tag": "METE O LOUCO"}])
	if q == "louco":
		if await S._check(me, String(CORAGEM[me]), 0.45, 0.1, "Lance de várzea"):
			bonus += 1
			GS.toast.emit("Deu certo! O time se animou.", "xp")
		else:
			bonus -= 1
			GS.toast.emit("Deu ruim. O time desanimou.", "loss")
	else:
		GS.toast.emit("Resolveu na calma. O jogo seguiu.", "info")
	# 3. pênalti
	await M.narrate("Zero a zero aos 44 do segundo tempo. O jogo só tem um tempo, mas o juiz deu 44. PÊNALTIS!")
	await M.narrate("Problema: o goleiro do Unidos foi num batizado. O único que sobrou foi o Genivaldo, que tava dormindo encostado na trave. Deram uma luva pra ele. Ele botou na mão errada e não largou a latinha.")
	await M.say("genivaldo", "Eu não tô bêbado... eu tô concentrado. Pode chutar que eu pego. Qual das três bolas é a de verdade?", "gol")
	await M.narrate("O Real Matismo bate primeiro. São seis cobranças. Tática do Lourival: 'bota a cara na frente, Genivaldo, que a cara tu não usa pra nada mesmo'.")
	var rg: Dictionary = await M.run_minigame(Goleiro.new())
	var defs: int = int(rg["defesas"])
	GS.setf("var_defesas", defs)
	var gols_deles: int = 6 - defs
	if defs >= 3:
		await M.narrate("O Genivaldo pegou %d com a cara. Tá com um olho de cada cor, um galo na testa e sorrindo sem um dente. Perguntou quanto tava o jogo e quem era ele." % defs)
	else:
		await M.narrate("O Genivaldo pegou só %d. Em compensação, a cara dele tá quase intacta. Ele acha que isso é vitória." % defs)
	await M.narrate("Agora é com você: o Real Matismo fez %d. Do outro lado, o goleiro deles é o Tonelada: cento e trinta quilos, bigode, luva laranja e um palito na boca. Dizem que ele não pula. Ele desaba." % gols_deles)
	var f: int = clampi(forca() + bonus + (1 if torcida() >= 3 else 0), 0, 6)
	var precisa: int = clampi(gols_deles + 1, 1, 5)
	var r: Dictionary = await M.run_minigame(Penalti.new(f, 5, precisa))
	var win: bool = bool(r["win"])
	# 4. confusão
	await M.narrate("Depois do último pênalti, alguém gritou 'FOI ROUBADO!'. Ninguém sabe quem. Os dois times partiram pra cima. 'SEGURA EU! SEGURA EU!'")
	var c: String = await S._menu(me, "Confusão generalizada!", [{"t": "Apartar a briga", "id": "aparta"}, {"t": "Gritar 'segura eu' e torcer pra alguém segurar", "id": "segura", "tag": "DUVIDO!"},
		{"t": "Entrar na voadora", "id": "louco", "tag": "METE O LOUCO"}])
	var briga := false
	match c:
		"aparta":
			var ra: Dictionary = await M.run_minigame(preload("res://scripts/minigames/apartar.gd").new("genivaldo", "goleiro_matismo", GS.attr(me, String(CORAGEM[me]))))
			if ra.get("win", false):
				GS.mexe({"moral": 6}, "apartou a briga", me)
			else:
				GS.toast.emit("Não deu pra segurar: virou voadora pra todo lado.", "loss"); briga = true
		"segura":
			if torcida() >= 3 or await S._check(me, pap, 0.5, 0.1, "Segura eu"):
				GS.toast.emit("Seguraram você. Ufa. Era o plano.", "xp")
			else:
				GS.toast.emit("Ninguém segurou. Você teve que ir.", "loss"); briga = true
		"louco":
			briga = true
	if briga and not await S._check(me, String(CORAGEM[me]), 0.35, 0.1, "Voadora"):
		S._fundo_fora()
		Sfx.music("")
		zap_add("Expedito", "PLANTÃO: jogo do Unidos do Fiado termina em pancadaria. O %s deu uma voadora e acertou a própria torcida." % String(GS.NAMES[me]).split(" ")[0])
		GS.setf("var_res", "wo")
		await M.desfecho("W.O. por briga", "O juiz encerrou o jogo, montou na bicicleta e nunca mais foi visto. Os dois times perderam por W.O. Depois foram todos beber juntos.", {"moral": -10, String(CORAGEM[me]): 8})
		await _resenha(S, M, false)
		return
	# 5. resultado e resenha no bar
	S._fundo_fora()
	Sfx.music("")
	if win:
		GS.setf("var_res", "campeao")
		GS.add_money(25.0, me, "bicho do título")
		zap_add("Bira FM", "TÁ NA FINAL! O Unidos do Fiado tirou o Real Matismo nos pênaltis! Agora é o Atlético Pindura. O prêmio da semi é uma garrafa. Vazia. Mas é nossa!")
		if ResourceLoader.exists(ART_HEROI): M.DESFECHO_ART_EXTRA["Campeão do bairro"] = ART_HEROI
		zap_add("Dona Cotinha", "Gente, o Genivaldo defendeu pênalti COM A CARA. Tá sendo carregado no ombro. Derrubaram ele duas vezes, mas tão carregando.")
		await M.desfecho("Campeão do bairro", "O Unidos do Fiado tá na FINAL! O herói foi o Genivaldo, que defendeu pênalti com a cara e só descobriu no dia seguinte. Tá sendo carregado no ombro, com um olho de cada cor, sem um dente e rindo. A torcida canta 'ô, o bebum é nosso!'. A garrafa da semifinal ele já bebeu.", {"moral": 18, String(CORAGEM[me]): 12})
	elif int(r["gols"]) >= 2 or int(GS.f("var_defesas", 0)) >= 3:
		GS.setf("var_res", "vice")
		await M.desfecho("Vice honroso", "Caiu na semifinal por um gol. O bairro botou a culpa no Genivaldo, que pediu desculpa pra trave. O Lourival disse que 'semifinalista é campeão de quem não jogou', e pagou uma rodada. No fiado.", {"moral": 5, String(CORAGEM[me]): 6})
	else:
		GS.setf("var_res", "isolou")
		await M.desfecho("Isolou a taça", "Fora da final. Os pênaltis foram todos pro telhado da Dona Cotinha, que agora tem cinco bolas e uma loja de artigos esportivos. O Genivaldo virou figurinha no zap do bairro: 'goleiro que defende de olho fechado'. O Tonelada saiu carregado. Por seis pessoas.", {"moral": -7, String(CORAGEM[me]): 3})
	await _resenha(S, M, win)

static func _resenha(S, M, win: bool) -> void:
	await M.narrate("RESENHA NO BAR. %s O bar encheu, a conta subiu, e o jogo vai ser contado de um jeito diferente por cada um até o Natal." % ("Quem ganhou não paga." if win else "Quem perdeu paga a conta. Todo mundo perdeu."))
	await S._acao("jogou o clássico de domingo")

static func linha_final() -> String:
	match String(GS.f("var_res", "")):
		"campeao": return "Unidos do Fiado: classificado pra FINAL da Copa do Buracão. O prêmio da semi é uma garrafa."
		"vice": return "Unidos do Fiado: vice honroso, perdeu nos pênaltis."
		"isolou": return "Unidos do Fiado: isolou a taça no telhado da Dona Cotinha."
		"wo": return "Unidos do Fiado: W.O. por briga. O juiz ainda tá sumido."
	return "Unidos do Fiado: você nem apareceu no jogo de domingo. O Lourival anotou."

# ================================================================== FALTOU LUZ NA MÃO DECISIVA DO TRUCO
static func apagao_truco(S, M, valor: float) -> void:
	var me: String = GS.current
	await M.narrate("FALTOU LUZ NO BAIRRO INTEIRO, bem na mão decisiva. No escuro, só se ouve o freezer morrendo e o Firmino embaralhando alguma coisa.")
	await M.say("firmino", "Uai, sô! Eu tava com o zap na mão! Pode perguntar pra qualquer um que não viu. Paga aí, minino!", "apagao")
	var id: String = await S._menu(me, "No escuro, todo mundo jura que ia ganhar. E você?", [{"t": "Melar o jogo: ninguém ganha, ninguém perde", "id": "melar"},
		{"t": "Jurar pela mãe que o zap era seu", "id": "jurar", "tag": "DUVIDO!"},
		{"t": "Passar a mão no dinheiro da mesa enquanto tá escuro", "id": "mao", "tag": "METE O LOUCO"}])
	match id:
		"melar":
			await M.desfecho("Apagão honesto", "Vocês melaram o jogo. A luz voltou e as cartas do Firmino eram todas da mesma cor. De outro baralho. Ninguém comentou.", {"moral": 5})
		"jurar":
			await S._resultado_aposta(me, await S._check(me, S._asp_papo(me), 0.45, 0.1, "Jurar no escuro"), valor, "truco", "Seu Firmino")
		"mao":
			if await S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Mão no escuro"):
				GS.add_money(valor, me, "sumiu da mesa no apagão")
				await M.desfecho("Mão leve no escuro", "Quando a luz voltou, o dinheiro da mesa tinha sumido. Todo mundo olhou pro Nelsinho. Coitado. Dessa vez não foi ele.", {"moral": -6, String(CORAGEM[me]): 12})
			else:
				S._pagar(me, valor, "", "pego com a mão na mesa")
				await M.desfecho("Apagão: mão boba", "A luz voltou na hora exata. Você, de pé, com a mão no dinheiro e a outra no copo do Firmino. O bar inteiro aplaudiu. De raiva.", {"moral": -14, String(CORAGEM[me]): 4})

# ================================================================== DOPAMINA NOS MINIGAMES (sequência, bico do dia, prêmio surpresa, recorde do bairro)
const MG_NOME := {"truco": "Truco", "sinuca": "Sinuca", "atendimento": "Balcão do bar", "conserto": "Conserto na oficina", "tijolo": "Obra do Vardeci",
	"espetinho": "Espetinho", "danca": "Baile", "bingo": "Bingo da quermesse", "buzios": "Búzios", "penalti": "Pênalti", "goleiro": "Genivaldo no gol", "brasa": "Brasa", "lupa": "Lupa no Tico", "bancada": "Bancada do Beto", "moeda": "Dobro ou nada", "cobrador": "Fuga do carnê", "grau": "Grau com a marmita", "bandeja": "Bandeja do samba", "chorar": "Chorar a carta", "pneu": "Pneu na ladeira", "massa": "Massa na parede", "pensao": "Vira paisagem", "vassourada": "Vassourada", "janela": "Olho na janela", "laco": "Laço do Cícero", "passinho": "Passinho do Rubão"}
const BICOS_DIA := ["atendimento", "conserto", "tijolo", "bingo", "sinuca", "truco"]
const RECORDE_BAIRRO := {"penalti": ["o Nelsinho", 3], "goleiro": ["o Genivaldo sóbrio", 2], "bingo": ["a Dona Cotinha", 5], "buzios": ["o Padre Quirino", 2],
	"conserto": ["o Tonhão de ressaca", 2], "tijolo": ["o Vardeci", 6], "atendimento": ["o Seu Osvaldo", 8]}

static func bico_do_dia() -> String:
	var d: int = int(GS.f("dia", 2))
	if int(GS.f("bico_dia_d", 0)) != d:
		GS.setf("bico_dia_d", d); GS.setf("bico_dia", BICOS_DIA[(d * 7 + int(GS.f("seed_bico", 3))) % BICOS_DIA.size()])
	return String(GS.f("bico_dia", "atendimento"))

static func aviso_bico() -> void:
	GS.toast.emit("BICO DO DIA: %s paga R$ 8 a mais hoje!" % String(MG_NOME.get(bico_do_dia(), bico_do_dia())), "xp")

## Chamado depois de todo minigame. Só recompensa e anima: não muda o resultado da partida.
static func dopamina(M, mk: String, r: Dictionary) -> void:
	if GS.step != "semana": return
	var me: String = GS.current
	var pts: int = int(r.get("score", r.get("gols", 0)))
	var win: bool = bool(r.get("win", pts > 0))
	if r.get("apagao", false) or mk == "moeda": return      # aposta não é bico: não conta pro "embalado"
	var seq: int = int(GS.f("mg_seq", 0))
	if win:
		seq += 1; GS.setf("mg_seq", seq)
		if seq >= 2:
			var bonus: float = minf(10.0, 2.0 * seq)
			GS.add_money(bonus, me, "embalado")
			GS.toast.emit("TÁ EMBALADO! %d seguidas: +%s" % [seq, GS.brl(bonus)], "xp")
			Sfx.play("combo", -3)
		if mk == bico_do_dia() and int(GS.f("bico_pago_d", 0)) != int(GS.f("dia", 2)):
			GS.setf("bico_pago_d", int(GS.f("dia", 2)))
			GS.add_money(8.0, me, "bico do dia")
			GS.toast.emit("BICO DO DIA! Pagou R$ 8,00 a mais", "xp")
			Sfx.play("premio", -3)
		if randf() < 0.22:
			match randi() % 3:
				0:
					GS.setf("balas", int(GS.f("balas", 0)) + 2)
					GS.toast.emit("Prêmio surpresa: 2 balas do Zizico (bala é dinheiro que adoça)", "xp")
				1:
					GS.add_money(3.0, me, "achou no chão do bar")
					GS.toast.emit("Prêmio surpresa: achou R$ 3,00 no chão. Ninguém viu.", "xp")
				_:
					GS.setf("sorte_dia", int(GS.f("dia", 2))); GS.setf("sorte_val", maxi(1, int(GS.f("sorte_val", 0))))
					GS.toast.emit("Prêmio surpresa: a Dona Zuleide te benzeu de longe (+sorte hoje)", "xp")
			Sfx.play("premio", -5)
	else:
		if seq >= 2: GS.toast.emit("Acabou a sequência de %d. O bar inteiro fez 'aaah'." % seq, "loss")
		GS.setf("mg_seq", 0)
		if pts > 0: GS.toast.emit("Quase! Faltou pouco. Tenta de novo que hoje sai.", "info")
	if RECORDE_BAIRRO.has(mk):
		var rb: Array = RECORDE_BAIRRO[mk]
		if pts > int(rb[1]) and not GS.f("recb_" + mk, false):
			GS.setf("recb_" + mk, true)
			GS.toast.emit("RECORDE DO BAIRRO! Você passou %s em %s" % [String(rb[0]), String(MG_NOME.get(mk, mk))], "xp")
			zap_add("Bira FM", "A Bira FM informa: o %s bateu o recorde d%s em %s. Ele já tá pedindo revanche." % [String(GS.NAMES[me]).split(" ")[0], String(rb[0]), String(MG_NOME.get(mk, mk))])
			Sfx.play("combo", -2)

# ================================================================== A VASSOURA DO OSVALDO SUMIU (investigação de bairro)
static func vassoura(S, M) -> void:
	GS.setf("vassoura_feita", true)
	var me: String = GS.current
	S._fundo_cena("res://assets/ui/cenas/vassoura_sumiu.png")
	await M.narrate("CRIME NO BAIRRO. Sumiu a vassoura do Seu Osvaldo. A mesma que expulsa bêbado há vinte anos. Sem ela, o bar não fecha: ninguém sai.")
	if me != "osvaldo": await M.say("osvaldo", "Minha vassoura! Vinte anos comigo! Tu vai descobrir quem foi, ou eu ponho na tua conta.", "vas")
	else: await M.narrate("O Osvaldo olhou o canto vazio atrás do freezer e sentiu um vazio também. Hoje ele mesmo vai investigar.")
	await M.say("cotinha", "Eu não vi nada. Só vi um homem de saia preta, comprida, saindo de fininho com um cabo debaixo do braço. Mas não vi nada.", "vas")
	await M.say("jurandir", "De madrugada passou um vulto varrendo a calçada e cantando baixinho. No fim ele falou amém pra vassoura. Eu fingi que tava dormindo.", "vas")
	await M.say("dico", "Égua, macho! Ontem veio um freguês comprar vela e sabão em pó. Fiado. Disse que Deus pagava. Até agora Deus não passou aqui.", "vas")
	var id: String = await S._menu(me, "Três pistas. Quem levou a vassoura do Osvaldo?", [{"t": "O Nelsinho Caô (ele sempre é culpado de alguma coisa)", "id": "nelsinho"},
		{"t": "O Padre Quirino", "id": "padre"}, {"t": "O Genivaldo, que achou que era um microfone", "id": "genivaldo"},
		{"t": "Acusar a Dona Cotinha na frente do bairro inteiro", "id": "cotinha", "tag": "METE O LOUCO"}])
	match id:
		"padre":
			GS.add_money(15.0, me, "recompensa da vassoura")
			await M.say("padre", "Meu filho... foi um empréstimo. Um empréstimo de fé. A igreja tava imunda e a vassoura do Osvaldo já viu mais pecado que a minha.", "vas")
			await M.desfecho("Detetive de boteco", "Caso resolvido! O Padre devolveu a vassoura benta e lavada. O Osvaldo pagou a recompensa e reclamou que agora ela não assusta mais ninguém.", {"moral": 12, S._asp_papo(me): 12})
		"cotinha":
			if await S._check(me, String(CORAGEM[me]), 0.25, 0.08, "Acusar a Cotinha"):
				await M.desfecho("Acusou e acertou por tabela", "A Cotinha ficou tão ofendida que entregou o Padre na hora, com data, hora e a cor da meia dele. Caso resolvido pelo método errado.", {"moral": 4, String(CORAGEM[me]): 14})
			else:
				await M.desfecho("Processado pela Cotinha", "Você acusou a Dona Cotinha. Em dez minutos o bairro inteiro sabia de três segredos seus. Dois eram verdade. O terceiro ela inventou na hora, e é o que pegou.", {"moral": -14, String(CORAGEM[me]): 4})
		_:
			var quem: String = "O Nelsinho" if id == "nelsinho" else "O Genivaldo"
			await M.desfecho("Inocente pela primeira vez", "%s era inocente. Pela primeira vez na vida. Ele chorou de emoção e pediu o documento por escrito. A vassoura apareceu domingo, na missa, varrendo sozinha." % quem, {"moral": -6, S._asp_papo(me): 4})
	S._fundo_fora()

# ================================================================== GUERRA DO DISJUNTOR (paredão x caixa de som da igreja)
static func disjuntor(S, M) -> void:
	GS.setf("disjuntor_feito", true)
	var me: String = GS.current
	S._fundo_cena("res://assets/ui/cenas/apagao_bairro.png")
	await M.narrate("QUARTA À NOITE. De um lado, o paredão testando o som pro baile de sábado, tremendo a janela da Cotinha. Do outro, a caixa de som da novena, com o Padre cantando parabéns pra santo. Cada um aumenta mais que o outro.")
	await M.say("padre", "Em nome do Pai, abaixa esse som! ...Não abaixou? Então o Senhor vai aumentar o Dele.", "disj")
	await M.narrate("Aí alguém teve a ideia: desligar o disjuntor do quarteirão. Caiu tudo. O paredão, a novena, o freezer do Osvaldo e a novela da Cotinha, bem no último capítulo.")
	var id: String = await S._menu(me, "O bairro inteiro no escuro. E agora?", [{"t": "Religar o disjuntor e pedir pros dois abaixarem um pouco", "id": "paz"},
		{"t": "Juntar os dois sons: forró de igreja no paredão", "id": "junta", "tag": "DUVIDO!"},
		{"t": "Religar só o freezer do bar e vender gelada no escuro pelo dobro", "id": "louco", "tag": "METE O LOUCO"}])
	match id:
		"paz":
			await M.desfecho("Paz de quinze minutos", "Você religou e pediu calma. Durou quinze minutos. Depois o Padre descobriu o botão do grave. Mas a Cotinha viu o fim da novela, e isso salvou vidas.", {"moral": 10})
		"junta":
			if await S._check(me, S._asp_papo(me), 0.4, 0.1, "Juntar os dois sons"):
				GS.add_money(12.0, me, "caixinha do forró de igreja")
				await M.desfecho("Forró de sacristia", "Deu certo: o paredão tocou hino em ritmo de forró. O Padre dançou. Disse que era 'louvor com movimento'. A novena nunca arrecadou tanto.", {"moral": 14, S._asp_papo(me): 12})
			else:
				await M.desfecho("Microfonia do além", "Você ligou um som no outro. Deu uma microfonia que estourou três lâmpadas e fez o Fiado uivar em lá menor. Os dois lados agora brigam com você.", {"moral": -8, S._asp_papo(me): 4})
		"louco":
			if await S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Vender gelada no escuro"):
				GS.add_money(25.0, me, "gelada no apagão")
				await M.desfecho("Rei do apagão", "Você vendeu gelada pelo dobro pro pessoal do paredão e pra novena ao mesmo tempo. No escuro ninguém viu o preço. Nem o troco. Nem que metade era guaraná.", {"moral": -5, String(CORAGEM[me]): 14})
			else:
				await M.desfecho("Pego pelo disjuntor", "A luz voltou com você agachado no relógio de energia, com o fio na mão. O bairro inteiro concluiu que foi você que desligou. Não foi. Mas agora foi.", {"moral": -12, String(CORAGEM[me]): 4})
	S._fundo_fora()

# ================================================================== EVENTOS DO BIRA FM (pagode, forró e campeonato de dança)
## dia -> evento. O Bira jura que é o radialista da cidade e organiza tudo. Sempre à noite, na praça.
const EVENTO_DIA := {4: "pagode", 5: "forro", 6: "campeonato"}
const EVENTOS := {
	"pagode": ["Entrar no Pagode do Bira", "Bira FM informa: hoje tem pagode do Bira na praça! Quem sambar melhor leva vinte reais. Quem sambar pior leva vaia.", 20.0, "Pagode do Bira"],
	"forro": ["Entrar no Forró do Bira", "Bira FM informa: hoje é forró do Bira! Dois pra lá, dois pra cá, e quem pisar no pé da Tia Neide paga a conta.", 20.0, "Forró do Bira"],
	"campeonato": ["Entrar no Campeonato de Dança do Bira", "Bira FM informa: é hoje o grande campeonato de dança flashback do bairro! Prêmio de quarenta reais e um troféu de garrafa.", 40.0, "Campeonato de Dança"]}

static func evento_hoje() -> String: return String(EVENTO_DIA.get(int(GS.f("dia", 2)), ""))

static func evento_bira(S, M, ev: String, dobro: bool) -> void:
	var me: String = GS.current
	var e: Array = EVENTOS[ev]
	var custo: float = 10.0 if dobro else 5.0
	if GS.c(me)["money"] < custo:
		await M.say("bira", "Sem inscrição não entra, meu ouvinte. A Bira FM vive de amor, mas o gerador vive de gasolina.")
		return
	GS.add_money(-custo, me, "inscrição: " + String(e[3]))
	GS.setf("evento_dia", int(GS.f("dia", 2)))
	var asp: String = {"adilson": "paquera", "tonhao": "marra", "osvaldo": "resenha"}[me]
	var par: String = {"pagode": "nelsinho", "forro": "naldo", "campeonato": "naldo"}[ev]
	await M.say("bira", {"pagode": "Solta o cavaco! Na pista agora, direto do balcão do Osvaldo... esse aí! Aplaude, que ele pagou a inscrição!",
		"forro": "Puxa o fole! Agora na pista, tentando não pisar em ninguém... esse aí! Segura a sanfona!",
		"campeonato": "Senhoras e senhores, o momento mais esperado do ano! Na pista, representando quem deve no bar... esse aí!"}[ev])
	var r: Dictionary = await M.run_minigame(load("res://scripts/minigames/danca.gd").new(me, GS.attr(me, asp), par, ev))
	var premio: float = float(e[2]) * (2.0 if dobro else 1.0)
	if bool(r.get("win", false)):
		GS.add_money(premio, me, "prêmio: " + String(e[3]))
		zap_add("Bira FM", "RESULTADO OFICIAL do %s: deu %s! O prêmio foi pago em notas de dois. Contei três vezes, tava certo nas três, mas diferente." % [String(e[3]), String(GS.NAMES[me]).split(" ")[0]])
		match ev:
			"pagode": await M.desfecho("Rei do pagode", "Você sambou tanto que o cavaquinho pediu arrego. O Nelsinho disse que te ensinou tudo. Ele chegou atrasado e nem viu.", {asp: 16, "moral": 8})
			"forro": await M.desfecho("Pé de valsa de chinelo", "Dois pra lá, dois pra cá, e nenhum pé pisado. A Tia Neide te tirou pra dançar três vezes. Na quarta você fingiu câimbra.", {asp: 16, "moral": 8})
			_: await M.desfecho("Campeão de dança do bairro", "O júri foi unânime: a Cotinha deu dez, o Bira deu dez e o Fiado latiu duas vezes, que é a nota máxima dele. O troféu é uma garrafa com um laço.", {asp: 22, "moral": 14})
	else:
		var consol: float = 5.0 if int(r.get("score", 0)) >= 12 else 0.0
		if consol > 0.0: GS.add_money(consol, me, "prêmio de consolação")
		match ev:
			"pagode": await M.desfecho("Sambou na cara da sociedade", "Você sambou fora do tempo, fora do tom e fora da roda. O Bira narrou tudo ao vivo, como se fosse acidente de trânsito.", {asp: 5, "moral": -4})
			"forro": await M.desfecho("Pisou na Tia Neide", "Você pisou no pé da Tia Neide. Duas vezes. No mesmo pé. Ela dançou o resto da noite com o Gumercindo, só de raiva.", {asp: 5, "moral": -5})
			_: await M.desfecho("Eliminado na primeira fase", "O Fiado virou de costas no meio da tua apresentação. O júri acompanhou o voto do Fiado. Você perdeu pra um casal que dançou sentado.", {asp: 5, "moral": -4})
	await S._acao("dançou no " + String(e[3]))

# ================================================================== VANEIRÃO DAS TIAS (uma vez por semana, com o Gumercindo)
const ART_VANEIRAO := "res://assets/ui/cenas/vaneirao_tias.png"
static func vaneirao_pode() -> bool:
	return not bool(GS.f("vaneirao_feito", false))

static func vaneirao(S, M) -> void:
	var me: String = GS.current
	if GS.c(me)["money"] < 5.0:
		await M.say("gumercindo", "Baile sem entrada, tchê? Cinco pila. Nem gaúcho dança de graça.")
		return
	GS.add_money(-5.0, me, "entrada do vaneirão")
	GS.setf("vaneirao_feito", true)
	if ResourceLoader.exists(ART_VANEIRAO): S._fundo_cena(ART_VANEIRAO)
	await M.narrate("Salão do bairro. O Gumercindo abre o fole e as tias fazem fila. Quem conduz são elas. Você só precisa sobreviver até o fim da música.")
	await M.say("gumercindo", "Te prepara, vivente. A Dona Zuleide dança desde antes de inventarem o vaneirão. E ela não solta.")
	S._fundo_fora()
	var asp: String = {"adilson": "paquera", "tonhao": "marra", "osvaldo": "resenha"}[me]
	var r: Dictionary = await M.run_minigame(load("res://scripts/minigames/danca.gd").new(me, GS.attr(me, asp), "zuleide", "vaneirao"))
	if bool(r.get("win", false)):
		GS.add_money(15.0, me, "as tias fizeram vaquinha")
		zap_add("Dona Cotinha", "O %s dançou com SETE tias no vaneirão. Eu contei. A oitava era eu, mas ele fugiu antes." % String(GS.NAMES[me]).split(" ")[0])
		await M.desfecho("Pé de valsa das tias", "Você dançou com a fila inteira e não pisou em ninguém. As tias fizeram vaquinha pra você voltar semana que vem. A Dona Zuleide te deu um terço e um beliscão.", {asp: 16, "moral": 8})
		GS.record("Virou o par oficial do vaneirão das tias")
	else:
		await M.desfecho("Conduzido à força", "A Dona Zuleide te conduziu pelo salão como quem empurra carrinho de feira. Você pisou em três pés, dois deles dela. Ela disse que já dançou com pior. Era o Genivaldo.", {asp: 5, "moral": -3})
		GS.record("Foi arrastado pelo salão no vaneirão das tias")
	await S._acao("dançou no vaneirão das tias")

# ================================================================== CAMPEONATO DE TRUCO DO BAR (uma vez por semana, da quinta em diante)
## Três mesas, mata-mata: Nelsinho (até 4), Gumercindo (até 4) e a final contra o Seu Firmino (até 6).
const CAMP_TRUCO := [
	["nelsinho", "Nelsinho", 4, "Primeira mesa: Nelsinho Caô. Ele jura que inventou o truco em 1998."],
	["gumercindo", "Gumercindo", 4, "Semifinal: Gumercindo do Galpão. Joga de bombacha e não pisca."],
	["firmino", "Firmino", 6, "FINAL: Seu Firmino, campeão desde que o bar tinha telhado de palha."],
]
static func camp_truco_pode() -> bool:
	return int(GS.f("dia", 2)) >= 4 and not bool(GS.f("camp_truco_feito", false))

static func camp_truco(S, M) -> void:
	var me: String = GS.current
	if GS.c(me)["money"] < 10.0:
		await M.say("firmino", "Inscrição é dez real, sô. Sem dez real cê assiste em pé, que cadeira é pra jogador.")
		return
	GS.add_money(-10.0, me, "inscrição: campeonato de truco")
	GS.setf("camp_truco_feito", true)
	var asp: String = {"adilson": "malandragem", "tonhao": "marra", "osvaldo": "resenha"}[me]
	Sfx.play("embaralhar")
	await M.narrate("CAMPEONATO DE TRUCO DO BAR DO OSVALDO. Três mesas, mata-mata. Prêmio: R$ 60, o troféu (uma garrafa com um ás colado) e o direito de gritar TRUCO a semana inteira.")
	var fase := 0
	for mesa in CAMP_TRUCO:
		await M.narrate(String(mesa[3]))
		var tr = load("res://scripts/minigames/truco.gd").new(int(mesa[2]), false, "o campeonato")
		tr.opp_pid = String(mesa[0]); tr.opp_nome = String(mesa[1]); tr.sem_apagao = true
		var r: Dictionary = await M.run_minigame(tr)
		if not bool(r.get("win", false)): break
		fase += 1
		if fase < CAMP_TRUCO.size():
			Sfx.play("vitoria", -6)
			GS.toast.emit("Passou de fase! %d de 3" % fase, "level")
	match fase:
		3:
			GS.add_money(60.0, me, "prêmio: campeonato de truco")
			GS.setf("rei_do_truco", true)
			zap_add("Bira FM", "URGENTE: %s é o novo campeão de truco do bar! O Firmino pediu recontagem, revisão do VAR e um copo d'água." % String(GS.NAMES[me]).split(" ")[0])
			await M.desfecho("Rei do truco", "Você ganhou do Firmino na final. Ele ficou dez segundos olhando o baralho, guardou o boné no bolso e disse que foi o vento. O troféu é uma garrafa com um ás colado. Tá no balcão, pra todo mundo ver.", {asp: 18, "moral": 12})
			GS.record("Ganhou o campeonato de truco do bar")
		2:
			GS.add_money(20.0, me, "vice do campeonato de truco")
			await M.desfecho("Vice é o primeiro dos últimos", "Perdeu a final pro Firmino. Ele te deu vinte reais de vice e um conselho: 'num pede truco com cara de quem tá pedindo desculpa, sô'.", {asp: 10, "moral": 4})
			GS.record("Foi vice no campeonato de truco do bar")
		1:
			await M.desfecho("Caiu na semifinal", "O Gumercindo te eliminou sem mexer o bigode. Disse que no Rio Grande se joga truco desde o berço, e que o teu berço devia ser de dominó.", {asp: 6})
			GS.record("Caiu na semifinal do campeonato de truco")
		_:
			await M.desfecho("Eliminado pelo Nelsinho", "Perder pro Nelsinho Caô é o fundo do poço do truco. Ele já tá contando pra rua que te deu uma surra de seis. Foi de quatro, e apertado.", {asp: 3, "moral": -5})
			GS.record("Foi eliminado pelo Nelsinho no campeonato de truco")
	await S._acao("jogou o campeonato de truco")

# ================================================================== METE O LOUCO NAS CONVERSAS DO BAR (uma vez por dia, por personagem)
## pid -> [opção, desfecho bom (título, texto), desfecho ruim (título, texto)]
const LOUCO_BAR := {
	"firmino": ["Virar a mesa do truco e gritar SEIS sem ter carta nenhuma", ["Blefe histórico", "O Firmino correu do seis. De verdade, a pé. Você não tinha carta nenhuma."], ["Seis de araque", "Você gritou seis segurando o cardápio. Virado de cabeça pra baixo."]],
	"gumercindo": ["Tomar o chimarrão dele e dizer que tá frio", ["Gaúcho honorário", "Agora você é gaúcho honorário. Paga imposto igual, mas toma mate de graça."], ["Barbaridade, tchê", "Quando gaúcho levanta devagar, é porque já decidiu. Aprendeu correndo."]],
	"genivaldo": ["Virar a dose dele num gole só, na frente dele", ["Respeito de bêbado", "Ele acha que você salvou o fígado dele. Tua camisa nunca mais vai secar."], ["Pagou a conta dele", "A conta inteira do Genivaldo agora é tua. A de hoje e a de 2019."]],
	"naldo": ["Tomar o microfone e cantar por cima dele", ["Dueto de corno", "Contratado pra abrir o show de sábado. Cachê: nada. Camarim: o banheiro."], ["Vaiado pelo Fiado", "O Fiado uivou mais afinado que você. O Naldo quer contratar o Fiado."]],
	"nelsinho": ["Cobrar o Nelsinho no megafone do carro do ovo", ["Pagou de vergonha", "O bairro inteiro ouviu. O Nelsinho pagou metade na hora, só pra você desligar. Dívida paga pelo Nelsinho é que nem cometa: passa rápido e o bairro inteiro sai pra ver."], ["Virou sócio da dívida", "O Nelsinho pegou o megafone e anunciou que vocês dois são sócios. Agora tem três pessoas te cobrando o que é dele."]],
	"beto": ["Oferecer um real pela caminhonete, com cara séria", ["Negociador nato", "Fechado em um e vinte. A caminhonete não anda, mas é sua. E o que vem com ela também."], ["Humilhado pelo Beto", "Entrou pra comprar uma caminhonete e saiu com uma capinha. Ele é bom."]]}

## Reação falada de cada um quando a loucura dá certo / dá errado (texto do balão = áudio).
const LOUCO_FALA := {
	"firmino": ["Seis?! Ocê tá doido, minino! Eu num pago pra ver, não, sô! Fui!", "Deixa eu ver essas carta... Uai, isso aí é o cardápio, sô!"],
	"gumercindo": ["Bah... só louco ou parente faz isso. Toma outra cuia, vivente.", "Frio, tchê? Te dou três quadras de vantagem."],
	"genivaldo": ["Ninguém nunca fez isso por mim. Tu salvou meu fígado, irmão.", "Ladrão de cana! Osvaldo, bota na conta dele! A de hoje e a de dois mil e dezenove!"],
	"naldo": ["Ficou tão ruim que ficou bom. Sábado tu abre o show. De graça.", "A próxima vai pro rapaz que não nasceu pra isso."],
	"beto": ["Um real? Um e cinquenta. Tá, um e vinte, e não se fala mais nisso.", "Caminhonete não. Mas leva essa capinha por cinco. É a tua cara."],
}

static func louco_bar(S, M, pid: String) -> void:
	var me: String = GS.current
	GS.setf("louco_" + pid, int(GS.f("dia", 2)))
	var L: Array = LOUCO_BAR[pid]
	var deu: bool = await S._check(me, String(CORAGEM[me]), 0.42, 0.1, "Mete o louco")
	await CenasLouco.antes(M, pid)
	# cobrança no megafone: a cena do carro do ovo na porta do bar, com o recado no talo
	if pid == "nelsinho":
		if ResourceLoader.exists(ART_OVO_COBRA): S._fundo_cena(ART_OVO_COBRA)
		Sfx.play("carro_ovo", -6)
		await M.say("ovo", "Atenção, bairro! Recado do Bar do Osvaldo: o Nelsinho Caô tá devendo desde a Copa! Paga o homem, Nelsinho! Quem deve no fiado não come ovo! E olha o ovo: trinta por dez real!", "cobra")
		if not deu:
			await M.say("nelsinho", "Atenção, bairro! Eu e esse aí somos sócios na dívida! Quem quiser receber, cobra dele!", "mega")
		else:
			Sfx.play("risada", -4)
		S._fundo_fora()
	elif LOUCO_FALA.has(pid):
		# cena da loucura + a reação do personagem, falada
		var arte := "res://assets/ui/cenas/louco_%s.png" % pid
		if ResourceLoader.exists(arte): S._fundo_cena(arte)
		Sfx.play("ooh", -6)
		if pid == "genivaldo" and me == "osvaldo" and not deu:
			await M.narrate("O Genivaldo arregalou o olho, apontou pro Osvaldo e gritou: 'LADRÃO DE CANA!'. Pro dono da cana.")
		else:
			await M.say(pid, String(LOUCO_FALA[pid][0 if deu else 1]), "lc_ok" if deu else "lc_no")
		S._fundo_fora()
	await CenasLouco.depois(M, pid, deu)
	if deu and pid == "beto": VO.agenda("multa", {"eu": me})
	if deu and pid == "firmino": VO.agenda("cartas", {"eu": me})
	if deu:
		if pid == "nelsinho" or pid == "beto": GS.add_money(6.0, me, "meteu o louco e deu certo")
		await M.desfecho(String(L[1][0]), String(L[1][1]), {"moral": 6, String(CORAGEM[me]): 14})
	elif pid == "genivaldo" and me == "osvaldo":
		await M.desfecho("Bebeu o próprio estoque", "Ele gritou 'LADRÃO DE CANA!' pro dono da cana. O bar inteiro riu. Você bebeu uma dose que era sua, de uma conta que ele nunca vai pagar. Prejuízo em dobro.", {"moral": -8, String(CORAGEM[me]): 4})
	else:
		if pid == "genivaldo": S._pagar(me, 8.0, "", "a conta do Genivaldo")
		await M.desfecho(String(L[2][0]), String(L[2][1]), {"moral": -8, String(CORAGEM[me]): 4})
	await S._acao("meteu o louco com " + String(GS.NAMES.get(pid, pid)))

# ================================================================== AS TRÊS DO SEU FIRMINO (missão em 3 passos, um por dia)
const FIRMINO_MISSAO := ["A dentadura do Firmino sumiu", "Ouvir o causo da onça", "Ser o sinaleiro do Firmino no truco contra o Prefeito"]
static func firmino_passo() -> int: return int(GS.f("firm_passo", 0))
static func firmino_pode() -> bool: return firmino_passo() < 3 and int(GS.f("firm_dia", 0)) != int(GS.f("dia", 2))

static func firmino(S, M) -> void:
	var me: String = GS.current
	var passo: int = firmino_passo()
	GS.setf("firm_dia", int(GS.f("dia", 2))); GS.setf("firm_passo", passo + 1)
	match passo:
		0:
			await M.say("firmino", "Minino, fumiu minha dentadura, fô! Fem ela eu num grito truco, num como torrefmo e num forrio pra viúva. Acha ela pra mim, uai!", "m_dent")
			var id: String = await S._menu(me, "Onde procurar a dentadura do Seu Firmino?", [{"t": "No copo do Genivaldo (tem alguma coisa boiando ali)", "id": "copo"},
				{"t": "Na boca do Fiado", "id": "fiado"}, {"t": "Perguntar pra Dona Cotinha, que ela viu", "id": "cotinha"},
				{"t": "Emprestar a sua própria dentadura pro Firmino" if me == "osvaldo" else "Emprestar a do Seu Osvaldo escondido", "id": "louco", "tag": "METE O LOUCO"}])
			match id:
				"copo":
					GS.add_money(8.0, me, "gratidão do Firmino")
					await M.say("firmino", "Ah, trem bão! Tava de molho na cachaça do Genivaldo. Agora ela tá até mais branca, sô. E com gosto de festa.", "m_dent_ok")
					await M.desfecho("Sorriso de volta", "A dentadura dormiu no copo do Genivaldo. Ele bebeu em volta dela a noite inteira e disse que a cachaça 'tava com mais corpo'.", {"moral": 10, S._asp_papo(me): 8})
				"fiado":
					await M.desfecho("Mordido por tabela", "Você abriu a boca do Fiado. Não tinha dentadura. Tinha um chinelo, meia coxinha e a chave treze do Tonhão. O Fiado ficou ofendido com a revista.", {"moral": -3, S._asp_papo(me): 4})
				"cotinha":
					await M.desfecho("A Cotinha sabia", "A Dona Cotinha sabia onde tava. Sabia a hora, o copo e quem tava do lado. Cobrou uma fofoca em troca. Agora o bairro sabe que você procura dentadura dos outros.", {"moral": 4, S._asp_papo(me): 6})
				"louco":
					if me == "osvaldo":
						if await S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Emprestar a dentadura"):
							await M.desfecho("Sorriso emprestado", "O Firmino passou o dia com o seu sorriso. Ganhou três partidas de truco e xingou os fregueses com a sua voz. Você atendeu o balcão de boca fechada. Ninguém notou a diferença.", {"moral": 6, String(CORAGEM[me]): 14})
						else:
							await M.desfecho("Banguela no balcão", "O Firmino sumiu com a sua dentadura e foi visto sorrindo na missa. Você passou a noite cobrando fiado sem conseguir falar 'fiado'. Saiu 'fiafo'. Ninguém pagou.", {"moral": -8, String(CORAGEM[me]): 4})
					elif await S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Pegar a dentadura do Osvaldo"):
						await M.desfecho("Dentadura emprestada", "O Firmino passou o dia com o sorriso do Osvaldo. Ganhou três partidas de truco e xingou os fregueses com a voz dele. Ninguém notou. Nem o Osvaldo.", {"moral": -4, String(CORAGEM[me]): 14})
					else:
						await M.desfecho("Pego com a boca na botija", "O Osvaldo te pegou com a mão no copo dele. Não deu pra explicar. Não tem explicação que comece com 'eu só queria a sua dentadura'.", {"moral": -12, String(CORAGEM[me]): 4})
		1:
			await M.say("firmino", "Senta aí que eu vou contar. Era noventa e dois. Eu, uma espingarda de rolha e uma onça do tamanho dessa mesa. Ela olhou pra mim. Eu olhei pra ela. Quem correu foi o cachorro.", "m_onca")
			var id2: String = await S._menu(me, "O causo da onça do Seu Firmino:", [{"t": "Acreditar em tudo e pedir mais detalhes", "id": "acredita"},
				{"t": "Duvidar: 'ô Firmino, aqui nem tem onça'", "id": "duvida", "tag": "DUVIDO!"},
				{"t": "Aumentar o causo: 'eu tava lá, eram DUAS onças'", "id": "louco", "tag": "METE O LOUCO"}])
			match id2:
				"acredita":
					await M.say("firmino", "Ocê é um minino de fé. Por isso eu vou contar a parte que eu nunca conto: a onça me devia dinheiro.", "m_onca_fe")
					await M.desfecho("Ouvinte oficial", "Você ouviu o causo inteiro. Duas horas. No fim a onça já falava, jogava truco e tinha ficha no bar. O Firmino te considera família.", {"moral": 8, S._asp_papo(me): 10})
				"duvida":
					if await S._check(me, S._asp_papo(me), 0.4, 0.1, "Duvidar do Firmino"):
						await M.desfecho("Pegou o Firmino na mentira", "Você perguntou a cor da onça. Ele disse 'malhada'. Depois 'preta'. Depois 'era de noite'. O bar inteiro riu. O Firmino riu mais que todo mundo.", {"moral": 6, S._asp_papo(me): 12})
					else:
						await M.desfecho("Desmentido pelo Gumercindo", "O Gumercindo levantou e confirmou a história: 'eu vi a onça, tchê'. Ele nem tava em Minas em noventa e dois. Mas agora são dois contra um.", {"moral": -5, S._asp_papo(me): 4})
				"louco":
					if await S._check(me, S._asp_papo(me), 0.35, 0.1, "Aumentar o causo"):
						GS.add_money(10.0, me, "rodada paga pelo Firmino")
						await M.desfecho("Parceiro de causo", "Vocês dois contaram a história juntos, cada um aumentando um pouco. Terminou com quatro onças, um helicóptero e o Firmino pagando uma rodada de emoção.", {"moral": 10, S._asp_papo(me): 14})
					else:
						await M.desfecho("Mentiu mal", "Você disse que tava lá em noventa e dois. O Firmino fez a conta nos dedos. Você tinha três anos. Ele gritou 'SEIS!' pra tua mentira e o bar inteiro pediu pra ver a carta.", {"moral": -8, S._asp_papo(me): 4})
		_:
			await M.say("firmino", "Hoje eu jogo truco contra o Prefeito, valendo o asfalto da rua. Ocê fica atrás dele e me faz sinal das carta. Discreto, sô! Discreto que nem enterro.", "m_sinal")
			var id3: String = await S._menu(me, "Como avisar o Firmino das cartas do Prefeito?", [{"t": "Piscar o olho esquerdo, de leve", "id": "pisca"},
				{"t": "Coçar a orelha e tossir a quantidade", "id": "tosse", "tag": "DUVIDO!"},
				{"t": "Gritar: 'FIRMINO, ELE TEM O ZAP!'", "id": "louco", "tag": "METE O LOUCO"}])
			match id3:
				"pisca":
					await M.desfecho("Truco honesto, quase", "Você piscou. O Firmino achou que era flerte e ficou sem graça. Perdeu a mão, mas ganhou a partida no grito. O Prefeito prometeu o asfalto. De novo.", {"moral": 5, S._asp_papo(me): 8})
				"tosse":
					if await S._check(me, S._asp_papo(me), 0.45, 0.1, "Sinal de truco"):
						GS.add_money(15.0, me, "parte do Firmino na aposta")
						await M.say("firmino", "Truco! Seis! Nove! Doze, ladrão! Pode asfaltar a rua, seu Prefeito, que véio é véio, uai!", "m_ganhou")
						await M.desfecho("Sinaleiro profissional", "Três tosses, uma coçada e o Firmino limpou a mesa. O Prefeito assinou um papel prometendo o asfalto. O papel era o cardápio do bar, mas tá assinado.", {"moral": 8, S._asp_papo(me): 14})
					else:
						await M.desfecho("Tosse comprida", "Você tossiu tanto que o Padre veio dar a extrema-unção. O Prefeito desconfiou, virou a cadeira e viu você atrás dele com um espelhinho.", {"moral": -8, S._asp_papo(me): 4})
				"louco":
					if await S._check(me, String(CORAGEM[me]), 0.3, 0.1, "Gritar a carta"):
						GS.add_money(20.0, me, "o Prefeito pagou pra acabar")
						await M.desfecho("Truco no grito", "O Prefeito ficou tão nervoso que correu da mão, da mesa e do bar. Deixou vinte reais e a faixa. O Firmino usou a faixa de guardanapo.", {"moral": 4, String(CORAGEM[me]): 16})
					else:
						await M.desfecho("Expulso do truco", "O bar inteiro ouviu. O Prefeito, o Firmino e o Osvaldo te expulsaram juntos. É a primeira vez que os três concordam em alguma coisa.", {"moral": -12, String(CORAGEM[me]): 4})
	await S._acao("ajudou (ou não) o Seu Firmino")
