extends RefCounted
## UM DIA NA PELE DO GENIVALDO (29/12/2026): extra pago, curto e fechado. Não mexe na história nem no jogo salvo.
## Ele acorda no chão do bar com quatro pistas no corpo. Cada pista leva a alguém, e cada alguém a um pedaço de ontem,
## que se JOGA (minigames que já existem). No fim ele descobre de quem é o dinheiro, e a escolha muda o final.
const V := preload("res://scripts/venda/venda.gd")
const P := preload("res://scripts/semana/palco.gd")
const MO := preload("res://scripts/semana/momentos.gd")
const MG := "res://scripts/minigames/%s.gd"
const ETAPAS := ["gd_acorda", "gd_luva", "gd_bingo", "gd_microfone", "gd_chinelo", "gd_final"]
const HORAS := [420, 480, 560, 660, 720, 780]
static func R(x: float, y: float) -> Vector2: return Vector2(x * 1.5, y * 1.5)

static func joga(M, de := 0) -> void:
	GS.new_game(); GS.sem_salvar = true
	GS.chars["genivaldo"] = {"xp": 0, "level": 1, "money": 300.0, "rep": 0, "inv": ["Rolo de dinheiro", "Luva de goleiro", "Cartela de bingo", "Microfone dourado", "Um chinelo"], "asp": {"resenha": 80, "coragem": 30, "moral": 30}}
	GS.current = "genivaldo"
	var g: Dictionary = V.dados()["geni"]
	if de > 0:
		for k in g.get("f", {}): GS.setf(k, g["f"][k])
		GS.chars["genivaldo"]["money"] = float(g.get("m", 300.0))
	await M._begin(); M.fader.color.a = 1.0
	for i in range(clampi(de, 0, 5), 6):
		GS.step = ETAPAS[i]; GS.minutes = HORAS[i]; GS.changed.emit(); M.state = "busy"
		var f := {}
		for k in GS.flags: if String(k).begins_with("gd_"): f[k] = GS.flags[k]
		V.dados()["geni"] = {"e": i, "f": f, "m": GS.chars["genivaldo"]["money"]}; V.grava()
		match i:
			0: await _acorda(M)
			1: await _luva(M)
			2: await _bingo(M)
			3: await _microfone(M)
			4: await _chinelo(M)
			5: await _final(M)
	V.dados()["geni"] = {}; V.grava()
	_cartao(M)

## Põe o Genivaldo na rua, ao lado de quem ele vai interrogar.
static func _vai(M, pid: String, pos: Vector2) -> Node2D:
	await M.fade_out(); await M.go_map("rua", "", false, false); M.state = "busy"
	var n = M.npc(pid); if n == null: n = M.add_npc(pid, pos, "w")
	n.global_position = pos; M.player.global_position = pos + Vector2(-230, 8); M.camera.reset_smoothing()
	await M.fade_in(); await M.player.walk_to(pos + Vector2(-62, 4), 95.0 if not M.auto else 9000.0)
	M.player.face("e"); n.face("w"); return n
## Ontem: a tela fica cor de lembrança, joga, e volta.
static func _ontem(M, hora: String, mg: Control) -> Dictionary:
	Sfx.play("meme_scratch", -6)
	var cor: Color = M.tint.color; M.tint.color = Color(1.0, 0.82, 0.58)
	await M._banner("ONTEM", hora)
	var r: Dictionary = await M.run_minigame(mg)
	M.tint.color = cor; return r
static func _conta(k: String, ok: bool) -> void: GS.setf("gd_" + k, ok)

