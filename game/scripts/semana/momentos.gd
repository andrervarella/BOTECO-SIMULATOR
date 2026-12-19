extends RefCounted
## MOMENTOS DO BAIRRO (aprovados pelo André em 19/12): "menos sistema, mais momento".
## Apelido do bairro, grupo do zap, caderneta do fiado, carro do ovo, velório do devedor,
## Padre Quirino (bingo e confessionário), Dona Zuleide (previsão e búzios),
## Seu Lourival (Unidos do Fiado, futebol de várzea) e Uélinton (entregas).
## Personagens originais. Toda conversa nova tem a resposta educada e a "METE O LOUCO".

const Penalti := preload("res://scripts/minigames/penalti.gd")
const Bingo := preload("res://scripts/minigames/bingo.gd")
const Buzios := preload("res://scripts/minigames/buzios.gd")
const Goleiro := preload("res://scripts/minigames/goleiro.gd")
const ART_HEROI := "res://assets/endings/desfecho_genivaldo_heroi.jpg"

const POS := {"padre": Vector2(2320, 396), "zuleide": Vector2(420, 396), "lourival": Vector2(1960, 724), "uelinton": Vector2(1110, 664)}
const ART_IGREJA := "res://assets/ui/cenas/igreja_quermesse.png"
const ART_CAMPO := "res://assets/ui/cenas/campo_varzea.png"
const ART_VELORIO := "res://assets/ui/cenas/velorio.png"
const CARRO_OVO := "res://assets/props/carro_ovo.png"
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
	for m in msgs.slice(maxi(0, msgs.size() - 5)):
		var b := PanelContainer.new()
		var bs := UiTheme.box(Color("ffffff"), Color("c8bfb0"), 1, 8, 1.0); bs.set_content_margin_all(6)
		b.add_theme_stylebox_override("panel", bs); b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bv := VBoxContainer.new(); bv.add_theme_constant_override("separation", 1); b.add_child(bv)
		bv.add_child(UiTheme.label(String(m["q"]), 11, (ZAP_COR.get(String(m["q"]), Color("808080")) as Color).darkened(0.25)))
		var t := UiTheme.label(String(m["t"]), 12, Color("2a2018"))
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.custom_minimum_size = Vector2(430, 0); bv.add_child(t)
		mi += 1 + randi() % 6
		var h := UiTheme.label("%02d:%02d" % [hora, mi % 60], 9, Color("8a8078")); h.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; bv.add_child(h)
		body.add_child(b)
	var hint := UiTheme.label("toque para continuar", 10, Color("6a6058")); hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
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
		var a := UiTheme.label("%d. %s" % [k, String(it[0])], 14, Color("2a2a6a")); a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(a); row.add_child(UiTheme.label(GS.brl(float(it[1])), 14, Color("a01818")))
		v.add_child(row)
	if L.is_empty(): v.add_child(UiTheme.label("Ninguém deve nada. O Osvaldo tá desconfiado.", 13, Color("2a2a6a")))
	v.add_child(UiTheme.label("TOTAL PENDURADO: %s" % GS.brl(total), 15, Color("7a1e1e")))
	for pid in ["adilson", "tonhao", "osvaldo"]:
		if apelido(pid) != "": v.add_child(UiTheme.label("Obs.: %s agora atende por \"%s\"." % [String(GS.NAMES[pid]).split(" ")[0], apelido(pid)], 11, Color("3a3a3a")))
	var hint := UiTheme.label("toque para continuar", 10, Color("6a6058")); hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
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
	await M.say(id, String(OVO_SERIO[id]))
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
	await M.narrate("CARRO DO OVO, no talo do megafone: \"OLHA O OVO! TRINTA OVO É DEZ REAL! OVO BRANCO, OVO VERMELHO, OVO DE GRANJA E OVO DE PROCEDÊNCIA DUVIDOSA! CORRE, DONA MARIA, QUE O MOTORISTA NÃO TEM FREIO!\"")
	await M.say("zemaria", ["Ô do ovo! Me diz uma coisa: teu ovo é grande mesmo ou é o megafone que aumenta?", "Ô, moço do ovo! Esse teu ovo aí é fresco? Porque o meu, faz tempo que ninguém confere."][randi() % 2])
	await M.narrate("O motorista do ovo, sem tirar a mão da buzina: \"Meu ovo é caipira, tio! Pequeno, mas honesto! E o do senhor, pela cor, já passou da validade!\" O bar inteiro fez 'OOOH'.")
	await M.say(id, String(OVO_VOLTA[id]))
	zap_add("Dona Cotinha", "O carro do ovo passou bem na hora que o %s ia falar coisa séria. Nunca vamos saber. Eu vou descobrir." % String(GS.NAMES.get(id, id)))