static func _acorda(M) -> void:
	await M.go_map("bar", "porta", false, false); M.state = "busy"
	for q in ["gumercindo", "naldo", "nelsinho", "tonhao", "firmino"]: M.remove_npc(q)
	var os = P.quem(M, "osvaldo"); M.player.global_position = R(140, 150); M.camera.reset_smoothing()
	if P.liga(M): P.tomba(M.player, 1.0)
	if os: os.global_position = R(112, 150); os.face("e")
	await M.fade_in(); await M.wait(0.8)
	await M.narrate("Sete da manhã. Tem um homem dormindo no chão do bar, de um chinelo só. O homem é você.")
	await M.say("genivaldo", "Ói... quem foi que acendeu o sol, piá?")
	if P.liga(M): await P.levanta(M.player)
	M.player.face("w")
	await M.say("osvaldo", "Levanta, campeão! O bairro inteiro só fala de ontem!")
	await M.say("genivaldo", "Ontem? Ontem foi que dia, daí?")
	await M.narrate("Você bate a mão nos bolsos. Tem uma luva de goleiro, uma cartela de bingo com milho, um microfone dourado e um rolo com R$ 300. Nada disso é seu.")
	await M.say("genivaldo", "Um chinelo só, piá. Ou eu perdi um, ou eu achei um.")
	var c: int = await M.choose("genivaldo", "Trezentos reais. O que você faz com o rolo?", [
		{"t": "Guardar dentro da cueca. Banco nenhum é mais seguro."}, {"t": "Pagar o meu fiado inteiro, à vista", "tag": "METE O LOUCO"}, {"t": "Contar de novo, vai que aumentou"}])
	if c == 1:
		GS.setf("gd_pagou"); GS.add_money(-147.5, "genivaldo", "fiado quitado"); GS.fiado["Genivaldo 51"] = 0.0
		if os and P.liga(M): P.pula(os, 2)
		await M.desfecho("Milagre documentado", "O Osvaldo conferiu a nota na luz, mordeu a moeda e chamou testemunha. O seu fiado sumiu da caderneta pela primeira vez desde 1998. Ele arrancou a página e botou na moldura.", {"moral": 15, "coragem": 10}, "", "genivaldo")
	elif c == 0: await M.narrate("Guardado. Agora você anda diferente, mas anda rico.")
	else: await M.narrate("Você contou três vezes. Deu trezentos, duzentos e oitenta e quinta-feira.")
	await M.say("osvaldo", "Eu não conto nada. Vai tu descobrir, que eu quero é ver a tua cara.")

static func _luva(M) -> void:
	await _vai(M, "lourival", MO.POS["lourival"])
	await M.say("genivaldo", "Essa luva é minha? Cabe a mão. Cabe até a cabeça.")
	await M.say("lourival", "Bah, guri, tu não lembra? Tu entrou pra história! Pela janela do vestiário!")
	var r: Dictionary = await _ontem(M, "TRÊS DA TARDE", load(MG % "goleiro").new())
	var d: int = int(r.get("defesas", 0)); _conta("luva", d >= 3)
	if d >= 3: await M.desfecho("O muro do Unidos", "Você defendeu %d com a cara e uma com a sombra. O time te carregou no ombro até o bar. O técnico pediu a luva de volta. Você disse que a mão tinha ficado dentro." % d, {"coragem": 20, "moral": 10}, "", "genivaldo")
	else: await M.desfecho("Peneira com sentimento", "Passou tudo. Mas depois do quarto gol você abraçou o atacante e contou da sua infância. Ele chorou, perdeu o pênalti e trocou de time. O Unidos ganhou por desistência.", {"moral": 15}, "", "genivaldo")

static func _bingo(M) -> void:
	await _vai(M, "padre", MO.POS["padre"])
	await M.say("genivaldo", "Bingo? Eu ganhei ou eu só gritei, seu padre?")
	await M.say("padre", "Meu filho, ontem cê gritou bingo onze vezes. O jogo nem tinha começado, uai!")
	var r: Dictionary = await _ontem(M, "SEIS DA TARDE", load(MG % "bingo").new())
	var ok: bool = r.get("win", false); _conta("bingo", ok)
	if ok: await M.desfecho("Bingo de verdade", "No décimo segundo grito era bingo mesmo. Ninguém acreditou. O padre conferiu a cartela rezando. Você ganhou um frango assado e dividiu com o santo. O santo não comeu.", {"resenha": 20, "moral": 10}, "", "genivaldo")
	else: await M.desfecho("Bingo na cartela errada", "Você marcou a cartela da vizinha, a toalha da mesa e a mão do sacristão. A vizinha ganhou com o seu milho. Ela te deu um beijo na testa e uma asa de frango.", {"resenha": 10, "moral": 10}, "", "genivaldo")

static func _microfone(M) -> void:
	await _vai(M, "bira", Vector2(1180, 384))
	await M.say("genivaldo", "Eu cantei, piá? Cantei o quê? Cantei quem?")
	await M.say("bira", "Ontem foi histórico, meu querido ouvinte! Tirei o microfone da tua mão três vezes. Na quarta, eu pedi autógrafo.")
	var r: Dictionary = await _ontem(M, "NOVE DA NOITE", load(MG % "danca").new("genivaldo", 3, "naldo"))
	var ok: bool = r.get("win", false); _conta("micro", ok)
	if ok: await M.desfecho("A voz e o corpo do bairro", "Você cantou, dançou e fez a segunda voz sozinho. O Naldo pediu pra abrir o SEU show. A Bira FM tocou a gravação até o vizinho cortar o fio.", {"resenha": 25, "coragem": 10}, "", "genivaldo")
	else: await M.desfecho("Cantor de uma nota", "Era a nota errada, mas foi com emoção. Você dedicou a música pra 'aquela mulher ali'. Era o poste. O bairro inteiro cantou junto pra ajudar.", {"resenha": 15, "moral": 5}, "", "genivaldo")

static func _chinelo(M) -> void:
	await _vai(M, "adilson", Vector2(420, 480))
	await M.say("adilson", "Eu te levei pra casa ontem, Genivaldo. Três vezes! Ocê voltava antes de mim!")
	var r: Dictionary = await _ontem(M, "MEIA-NOITE", load(MG % "caminho_casa").new("adilson"))
	var ok: bool = r.get("win", false); _conta("chinelo", ok)
	if ok: await M.desfecho("Chegou em casa. E voltou.", "O Adilson te botou na cama, apagou a luz e foi embora. Quando ele chegou no bar pra contar, você já estava lá, pedindo a saideira. O chinelo ficou dormindo no seu lugar.", {"resenha": 10, "coragem": 10}, "", "genivaldo")
	else: await M.desfecho("O bueiro ficou com ele", "Você caiu, o chinelo não quis voltar e você respeitou a decisão dele. Dormiu no bar por solidariedade. Do bueiro ainda sai um cheiro de pé.", {"moral": 5, "coragem": 5}, "", "genivaldo")
	await M.narrate("Falta uma pista só. O rolo de dinheiro. E aí, no meio da rua, a lembrança chega. Atrasada, mas chega.")
	await M.say("genivaldo", "Agora eu lembrei! Esse dinheiro não é meu, daí. É do bar!")

static func _final(M) -> void:
	await M.fade_out(); await M.go_map("bar", "porta", false, false); M.state = "busy"
	var os = P.quem(M, "osvaldo"); M.player.global_position = R(128, 170); M.player.face("n"); if os: os.global_position = R(128, 132); os.face("s")
	M.camera.reset_smoothing(); await M.fade_in()
	await M.narrate("Ontem, em cada lugar que passou, você tirou o boné que não tem e pediu uma ajuda. Hoje o bar faz trinta anos. A vaquinha era sua. A surpresa também. Você só esqueceu de tudo.")
	var c: int = await M.choose("genivaldo", "O bar inteiro está olhando. E o Osvaldo não sabe de nada.", [
		{"t": "Entregar o rolo pro Osvaldo"}, {"t": "Fingir que não lembra de dinheiro nenhum", "tag": "DUVIDO!"}, {"t": "Pedir uma gelada e botar na conta da vaquinha", "tag": "METE O LOUCO"}])
	var bom := c != 1; GS.setf("gd_bom", bom)
	if c == 1:
		await M.say("genivaldo", "Dinheiro? Que dinheiro, piá? Eu nem tenho bolso, daí.")
		await M.narrate("O Fiado não acreditou. Meteu o focinho no esconderijo, puxou o rolo e correu o bar inteiro com ele na boca.")
		if P.liga(M): Sfx.play("desliza", -2); await P.joga(M, "nota", M.player.global_position + Vector2(0, -30), (os.global_position if os else R(128, 132)) + Vector2(0, -20), 60.0, 0.6, 28.0, false, 3.0)
		await M.say("osvaldo", "Isso aqui não é choro, não. É cebola. Eu ia cortar uma cebola amanhã.")
		await M.desfecho("O cachorro levou a fama", "O Fiado ganhou o parabéns, o bolo e uma medalha de tampinha. Você ganhou uma vassourada de carinho. No dia seguinte acordou no chão do bar com um peixe vivo, uma algema e a faixa de Miss Vaneirão. Ontem foi que dia?", {"resenha": 20, "moral": -10}, "", "genivaldo")
	else:
		await M.say("genivaldo", "Feliz aniversário, Osvaldo. Eu ia embrulhar, mas dormi em cima.")
		if GS.f("gd_pagou", false):
			await M.narrate("O Osvaldo contou. Faltavam cento e quarenta e sete e cinquenta. Ele olhou a página do seu fiado na moldura. Olhou você. Fez a conta.")
			await M.narrate("'Tu pagou o que me devia... com o MEU presente?' Você levantou o chinelo em sinal de paz.")
		if c == 2: await M.narrate("Você já estava com a gelada na mão. Ninguém viu você pedir. Nem você.")
		await M.say("osvaldo", "Isso aqui não é choro, não. É cebola. Eu ia cortar uma cebola amanhã.")
		if P.liga(M): P.todos_pulam(M, P.plateia(M), "", 2)
		await M.desfecho("O mais querido", "O bairro inteiro cantou parabéns, cada um numa rua diferente da música. O Osvaldo pregou uma placa no seu pedaço de chão: 'RESERVADO PRO GENIVALDO. NÃO ACORDAR.'" + (" E abriu um fiado novo pra você. De R$ 147,50." if GS.f("gd_pagou", false) else ""), {"moral": 40, "resenha": 20}, "", "genivaldo")