# ================================================================== VELÓRIO DO SEU JUVÊNCIO (devia pra todo mundo)
static func velorio(S, M) -> void:
	GS.setf("velorio_feito", true)
	var me: String = GS.current
	if ResourceLoader.exists(ART_VELORIO): S._fundo_cena(ART_VELORIO)
	await M.narrate("Sexta de manhã. Morreu o Seu Juvêncio Pindura, o homem que devia pra todo mundo. O bairro inteiro foi no velório. De luto? Não. De caderneta na mão.")
	await M.say("osvaldo" if me != "osvaldo" else "zemaria", "Cento e doze reais de cachaça. Ele dizia 'bota na conta que eu não fujo'. Olha aí onde ele tá: fugiu.")
	var opts: Array = [{"t": "Dar os pêsames pra viúva e comer um salgadinho", "id": "pesames"},
		{"t": "Fazer um discurso emocionado", "id": "discurso", "tag": "DUVIDO!"},
		{"t": "Cobrar a viúva ali mesmo, do lado do caixão", "id": "cobrar", "tag": "METE O LOUCO"}]
	var id: String = await S._menu(me, "O que fazer no velório do maior devedor do bairro?", opts)
	match id:
		"pesames":
			S._comer(me, 2)
			await M.desfecho("Coxinha de velório", "Você abraçou a viúva, falou 'ele era um homem bom' e comeu sete coxinhas. Ninguém acreditou na primeira parte. A segunda, todo mundo viu.", {"moral": 8})
		"discurso":
			if S._check(me, S._asp_papo(me), 0.4, 0.1, "Discurso no velório"):
				await M.desfecho("Não ficou um olho seco", "Você falou tão bonito que até quem veio cobrar chorou. O Nelsinho perdoou a dívida. Depois lembrou que era ele que devia.", {"moral": 14, S._asp_papo(me): 12})
			else:
				await M.desfecho("Nome errado do defunto", "Você chamou o Juvêncio de 'Jurandir' três vezes. O Jurandir, vivo, do lado de fora, se benzeu e foi embora correndo.", {"moral": -8, S._asp_papo(me): 4})
		"cobrar":
			if S._check(me, String(CORAGEM[me]), 0.35, 0.1, "Cobrar a viúva"):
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
			if S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Ouvir o confessionário"):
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
			if S._check(me, S._asp_papo(me), 0.4, 0.1, "Simpatia do truco"):
				GS.setf("sorte_dia", d); GS.setf("sorte_val", 2)
				await M.desfecho("Simpatia do zap", "Ela mandou você dormir com o zap debaixo do travesseiro e uma cueca virada do avesso. Não faz sentido nenhum. Mas você tá se sentindo invencível.", {"moral": 2, S._asp_papo(me): 10})
			else:
				GS.setf("sorte_dia", d); GS.setf("sorte_val", -1)
				await M.desfecho("Banho de arruda", "Ela falou que truco é coisa do capeta e te deu um banho de arruda ali mesmo, na calçada. Você vai passar o dia cheirando a tempero.", {"moral": -6, S._asp_papo(me): 3})
			await S._acao("pediu simpatia pra Dona Zuleide")
		_:
			await M.say("zuleide", "Deus te acompanhe, meu filho. E se Ele cansar, eu acompanho.", "tchau")