## Sair no meio: a etapa já está salva; recarrega a cena inteira para nenhuma fala velha acordar no menu.
static func dentro() -> bool: return GS.sem_salvar and GS.current == "genivaldo" and GS.step.begins_with("gd_")
static func pausa(M) -> void:
	if M.overlay.has_node("sai_geni") or M._mg_atual != null: return
	var raiz := Control.new(); raiz.name = "sai_geni"; raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); raiz.mouse_filter = Control.MOUSE_FILTER_STOP; raiz.theme = UiTheme.make(); raiz.z_index = 50; M.overlay.add_child(raiz)
	var e := ColorRect.new(); e.color = Color(0.07, 0.04, 0.03, 0.88); e.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); e.mouse_filter = Control.MOUSE_FILTER_IGNORE; raiz.add_child(e)
	var v := VBoxContainer.new(); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.add_theme_constant_override("separation", 12); raiz.add_child(v)
	var l := UiTheme.label("Sair do Dia do Genivaldo?", 24, UiTheme.YELLOW, 4); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	var l2 := UiTheme.label("Ele não lembra de nada, mas o jogo lembra: volta no começo desta parte.", 16, UiTheme.CREAM, 3); l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l2)
	for o in [["CONTINUAR JOGANDO", UiTheme.B_OK, func(): raiz.queue_free()], ["Sair pro menu inicial", UiTheme.B_MENU, func(): GS.sem_salvar = false; M.get_tree().paused = false; M.get_tree().reload_current_scene()]]:
		var b := Button.new(); b.text = o[0]; b.custom_minimum_size = Vector2(260, 44); b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; UiTheme.relevo(b, o[1]); b.pressed.connect(o[2]); v.add_child(b)

static func vitorias() -> int:
	var n := 0
	for k in ["luva", "bingo", "micro", "chinelo"]: n += 1 if GS.f("gd_" + k, false) else 0
	return n
const FEZ := {"luva": ["Fechei o gol", "Abracei o atacante"], "bingo": ["Ganhei o frango", "Marquei a toalha da mesa"], "micro": ["Dei show no baile", "Cantei pro poste"], "chinelo": ["Cheguei em casa e voltei", "Perdi o chinelo pro bueiro"]}

static func _cartao(M) -> void:
	if M.auto: print("GENIVALDO OK vitorias=", vitorias(), " bom=", GS.f("gd_bom", false)); return
	M.state = "menu"; M.hud.hide(); M.touch.hide(); Sfx.music("bar")
	var L: Control = M.menus._dim(0.0); var W: float = L.get_viewport_rect().size.x; var H: float = L.get_viewport_rect().size.y; var m = M.menus
	m._demo_img(L, "res://assets/ui/title_keyart.png", Rect2(0, 0, W, H), TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	var e := ColorRect.new(); e.color = Color(0.07, 0.04, 0.03, 0.86); e.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); L.add_child(e)
	var pw := minf((H - 78.0) * 0.92, W * 0.34)
	m._demo_img(L, "res://assets/portraits/genivaldo.png", Rect2(14, 20, pw, H - 90.0))
	var x := pw + 26.0; var lw := W - x - 14.0
	m._demo_txt(L, "ONTEM EU...", Rect2(x, 14, lw, 34), 30, UiTheme.YELLOW, 8)
	var i := 0
	for k in FEZ:
		var ok: bool = GS.f("gd_" + k, false)
		m._demo_txt(L, FEZ[k][0 if ok else 1], Rect2(x, 58 + i * 34, lw, 30), 20, UiTheme.GREEN if ok else UiTheme.ORANGE); i += 1
	m._demo_txt(L, "E hoje sou O MAIS QUERIDO DO BAR" if GS.f("gd_bom", false) else "E hoje quem levou a fama foi o cachorro", Rect2(x, 202, lw, 30), 19, UiTheme.CREAM)
	var av: Label = m._demo_txt(L, "Tire um print e marque quem acorda assim", Rect2(x, 238, lw, 40), 15, Color.WHITE)
	var b1: Button = m._btn(L, "MANDAR PRO GRUPO", func():
		V.manda("Joguei um dia na pele do Genivaldo. Ontem eu %s e %s. E você, lembra de ontem? " % [String(FEZ["luva"][0 if GS.f("gd_luva", false) else 1]).to_lower(), String(FEZ["micro"][0 if GS.f("gd_micro", false) else 1]).to_lower()])
		for j in 40:
			await M.get_tree().create_timer(0.25).timeout
			if not is_instance_valid(av): return
			if V.resposta() == "copiou": av.text = "CONVITE COPIADO! Cole no grupo com o print desta tela."; return
			if V.resposta() == "nao": av.text = "Tire um print desta tela e mande no grupo."; return
			if V.resposta() == "foi": return, 210)
	b1.position = Vector2(x + 4, H - 54)
	var b2: Button = m._btn(L, "Menu inicial", func(): M.volta_titulo(), 140); b2.position = Vector2(x + 224, H - 54)