# ================================================================== UÉLINTON (bico de entrega: endereço de várzea)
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
		opts.append({"t": "Bico: fazer 3 entregas de bicicleta (R$ 6 cada)", "id": "bico", "tag": "BICO"})
		opts.append({"t": "Fazer as 3 entregas de olho fechado, valendo o dobro", "id": "louco", "tag": "METE O LOUCO"})
	opts.append({"t": "Só mandando um salve.", "id": "nada"})
	Sfx.say("uelinton", "menu")
	var id: String = await S._menu("uelinton", "E aí, tio? Quer pegar umas entregas? O endereço é meio na base da fé.", opts)
	if id == "nada":
		await M.say("uelinton", "Valeu, tio! Se precisar de atalho, eu sei um que passa por dentro da casa do Firmino.", "tchau")
		return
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
		if louco and acertou and not S._check(me, String(CORAGEM[me]), 0.45, 0.1, "Pedalar de olho fechado"): acertou = false
		if acertou:
			certas += 1
			GS.toast.emit("Entregou certo!", "xp")
		else:
			GS.toast.emit("Entregou na casa errada!", "loss")
	var grana: float = certas * (12.0 if louco else 6.0)
	if grana > 0.0: GS.add_money(grana, me, "entregas do Uélinton")
	if certas == 3:
		await M.desfecho("Motoboy honorário", "Três entregas, três acertos. O Uélinton te deu um capacete rachado de presente e falou: 'tio, o senhor nasceu pra isso'. Não era um elogio.", {"moral": 6, String(CORAGEM[me]): 10})
	elif certas > 0:
		await M.desfecho("Entrega meia-boca", "Acertou %d de 3. A marmita que foi pro lugar errado virou almoço do Fiado. Ele deu cinco estrelas." % certas, {"moral": 0, String(CORAGEM[me]): 5})
	else:
		await M.desfecho("Entrega no endereço errado", "Errou as três. Uma pizza foi parar na missa, outra no ferro-velho e a terceira ninguém sabe. O Uélinton te bloqueou.", {"moral": -8, String(CORAGEM[me]): 2})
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
			if S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Pedir a dez"):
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
			if S._check(me, S._asp_papo(me), 0.45, 0.1, "Convocar o time"):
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
	if ResourceLoader.exists(ART_CAMPO): S._fundo_cena(ART_CAMPO)
	Sfx.music("varzea")
	await M.narrate("DOMINGO, CAMPO DO BURACÃO. Unidos do Fiado x Real Matismo. Tem %s na torcida, um cachorro em campo e uma trave mais torta que a outra." % ("o bairro inteiro" if torcida() >= 3 else "meia dúzia de gato pingado"))
	# 1. preleção
	await M.say("lourival", "Escuta aqui, bando de perna de pau! Hoje é guerra! Quem não correr, eu boto o Fiado no lugar. E ele corre mais que vocês tudo.", "prelecao")
	var p: String = await S._menu(me, "A preleção do Lourival pede uma resposta:", [{"t": "Pode deixar, professor. A gente vai honrar a camisa.", "id": "ok"},
		{"t": "Professor, e se a gente jogasse... bem?", "id": "louco", "tag": "METE O LOUCO"}])
	if p == "louco":
		if S._check(me, pap, 0.4, 0.1, "Responder o professor"):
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
		if S._check(me, String(CORAGEM[me]), 0.45, 0.1, "Lance de várzea"):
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
	await M.say("genivaldo", "Eu não tô bêbado... eu tô concentrado. Pode chutar que eu pego. Qual das três bolas é a de verdade?")
	await M.narrate("O Real Matismo bate primeiro. São seis cobranças. Tática do Lourival: 'bota a cara na frente, Genivaldo, que a cara tu não usa pra nada mesmo'.")
	var rg: Dictionary = await M.run_minigame(Goleiro.new())
	var defs: int = int(rg["defesas"])
	GS.setf("var_defesas", defs)
	var gols_deles: int = 6 - defs
	if defs >= 3:
		await M.narrate("O Genivaldo pegou %d com a cara. Tá com um olho de cada cor, um galo na testa e sorrindo sem um dente. Perguntou quanto tava o jogo e quem era ele." % defs)
	else:
		await M.narrate("O Genivaldo pegou só %d. Em compensação, a cara dele tá quase intacta. Ele acha que isso é vitória." % defs)
	await M.narrate("Agora é com você: o Real Matismo fez %d. Do outro lado, o goleiro deles é o Beto do Rolo, que joga de luva e de olho no ponto do bar." % gols_deles)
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
			GS.mexe({"moral": 6}, "apartou a briga", me)
		"segura":
			if torcida() >= 3 or S._check(me, pap, 0.5, 0.1, "Segura eu"):
				GS.toast.emit("Seguraram você. Ufa. Era o plano.", "xp")
			else:
				GS.toast.emit("Ninguém segurou. Você teve que ir.", "loss"); briga = true
		"louco":
			briga = true
	if briga and not S._check(me, String(CORAGEM[me]), 0.35, 0.1, "Voadora"):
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
		zap_add("Bira FM", "É CAMPEÃO! O Unidos do Fiado ganhou do Real Matismo nos pênaltis! O troféu é uma garrafa. Vazia. Mas é nossa!")
		if ResourceLoader.exists(ART_HEROI): M.DESFECHO_ART_EXTRA["Campeão do bairro"] = ART_HEROI
		zap_add("Dona Cotinha", "Gente, o Genivaldo defendeu pênalti COM A CARA. Tá sendo carregado no ombro. Derrubaram ele duas vezes, mas tão carregando.")
		await M.desfecho("Campeão do bairro", "O Unidos do Fiado é campeão! O herói foi o Genivaldo, que defendeu pênalti com a cara e só descobriu no dia seguinte. Tá sendo carregado no ombro, todo arrebentado e rindo. O troféu é uma garrafa pintada de dourado. Ele já bebeu o que tinha dentro.", {"moral": 18, String(CORAGEM[me]): 12})
	elif int(r["gols"]) >= 2 or int(GS.f("var_defesas", 0)) >= 3:
		GS.setf("var_res", "vice")
		await M.desfecho("Vice honroso", "Perdeu nos pênaltis por um gol. O Lourival disse que 'vice é o primeiro dos últimos', e depois pagou uma rodada. No fiado.", {"moral": 5, String(CORAGEM[me]): 6})
	else:
		GS.setf("var_res", "isolou")
		await M.desfecho("Isolou a taça", "Os pênaltis foram todos pro telhado da Dona Cotinha. Ela agora tem cinco bolas e uma loja de artigos esportivos.", {"moral": -7, String(CORAGEM[me]): 3})
	await _resenha(S, M, win)

static func _resenha(S, M, win: bool) -> void:
	await M.narrate("RESENHA NO BAR. %s O bar encheu, a conta subiu, e o jogo vai ser contado de um jeito diferente por cada um até o Natal." % ("Quem ganhou não paga." if win else "Quem perdeu paga a conta. Todo mundo perdeu."))
	await S._acao("jogou o clássico de domingo")

static func linha_final() -> String:
	match String(GS.f("var_res", "")):
		"campeao": return "Unidos do Fiado: CAMPEÃO do bairro. O troféu é uma garrafa."
		"vice": return "Unidos do Fiado: vice honroso, perdeu nos pênaltis."
		"isolou": return "Unidos do Fiado: isolou a taça no telhado da Dona Cotinha."
		"wo": return "Unidos do Fiado: W.O. por briga. O juiz ainda tá sumido."
	return "Unidos do Fiado: você nem apareceu no jogo de domingo. O Lourival anotou."

# ================================================================== FALTOU LUZ NA MÃO DECISIVA DO TRUCO
static func apagao_truco(S, M, valor: float) -> void:
	var me: String = GS.current
	await M.narrate("FALTOU LUZ NO BAIRRO INTEIRO, bem na mão decisiva. No escuro, só se ouve o freezer morrendo e o Firmino embaralhando alguma coisa.")
	await M.say("firmino", "Uai, sô! Eu tava com o zap na mão! Pode perguntar pra qualquer um que não viu. Paga aí, minino!")
	var id: String = await S._menu(me, "No escuro, todo mundo jura que ia ganhar. E você?", [{"t": "Melar o jogo: ninguém ganha, ninguém perde", "id": "melar"},
		{"t": "Jurar pela mãe que o zap era seu", "id": "jurar", "tag": "DUVIDO!"},
		{"t": "Passar a mão no dinheiro da mesa enquanto tá escuro", "id": "mao", "tag": "METE O LOUCO"}])
	match id:
		"melar":
			await M.desfecho("Apagão honesto", "Vocês melaram o jogo. A luz voltou e as cartas do Firmino eram todas da mesma cor. De outro baralho. Ninguém comentou.", {"moral": 5})
		"jurar":
			await S._resultado_aposta(me, S._check(me, S._asp_papo(me), 0.45, 0.1, "Jurar no escuro"), valor, "truco", "Seu Firmino")
		"mao":
			if S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Mão no escuro"):
				GS.add_money(valor, me, "sumiu da mesa no apagão")
				await M.desfecho("Mão leve no escuro", "Quando a luz voltou, o dinheiro da mesa tinha sumido. Todo mundo olhou pro Nelsinho. Coitado. Dessa vez não foi ele.", {"moral": -6, String(CORAGEM[me]): 12})
			else:
				S._pagar(me, valor, "", "pego com a mão na mesa")
				await M.desfecho("Apagão: mão boba", "A luz voltou na hora exata. Você, de pé, com a mão no dinheiro e a outra no copo do Firmino. O bar inteiro aplaudiu. De raiva.", {"moral": -14, String(CORAGEM[me]): 4})

# ================================================================== DOPAMINA NOS MINIGAMES (sequência, bico do dia, prêmio surpresa, recorde do bairro)
const MG_NOME := {"truco": "Truco", "sinuca": "Sinuca", "atendimento": "Balcão do bar", "conserto": "Conserto na oficina", "tijolo": "Obra do Vardeci",
	"espetinho": "Espetinho", "danca": "Baile", "bingo": "Bingo da quermesse", "buzios": "Búzios", "penalti": "Pênalti", "goleiro": "Genivaldo no gol", "brasa": "Brasa"}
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
	if r.get("apagao", false): return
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
	await M.narrate("CRIME NO BAIRRO. Sumiu a vassoura do Seu Osvaldo. A mesma que expulsa bêbado desde 1989. Sem ela, o bar não fecha: ninguém sai.")
	if me != "osvaldo": await M.say("osvaldo", "Minha vassoura! Vinte anos comigo! Tu vai descobrir quem foi, ou eu ponho na TUA conta.")
	else: await M.narrate("O Osvaldo olhou o canto vazio atrás do freezer e sentiu um vazio também. Hoje ele mesmo vai investigar.")
	await M.say("cotinha", "Eu não vi nada. Só vi um homem de saia preta, comprida, saindo de fininho com um cabo debaixo do braço. Mas não vi nada.")
	await M.say("jurandir", "De madrugada passou um vulto varrendo a calçada e cantando baixinho. No fim ele falou 'amém' pra vassoura. Eu fingi que tava dormindo.")
	await M.say("dico", "Égua, macho! Ontem veio um freguês comprar vela e sabão em pó. Fiado. Disse que Deus pagava. Até agora Deus não passou aqui.")
	var id: String = await S._menu(me, "Três pistas. Quem levou a vassoura do Osvaldo?", [{"t": "O Nelsinho Caô (ele sempre é culpado de alguma coisa)", "id": "nelsinho"},
		{"t": "O Padre Quirino", "id": "padre"}, {"t": "O Genivaldo, que achou que era um microfone", "id": "genivaldo"},
		{"t": "Acusar a Dona Cotinha na frente do bairro inteiro", "id": "cotinha", "tag": "METE O LOUCO"}])
	match id:
		"padre":
			GS.add_money(15.0, me, "recompensa da vassoura")
			await M.say("padre", "Meu filho... foi um empréstimo. Um empréstimo de fé. A igreja tava imunda e a vassoura do Osvaldo já viu mais pecado que a minha.")
			await M.desfecho("Detetive de boteco", "Caso resolvido! O Padre devolveu a vassoura benta e lavada. O Osvaldo pagou a recompensa e reclamou que agora ela não assusta mais ninguém.", {"moral": 12, S._asp_papo(me): 12})
		"cotinha":
			if S._check(me, String(CORAGEM[me]), 0.25, 0.08, "Acusar a Cotinha"):
				await M.desfecho("Acusou e acertou por tabela", "A Cotinha ficou tão ofendida que entregou o Padre na hora, com data, hora e a cor da meia dele. Caso resolvido pelo método errado.", {"moral": 4, String(CORAGEM[me]): 14})
			else:
				await M.desfecho("Processado pela Cotinha", "Você acusou a Dona Cotinha. Em dez minutos o bairro inteiro sabia de três segredos seus. Dois eram verdade. O terceiro ela inventou na hora, e é o que pegou.", {"moral": -14, String(CORAGEM[me]): 4})
		_:
			var quem: String = "O Nelsinho" if id == "nelsinho" else "O Genivaldo"
			await M.desfecho("Inocente pela primeira vez", "%s era inocente. Pela primeira vez na vida. Ele chorou de emoção e pediu o documento por escrito. A vassoura apareceu domingo, na missa, varrendo sozinha." % quem, {"moral": -6, S._asp_papo(me): 4})

# ================================================================== GUERRA DO DISJUNTOR (paredão x caixa de som da igreja)
static func disjuntor(S, M) -> void:
	GS.setf("disjuntor_feito", true)
	var me: String = GS.current
	await M.narrate("SÁBADO À NOITE. De um lado, o paredão do baile, tremendo a janela da Cotinha. Do outro, a caixa de som da quermesse, com o Padre cantando parabéns pra santo. Cada um aumenta mais que o outro.")
	await M.say("padre", "Em nome do Pai, abaixa esse som! ...Não abaixou? Então o Senhor vai aumentar o Dele.")
	await M.narrate("Aí alguém teve a ideia: desligar o disjuntor do quarteirão. Caiu tudo. O paredão, a quermesse, o freezer do Osvaldo e a novela da Cotinha, bem no último capítulo.")
	var id: String = await S._menu(me, "O bairro inteiro no escuro. E agora?", [{"t": "Religar o disjuntor e pedir pros dois abaixarem um pouco", "id": "paz"},
		{"t": "Juntar os dois sons: forró de igreja no paredão", "id": "junta", "tag": "DUVIDO!"},
		{"t": "Religar só o freezer do bar e vender gelada no escuro pelo dobro", "id": "louco", "tag": "METE O LOUCO"}])
	match id:
		"paz":
			await M.desfecho("Paz de quinze minutos", "Você religou e pediu calma. Durou quinze minutos. Depois o Padre descobriu o botão do grave. Mas a Cotinha viu o fim da novela, e isso salvou vidas.", {"moral": 10})
		"junta":
			if S._check(me, S._asp_papo(me), 0.4, 0.1, "Juntar os dois sons"):
				GS.add_money(12.0, me, "caixinha do forró de igreja")
				await M.desfecho("Forró de sacristia", "Deu certo: o paredão tocou hino em ritmo de forró. O Padre dançou. Disse que era 'louvor com movimento'. A quermesse nunca arrecadou tanto.", {"moral": 14, S._asp_papo(me): 12})
			else:
				await M.desfecho("Microfonia do além", "Você ligou um som no outro. Deu uma microfonia que estourou três lâmpadas e fez o Fiado uivar em lá menor. Os dois lados agora brigam com você.", {"moral": -8, S._asp_papo(me): 4})
		"louco":
			if S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Vender gelada no escuro"):
				GS.add_money(25.0, me, "gelada no apagão")
				await M.desfecho("Rei do apagão", "Você vendeu gelada pelo dobro pro baile e pra quermesse ao mesmo tempo. No escuro ninguém viu o preço. Nem o troco. Nem que metade era guaraná.", {"moral": -5, String(CORAGEM[me]): 14})
			else:
				await M.desfecho("Pego pelo disjuntor", "A luz voltou com você agachado no relógio de energia, com o fio na mão. O bairro inteiro concluiu que foi você que desligou. Não foi. Mas agora foi.", {"moral": -12, String(CORAGEM[me]): 4})
