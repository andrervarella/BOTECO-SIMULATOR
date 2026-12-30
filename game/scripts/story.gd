extends RefCounted
## Roteiro do primeiro dia: Adilson -> Tonhão -> Seu Osvaldo -> final no boteco (truco).
## Cada decisão grava flags em GS e aparece depois na perspectiva de outro protagonista.

const Equilibra := preload("res://scripts/minigames/equilibra.gd")
const Conserto := preload("res://scripts/minigames/conserto.gd")
const Atendimento := preload("res://scripts/minigames/atendimento.gd")
const Balcao := preload("res://scripts/minigames/balcao.gd")
const Demo := preload("res://scripts/demo.gd")
const Truco := preload("res://scripts/minigames/truco.gd")

var M   # main
const SemanaScript := preload("res://scripts/semana/semana.gd")
var semana   # A semana no bairro (depois do primeiro dia)

const K := 1.5
static func R(x: float, y: float) -> Vector2: return Vector2(x * K, y * K)

# =============================================================== OBJETIVOS
const BALCAO_PC := "Hora do balcão: clique no isopor ou na pinga, arraste o mouse pra baixo pra virar a garrafa e solte na linha verde. Depois arraste o copo até o freguês que pediu."      # gravação própria (narrador/pc_balcao)

func chapter_title() -> String:
	var s := GS.step
	if s == "semana": return "A Semana no Bairro"
	if s.begins_with("dj_"): return String(Demo.TITULOS.get(s, "Demo"))
	if s.begins_with("gd_"): return "Um dia na pele do Genivaldo"
	if s == "fim_semana": return "Fim da semana"
	if s.begins_with("a1"): return "Capítulo 1 — Adilson: Seis meses sem carro"
	if s.begins_with("t"): return "Capítulo 2 — Tonhão: Tá pronto, só falta montar"
	if s.begins_with("o"): return "Capítulo 3 — Seu Osvaldo: Fiado só amanhã"
	if s.begins_with("f"): return "Final — Truco no Bar do Osvaldo"
	return "Modo livre — o bairro continua"

func objective_place() -> String:
	return semana.objective_place() if semana and semana.has_method("objective_place") else ""

## Em que mapa está o alvo do primeiro dia (a seta aponta a porta certa quando ele está em outro lugar).
func marker_map() -> String:
	match GS.step:
		"a1_bico", "a1_pagar", "t4_bobina": return "bar"
		"a1_cobrar", "t3_conserto": return "oficina"
		"a1_crates": return "rua"
		"t2_chave": return ("rua" if GS.has("Pão com mortadela", "tonhao") else "oficina") if GS.f("dog_key") and GS.f("searched", 0) >= 3 else ""
	return ""

## Quem a seta do primeiro dia aponta em cada passo (só onde o alvo é uma pessoa no mapa).
func marker_target() -> String:
	match GS.step:
		"a1_mala": return "mala"
		"a1_cueca": return "fiado"
		"a1_crates": return "picape"
		"a1_intro": return "nelsinho"
		"a1_bico", "a1_pagar", "t4_bobina": return "osvaldo"
		"a1_cobrar", "o2_tonhao": return "tonhao"
		"t1_beto": return "beto"
		"t2_chave": return ("fiado" if GS.has("Pão com mortadela", "tonhao") else "bancada") if GS.f("dog_key") and GS.f("searched", 0) >= 3 else ""
		"t3_conserto": return "delrey"
		"o3_cobrar": return "nelsinho" if GS.f("geni_cobrado", false) else "genivaldo"
		"f1_truco": return "firmino"
	return ""

func objective() -> String:
	if GS.step == "semana": return semana.objective()
	if GS.step == "fim_semana": return "Fim da semana! Jogue de novo para outro final."
	match GS.step:
		"a1_mala": return "Pegue sua mala antes que o cachorro volte."
		"a1_cueca": return "Pegue sua cueca da sorte de volta!"
		"a1_intro": return "Fale com o Nelsinho perto do ponto de ônibus."
		"a1_bico": return "Arrume um bico: fale com Seu Osvaldo dentro do bar."
		"a1_crates": return "Leve a cerveja da picape pro bar."
		"a1_pagar": return "Receba do Seu Osvaldo no balcão."
		"a1_cobrar": return "Cobre o Tonhão na Oficina Deus Dará."
		"t1_beto": return "Atenda o Beto do Rolo."
		"t2_chave":
			if GS.f("dog_key") and GS.f("searched", 0) >= 3 and not GS.has("Pão com mortadela", "tonhao"): return "O Fiado só larga a chave por comida. Olhe na bancada."
			if GS.f("dog_key") and GS.f("searched", 0) >= 3: return "O Fiado está com a chave 13! Ache o cachorro na rua."
			return "Ache a chave 13 na oficina (%d lugares revirados)." % GS.f("searched", 0)
		"t3_conserto": return "Abra o distribuidor do Del Rey."
		"t4_bobina": return "Busque a bobina no Bar do Osvaldo."
		"o1_atender": return "Atenda os fregueses no balcão."
		"o2_tonhao": return "Resolva a conta do Tonhão (ele quer a bobina)."
		"o3_cobrar": return "Cobre os caloteiros: Genivaldo e Nelsinho (%d/2)." % GS.f("cobrados", 0)
		"f1_truco": return "Encare o Seu Firmino no truco."
		"livre":
			if GS.f("delrey_ok"): return "Modo livre: dirija o Del Rey, jogue truco de novo ou converse."
			return "Modo livre: explore, converse, jogue truco com o Firmino."
	return ""

# =============================================================== MUNDO
func layout(map: String) -> Array:
	if GS.step == "semana" or GS.step == "fim_semana": return semana.layout(map)
	var s := GS.step
	var L := []
	var act1 := s.begins_with("a1")
	var act2 := s.begins_with("t")
	var act3 := s.begins_with("o")
	var fin := s.begins_with("f") or s == "livre" or s.begins_with("dj_") or s.begins_with("gd_")
	if map == "rua":
		if act1 and not GS.f("bike"):
			L.append({"pid": "nelsinho", "pos": Vector2(330, 576), "face": "w"})
		if act1:
			L.append({"pid": "genivaldo", "pos": Vector2(720, 374), "face": "s"})
			L.append({"pid": "bira", "pos": Vector2(1180, 376), "face": "s"})
		if act1 or act2 or s == "livre":
			L.append({"pid": "gumercindo", "pos": Vector2(705, 662), "face": "e"})
		if act2 and GS.f("dog_key") and not GS.has("Chave 13", "tonhao"):
			L.append({"pid": "fiado", "pos": Vector2(1120, 378), "face": "w"})
		elif not act2:
			L.append({"pid": "fiado", "pos": Vector2(930, 604), "face": "s"})
		if s == "livre":
			L.append({"pid": "tonhao", "pos": Vector2(960, 380), "face": "s"})
			L.append({"pid": "nelsinho", "pos": Vector2(700, 376), "face": "s"})
			L.append({"pid": "bira", "pos": Vector2(1180, 376), "face": "s"})
			if GS.f("beto_levou"): L.append({"pid": "beto", "pos": Vector2(1300, 580), "face": "w"})
	elif map == "bar":
		if not (s == "livre" and false):
			L.append({"pid": "osvaldo", "pos": R(96, 92), "face": "s"})
		L.append({"pid": "firmino", "pos": R(156, 188), "face": "e"})
		if act3 or fin:
			L.append({"pid": "gumercindo", "pos": R(196, 160), "face": "s"})
			L.append({"pid": "genivaldo", "pos": R(166, 96), "face": "s"})
			L.append({"pid": "naldo", "pos": R(214, 122), "face": "w"})
			if not (s == "livre"): L.append({"pid": "nelsinho", "pos": R(132, 210), "face": "w"})
			if not s.begins_with("dj_"): L.append({"pid": "tonhao", "pos": R(58, 94), "face": "s"})
	elif map == "oficina":
		if act1:
			L.append({"pid": "tonhao", "pos": R(186, 118), "face": "w"})
			L.append({"pid": "fiado", "pos": R(70, 204), "face": "e"})
	# quem é o jogador não aparece como NPC
	var out := []
	for n in L:
		if n["pid"] != GS.current:
			out.append(n)
	return out

func decorate(map: String, ys: Node2D) -> void:
	var s := GS.step
	if map == "rua" and s == "a1_mala": Abre.mala.call_deferred(M)
	if map == "rua" and s == "semana" and GS.current == "adilson":
		for sp in semana.extra_spots(map):
			if String(sp["id"]).begins_with("lata_"):
				var lt := Maps.prop(ys, "latinha", sp["pos"] + Vector2(0, 6), K)
				lt.name = sp["id"]
	if map == "rua":
		if s.begins_with("a1") and GS.f("crates", 0) < 3:
			Maps.prop(ys, "picape_bebidas", Vector2(430, 462), 1.15)
			Maps.wall(M.map_data["node"], Rect2(318, 418, 226, 44))
		if s.begins_with("t") and not GS.f("beto_levou"):
			Maps.prop(ys, "picape_beto", Vector2(1150, 470), 1.0)
			Maps.wall(M.map_data["node"], Rect2(1046, 432, 210, 38))
		if (s == "livre" or s == "semana" or s.begins_with("dj_")) and GS.f("delrey_ok") and not M.in_car and not GS.f("dr_guinchado"):
			Maps.prop(ys, "delrey", Vector2(1010, 470), K).texture = M.Venda.carro_tex()
			Maps.wall(M.map_data["node"], Rect2(908, 432, 206, 38)).name = "delrey_wall"
		if s.begins_with("a1") and not GS.f("bike"):
			Maps.prop(ys, "bicicleta", Vector2(372, 584), 1.1)
	elif map == "oficina":
		if not (s == "livre" or s.begins_with("f")) or not GS.f("delrey_ok"):
			Maps.prop(ys, "delrey_aberto", R(122, 176), K)
			Maps.wall(M.map_data["node"], Rect2(R(70, 132), R(104, 40)))
	elif map == "bar":
		if s.begins_with("a1") and GS.f("crates", 0) > 0:
			for i in GS.f("crates", 0):
				Maps.prop(ys, "engradado", R(60 + i * 12, 214), K)

func extra_spots(map: String) -> Array:
	var s := GS.step
	if map == "rua":
		var L := []
		if s == "a1_mala": L.append({"id": "mala", "pos": Abre.MALA + Vector2(0, -6)})
		if s == "a1_crates": L.append({"id": "picape", "pos": Vector2(430, 480)})
		if (s == "livre" or s == "semana") and GS.f("delrey_ok"):
			for c in M.map_data["ysort"].get_children():
				if c.name == "delrey" and not c.is_queued_for_deletion():
					L.append({"id": "delrey", "pos": c.position + Vector2(0, 16)})
		if s == "semana": L.append_array(semana.extra_spots(map))
		return L
	if map == "oficina":
		return [{"id": "delrey", "pos": R(150, 186)}]
	return []

func can_bike() -> bool:
	return GS.current == "adilson" and GS.has("Bicicleta emprestada")

func exit_blocked(from: String, to: String) -> String:
	var s := GS.step
	if s == "semana": return ""
	if s == "a1_mala": return "E a mala? O cachorro já marcou como dele."
	if s == "a1_cueca": return "Sem a cueca da sorte? Nem pensar."
	if s == "t1_beto": return "O Beto do Rolo tá te esperando!"
	if s.begins_with("o") and to == "rua": return "O bar não fecha sozinho, Osvaldo."
	if s == "f1_truco" and to == "rua": return "O Firmino tá te chamando pro truco."
	return ""

func label_for(id: String) -> String:
	if id == "lugar": return "Meu lugar" if Lugar.visto > 0 else ""
	var s := GS.step
	if s == "semana":
		var l: String = semana.label_for(id)
		if l != "?": return l
	if s == "a1_cueca": return ""   # correndo atrás do cachorro ninguém para pra conversar
	var me := GS.current
	match id:
		"nelsinho", "firmino", "gumercindo", "genivaldo", "bira", "naldo", "beto", "osvaldo", "tonhao", "adilson":
			return "Conversar"
		"fiado": return "Fiado"
		"mala": return "Sua mala"
		"picape": return "Carregar" if s == "a1_crates" else "Picape"
		"deposito": return "Engradados" if me == "osvaldo" else ""
		"balcao": return "Balcão" if (me == "osvaldo" and s == "o1_atender") else ""
		"radio": return "Rádio"
		"freezer": return "Freezer"
		"sinuca": return "Sinuca"
		"caderneta": return "Caderneta" if me == "osvaldo" else ""
		"bancada", "caixa", "pneus", "mesa", "estante":
			return "Procurar" if (me == "tonhao" and s == "t2_chave") else ""
		"delrey":
			if M.map_id == "rua": return "Dirigir"
			if me == "tonhao" and s == "t3_conserto": return "Consertar"
			return "Del Rey"
		"mercearia": return "Mercearia"
		"casa": return "Casa do Adilson"
		"cama": return "Deitar"
		"goteira": return "Goteira"
		"fogao": return "Fogão" if int(GS.f("casa_nivel", 0)) <= 3 else "Geladeira"
		"tv_casa": return "TV"
		"ponto": return "Ponto"
		"pastel": return "Pastel"
		"cotinha": return "Dona Cotinha"
		"coreto": return "Coreto"
	return ""

# =============================================================== INÍCIO
func start() -> void:
	GS.step = "a1_mala"
	await M.go_map("rua", "inicio", false)
	M.state = "busy"
	M.fader.color.a = 1.0
	await Abre.chegada(M)   # a cena vem antes do texto: ônibus, mala na cabeça, Fiado
	M.fader.color.a = 0.0
	if GS.f("ng_plus", false): await M.narrate(preload("res://scripts/semana/caramelo.gd").ABRE)
	else: await M.narrate("Fim da linha. Duas da tarde, um sol de rachar. O ônibus vai embora e deixa pra trás um homem, uma mala e uma chave de carro.")
	M.player.face("e")
	await M.say("adilson", "Seis meses. Seis meses que meu Del Rey tá na oficina do Tonhão. E eu aqui, de ônibus, divorciado e com doze e cinquenta no bolso.", "x01")
	Abre.mala(M)
	GS.save_game()
	M.state = "play"
	M.refresh_objective()
	GS.toast.emit("Ande com o dedo na esquerda. Perto das coisas, aperte o botão da direita.", "info")

func resume() -> void:
	var s := GS.step
	if s == "semana" or s == "fim_semana":
		await semana.resume()
		return
	if s.begins_with("dj_"): await Demo.retoma(self, M); return
	var map := "rua"; var spawn := "inicio"
	if s == "a1_cueca": spawn = "inicio"
	elif s.begins_with("t"): map = "oficina"; spawn = "porta"
	elif s.begins_with("o") or s.begins_with("f"): map = "bar"; spawn = "porta"
	elif s == "a1_cobrar": spawn = "oficina"
	await M.go_map(map, spawn, false)
	M.fader.color.a = 0
	M.state = "play"
	M.refresh_objective()
	if s == "a1_cueca": await Abre.corre(M)

func on_enter(map: String) -> void:
	var s := GS.step
	if map == "rua" and s == "a1_intro" and GS.f("cueca_nel"): Abre.cueca_no_chapeu(M)
	if map == "bar" and s == "t4_bobina":
		await _to_osvaldo()
	elif map == "bar" and s == "f0_chegada":
		pass

# =============================================================== INTERAÇÕES
func interact(id: String) -> void:
	if id == "lugar": await Lugar.olha(M); return
	var me := GS.current
	if GS.step == "semana":
		if await semana.interact(id): return
	match id:
		"nelsinho": await _nelsinho()
		"mala": await Abre.pega_mala(M)
		"osvaldo": await _osvaldo()
		"picape":
			if me == "adilson" and s_crates(): await _carrega()
			else: await M.say(me, "A picape da cerveja. O motorista sumiu. O Firmino diz que ele tá no bar. Ele diz que não.")
		"deposito":
			if me == "osvaldo":
				await M.say("osvaldo", "Estoque tá bom. Graças ao magrelo do Adilson, que carregou de graça... quase de graça.", "v19_07")
		"tonhao": await _tonhao()
		"beto": await _beto_talk()
		"firmino": await _firmino()
		"gumercindo": await _gumercindo()
		"genivaldo": await _genivaldo()
		"bira": await _bira()
		"naldo": await _naldo()
		"fiado": await _dog()
		"balcao": await _atender()
		"radio": await _radio()
		"freezer": await _freezer()
		"sinuca":
			await M.say(me, ["Sinuca agora não. O pano tá reservado pro Nelsinho perder dinheiro.", "O taco tá torto. Que nem a mesa. Que nem o bairro."][randi() % 2])
		"caderneta":
			M.state = "play"
			M.menus.open_pause()
			M.menus._show_page(M.menus._page_fiado)
		"bancada", "caixa", "pneus", "mesa", "estante": await _search(id)
		"delrey": await _delrey()
		"mercearia": await M.say(me, "A vendinha. O Seu Geraldo saiu pro almoço em oitenta e sete e nunca voltou. Quem toca é o cunhado, o Zizico. Hoje tá fechada: o Zizico foi procurar troco.")
		"casa": await M.say(me, "Minha casa. Por enquanto é lona e esperança. Quando a semana começar, o Vardeci começa a obra. Ele jurou." if me == "adilson" else "A casa do Adilson. Ou o projeto dela. Tem mais lona que parede.")
		"cama", "goteira", "fogao", "tv_casa": await _casa_dentro(id)
		"cotinha": await M.say("cotinha", "Psiu! Depois eu te conto uma coisa... agora tô de olho na rua.", "x03")
		"pastel": await M.say(me, "Pastel de carne, queijo e vento. O de vento é o mais vendido: é o mais barato.")
		"coreto": await M.say(me, "O coreto onde o Prefeito Zé Promessa discursa de quatro em quatro anos. Os pombos já decoraram o discurso.")
		"ponto": await M.say(me, "Próximo ônibus: \"daqui a pouco\". Segundo a placa, desde ontem.")

# --------------------------------------------------------------- ATO 1: ADILSON
func _nelsinho() -> void:
	var s := GS.step
	if s == "a1_mala":
		await M.say("nelsinho", "Ô, mermão! Tua mala tá aberta ali, rapá. O cachorro já tá voltando.")
		return
	if GS.current == "osvaldo" and s == "o3_cobrar" and not GS.f("cobrou_nel"):
		await M.say("osvaldo", "Nelsinho. Sessenta e dois reais. Tá na caderneta desde a Copa.", "v19_08")
		await M.say("nelsinho", "Qual foi, Osvaldo, meu camarada? Tô com um rolo bom aqui, ó...", "x04")
		var c0: int = await M.choose("osvaldo", "Cobrar o Nelsinho:", [
			{"t": "Rolo não. Dinheiro."},
			{"t": "Que rolo?"},
			{"t": "Duvido que tu não tem dinheiro no bolso.", "tag": "DUVIDO!"},
			{"t": "Virar o Nelsinho de cabeça pra baixo e sacudir", "tag": "METE O LOUCO"},
		])
		if c0 == 3:
			var sac: bool = randf() < 0.35 + 0.08 * GS.attr("osvaldo", "pulso")
			await Abre.sacode(M, "nelsinho", sac)
			if sac:
				Sfx.play("moedas", -2)
				await M.narrate("Caíram do Nelsinho: R$ 8,40 em moeda, um isqueiro, três bilhetes de rifa vencida e um dente que não era dele.")
				_cobrar("Nelsinho Caô", 8.4)
				await M.desfecho("Cofrinho de malandro", "O Nelsinho disse que foi assalto. O bar inteiro testemunhou a favor do Osvaldo. O dente ninguém reclamou.", {"pulso": 15, "moral": -3})
			else:
				Sfx.play("fracasso", -6)
				_cobrar("Nelsinho Caô", 0.0)
				await M.desfecho("Coluna do Osvaldo", "O Nelsinho pesa mais do que parece. E ainda cobrou cinco reais pela 'massagem'.", {"pulso": 4, "moral": -6})
		match c0:
			0:
				await M.say("nelsinho", "Vinte agora. O resto... quando o rolo render.")
				_cobrar("Nelsinho Caô", 20.0)
				await M.desfecho("Vinte é vinte", "O rolo do Nelsinho rende desde 2014. Você pegou vinte antes da próxima Copa. Vitória histórica.", {"negociacao": 10, "pulso": 5})
			1:
				await M.say("nelsinho", "Relógio original. Original do Paraguai, mas original. Vale a conta toda.")
				var c1: int = await M.choose("osvaldo", "Aceitar o relógio?", [{"t": "Aceito. Fica quite."}, {"t": "Nem a pau."}, {"t": "Quero o relógio, a corrente e o chapéu de garantia", "tag": "METE O LOUCO"}])
				if c1 == 2:
					c1 = 1 if await _louco_dia1("osvaldo", "pulso", "O Nelsinho tirou o relógio e a corrente. No chapéu ele travou: 'o chapéu não, Osvaldo, o chapéu é sagrado'. E abriu a carteira.", "O Nelsinho botou o relógio no teu pulso antes de você terminar a frase e saiu assobiando. O chapéu ele não tira nem pra dormir.") else 0
				if c1 == 0:
					GS.give("Relógio duvidoso", "osvaldo")
					GS.fiado["Nelsinho Caô"] = 0.0
					GS.add_xp(15, "cobrança em espécie", "osvaldo")
					GS.setf("cobrados", GS.f("cobrados", 0) + 1)
					GS.record("Aceitou um relógio duvidoso como pagamento do Nelsinho")
					await M.desfecho("Hora de quitar", "O relógio marca 17:85. Na rua, o Nelsinho já está vendendo outro igualzinho pro Bira.", {"negociacao": -10, "resenha": 10})
				else:
					await M.say("nelsinho", "Tá de sacanagem? Tá bom, tá bom: dez.", "f_sacanagem")
					_cobrar("Nelsinho Caô", 10.0)
					await M.desfecho("Nem a pau, nem o relógio", "Dez reais e a satisfação de recusar um Rolex de feira. A caderneta agradece.", {"pulso": 10})
			2:
				if randf() < 0.3 + 0.1 * GS.attr("osvaldo", "negociacao"):
					await M.say("nelsinho", "...Sessenta e dois. Exatos. Achei na rua. Juro.")
					_cobrar("Nelsinho Caô", 62.0)
					GS.achieve("CPF em recuperação")
					await M.desfecho("Milagre na calçada", "Sessenta e dois reais 'achados na rua'. O Osvaldo prefere não perguntar de qual rua.", {"negociacao": 20, "pulso": 10})
				else:
					await M.say("nelsinho", "Duvido, porra! Ó o bolso: vazio, rapaz. Tá de sacanagem?", "f_duvido")
					Sfx.play("fracasso", -6)
					_cobrar("Nelsinho Caô", 0.0)
					await M.desfecho("Bolso furado", "O bolso estava vazio mesmo. O furo do bolso também. O dinheiro, segundo ele, 'caiu pelo furo em 2019'.", {"negociacao": -5, "moral": -5})
		GS.setf("cobrou_nel")
		await _check_cobrancas()
		return
	if GS.current == "adilson" and s == "a1_intro":
		if GS.f("cueca_nel"):   # a cueca da sorte acabou de pousar no chapéu dele
			await M.say("nelsinho", "Ih, rapá... que isso no meu chapéu? Cueca. De coraçãozinho, ainda.")
			await M.say("adilson", "Ara, é minha sim... é a da sorte.")
			var nn = M.npc("nelsinho")
			var cc = nn.get_node_or_null("cueca_chapeu") if nn else null
			if cc: cc.queue_free(); Palco.joga(M, "cueca", nn.global_position + Vector2(0, -80), M.player.global_position + Vector2(0, -30), 40.0, 0.4, 28.0)
			await M.say("nelsinho", "Adilson?! Voltou pro bairro, mermão? Tá com cara de quem perdeu o divórcio, o ônibus e a cueca.")
		else:
			await M.say("nelsinho", "Qual foi, mermão? Adilson! Voltou pro bairro? Tá com cara de quem perdeu o divórcio E o ônibus.", "x05")
		await M.say("adilson", "Ai, meu Deus do céu... a mulher ficou com a casa, com a geladeira e até com o cachorro. Tô lascado. Preciso arrumar um bico e comer alguma coisa até sexta.", "lascado")
		await M.say("nelsinho", "Ó, sangue bom, tenho essa magrela aqui. É da minha sogra, a Dona Jurema.")
		await M.say("nelsinho", "Semana passada uns moleque levaram a Dona Jurema, de bolsa e tudo. Duas hora depois devolveram, rapá. E ainda me deram cinquenta conto pra eu não mandar ela de volta pra eles.")
		await M.say("nelsinho", "Te alugo a magrela. A bicicleta, não a sogra. Dez conto o dia, pagamento adiantado, que eu conheço a peça.")
		var c: int = await M.choose("adilson", "Dez reais por uma bicicleta de sogra. O que você faz?", [
			{"t": "Pagar os dez e agradecer."},
			{"t": "Essa bicicleta é roubada de quem?", "tag": "BOTA PILHA"},
			{"t": "Dar a volta no malandro", "tag": "MALANDRAGEM"},
			{"t": "Troco pela chave do Del Rey.", "tag": "METE O LOUCO"},
		])
		var din: float = float(GS.chars["adilson"]["money"])
		match c:
			0:
				GS.add_money(-minf(10.0, din), "adilson", "aluguel da magrela")
				Sfx.play("moedas", -6)
				await M.say("nelsinho", "Pagou de primeira? Ih, mané. Era cinco. Mas obrigado pela gorjeta, meu patrão.")
				GS.record("Pagou aluguel de bicicleta de sogra")
				await M.desfecho("Malandro é malandro, mané é mané", "Você pagou dez numa bicicleta que valia cinco, de uma sogra que nem sabe que alugaram a bicicleta dela. O Nelsinho comprou uma gelada com o seu dinheiro e brindou em sua homenagem.", {"moral": 6, "malandragem": -5, "labia": 3})
			1:
				await M.say("nelsinho", "Deixa de caô, rapaz! É da minha sogra. Que é pior que roubada. A velha é tão ruim que o diabo devolveu.", "f_cao")
				await M.say("nelsinho", "Mas pra aprender a respeitar, vai com o pneu meio murcho. Calibra quando tiver dinheiro.")
				GS.setf("pneu_murcho")
				GS.record("Botou pilha no Nelsinho (bike veio de pneu murcho)")
				GS.achieve("Ganhou do carioca no caô")
				await M.desfecho("Pneu murcho, ego cheio", "Você ganhou a discussão e perdeu a calibragem. A bike agora anda igual fila de banco em dia de pagamento.", {"coragem": 15, "malandragem": 10, "moral": -5})
			2:
				await M.say("adilson", "Ara, que engraçado... a Dona Jurema tava agora mesmo na praça perguntando quem foi que pegou a bicicleta dela.")
				var ok := randf() < 0.55 + 0.06 * GS.attr("adilson", "malandragem")
				if ok:
					Sfx.play("meme_scratch", -6)
					await M.say("nelsinho", "Fala baixo, pelo amor de Deus! Leva a magrela, leva de graça, e toma cinco conto pra tu esquecer meu nome.")
					GS.add_money(5, "adilson", "silêncio do Nelsinho")
					Sfx.play("meme_apito", -4)
					if M.auto: await M.narrate("Era a Dona Jurema. De verdade.")
					await Abre.jurema_corre(M)
					GS.setf("deu_volta_nelsinho")
					GS.achieve("Deu a volta no malandro")
					GS.record("Deu a volta no Nelsinho com a sogra dele")
					await M.desfecho("Malandro deu a volta no malandro", "Você inventou a Dona Jurema e a Dona Jurema apareceu. Malandro é malandro, mané é mané, e hoje o mané foi ele.", {"malandragem": 20, "labia": 10, "moral": 3})
				else:
					Sfx.play("meme_trombone", -6)
					await M.say("nelsinho", "A Dona Jurema tá em Caxias benzendo time de várzea desde ontem, rapá. Tu é mané até mentindo. Agora é quinze.")
					GS.add_money(-minf(15.0, din), "adilson", "multa de mentira ruim")
					GS.record("Tentou enganar o Nelsinho e pagou quinze")
					await M.desfecho("Mentiu pro mestre", "Você tentou dar a volta no Nelsinho e deu a volta no próprio bolso. Ele ainda contou pra calçada inteira. Agora a calçada te chama de Jurema.", {"malandragem": 5, "moral": -4})
			3:
				await M.say("nelsinho", "Tu tá doido? Tua chave abre um carro que nem anda! Vou pendurar no retrovisor da bike, isso sim.")
				await M.say("nelsinho", "Pega a magrela e some, vai. Antes que eu me arrependa.")
				GS.setf("ofereceu_chave")
				GS.record("Ofereceu a chave do Del Rey em troca da bike")
				await M.desfecho("Chave de enfeite", "A chave do Del Rey virou chaveiro de bicicleta. O Nelsinho jura que devolve. O Nelsinho jura muita coisa.", {"coragem": 20, "malandragem": -5})
		GS.setf("bike")
		GS.give("Bicicleta emprestada")
		M.remove_npc("nelsinho")
		for c2 in M.map_data["ysort"].get_children():
			if c2.name == "bicicleta": c2.queue_free()
		M.set_bike(true)
		GS.step = "a1_bico"
		await M.say("adilson", "Preciso de dinheiro. O Seu Osvaldo sempre tem um servicinho... ou uma bronca.", "v19_15")
		GS.toast.emit("Botão BIKE: sobe e desce da magrela", "info")
	else:
		# falas de calçada ligadas à história: quem fala e em que pé está a semana
		var ln: Array = []
		match GS.current:
			"adilson":
				ln = [["Qual é, meu irmão? Tá de bobeira, de volta na cidade e a mulher largou de tu. Bem-vindo ao clube, rapá. A mensalidade é uma gelada.", "clube"],
					["Duvido, porra! Duvido que o Tonhão te entrega esse carro esse ano!", "duvido"]]
				if GS.f("bike"): ln.append(["Ó, cuida da minha magrela, hein. Se voltar com pneu furado, quem fura é tu.", "magrela"])
				if GS.f("bike"): ln.append(["Se a Dona Jurema perguntar, tu achou a magrela na rua, valeu? Na rua. Do lado da casa dela.", ""])
				ln.append(["Papo reto, Adilson: a Dona Jurema é tão braba que o cachorro dela pediu pra dormir na rua.", ""])
				ln.append(["Dei uma passagem só de ida pra minha sogra. Ela trocou por duas de volta, rapá.", ""])
				if GS.f("deu_volta_nelsinho"): ln.append(["Tu me pegou com a Jurema, mermão. Mas eu não esqueço. Malandro tem memória de elefante e paciência de sogra.", ""])
			"tonhao":
				ln = [["Fala, Tonhão! E o Del Rey do Adilson, sai quando? No dia de São Nunca, né, rapá?", "tonhao"]]
			_:
				ln = [["Tá de sacanagem? Me cobra na sexta. Que sexta, eu não sei.", "sacanagem"]]
		var pk: Array = ln[randi() % ln.size()]
		await M.say("nelsinho", pk[0], pk[1])

func _osvaldo() -> void:
	var s := GS.step
	if GS.current == "adilson" and s == "a1_bico":
		if GS.f("cueca_nel"): await M.say("osvaldo", "Olha o da cueca! A Cotinha já me contou. Se veio pedir fiado, já aviso: fiado só amanhã.")
		else: await M.say("osvaldo", "Olha quem voltou. Se veio pedir fiado, já aviso: fiado só amanhã.", "x07")
		await M.say("osvaldo", "Trabalho? Tem uma picape de bebida aí na frente e o motorista sumiu. Três engradados pro meu depósito e eu te acerto.", "v19_09")
		var c: int = await M.choose("adilson", "Responder:", [
			{"t": "Fechado. Cadê os engradados?"},
			{"t": "Duvido que o senhor paga adiantado.", "tag": "DUVIDO!"},
			{"t": "Eu levo os três de uma vez. No ombro. Assobiando.", "tag": "METE O LOUCO"},
		])
		GS.setf("tres_de_uma", c == 2)   # meteu o louco: uma viagem só, com os três na cabeça
		if c == 1:
			if _check_labia():
				await M.say("osvaldo", "...Tá. Dez agora. O resto quando terminar. E não conta pra ninguém que eu fiz isso.", "v19_10")
				GS.add_money(10, "adilson", "adiantado")
				GS.setf("adiantado")
				GS.record("DUVIDO! funcionou: Osvaldo pagou adiantado")
				await M.desfecho("Milagre no balcão", "Pela primeira vez em 22 anos o Osvaldo pagou ANTES do serviço. O bairro vai comentar até o Natal.", {"labia": 20, "coragem": 5})
			else:
				await M.say("osvaldo", "Duvida, duvida... e carrega de graça se continuar duvidando. Vai!", "v19_11")
				Sfx.play("fracasso", -6)
				GS.record("DUVIDO! falhou com o Osvaldo")
				await M.desfecho("Duvidou e dançou", "O Osvaldo te olhou do jeito que olha pra quem pede fiado numa segunda-feira de manhã.", {"labia": 5, "moral": -5})
		GS.step = "a1_crates"
		GS.setf("crates", 0)
		await M.go_map("rua", "bar")
		M.refresh_objective()
	elif GS.current == "adilson" and s == "a1_crates":
		await M.say("osvaldo", "Os engradados não vão andar sozinhos. A picape tá aí na frente.", "v19_12")
	elif GS.current == "adilson" and s == "a1_pagar":
		await _pay_adilson()
	elif GS.current == "adilson" and s.begins_with("a1"):
		await M.say("osvaldo", "Vai lá cobrar o Tonhão, que ele me deve também. Aproveita e cobra a minha.", "v19_13")
	elif GS.current == "adilson":
		await _osvaldo_final_talk()
	elif GS.current == "tonhao":
		await M.say("osvaldo", "Tonhão, se veio pela bobina, já sabe o preço.", "v19_14")

func s_crates() -> bool: return GS.step == "a1_crates"

## O carregamento virou minigame (equilibra.gd): garrafa inteira vale gorjeta, garrafa quebrada sai do pagamento.
func _carrega() -> void:
	var tres: bool = GS.f("tres_de_uma", false)
	var r: Dictionary = await M.run_minigame(Equilibra.new([3] if tres else [1, 2, 3]))
	Sfx.music("rua")
	var pct: float = float(r["pct"]); var faltou: int = int(r["total"]) - int(r["score"])
	GS.add_xp(45, "engradados no bar")
	GS.setf("crates", 3)
	GS.step = "a1_pagar"
	GS.setf("garrafas_pct", pct)
	GS.record("Levou a cerveja pro bar (%d garrafas pelo caminho)" % faltou)
	if tres and pct >= 0.5:
		await M.desfecho("Hércules de chinelo", "Três engradados na cabeça, de uma vez, assobiando. A rua inteira parou pra ver. Três apostaram que ia cair. Um era o Osvaldo.", {"coragem": 20, "moral": 6})
	elif tres:
		await M.desfecho("Coluna de cristal", "O Osvaldo te desdobrou com o cabo do rodo e contou os cacos em voz alta. Ele parou no quarenta. Só tinha dezoito garrafas.", {"coragem": 8, "moral": -5})
	elif pct >= 0.85:
		await M.desfecho("Garçom de circo", "%s O Genivaldo aplaudiu de pé. E fazia tempo que ninguém via ele de pé." % ("Nenhuma garrafa quebrada." if faltou == 0 else "Quase nada quebrou."), {"coragem": 8, "moral": 6})
	elif pct >= 0.5:
		await M.desfecho("Chegou. Quase tudo.", "Umas garrafas ficaram pelo caminho. O Genivaldo jura que não viu nada. Ele jurou soluçando.", {"coragem": 6, "moral": 2})
	else:
		await M.desfecho("Calçada premiada", "Você entregou uns engradados e uma calçada nova, toda de caco. O Fiado passou o resto da tarde andando de lado.", {"coragem": 4, "moral": -4})
	await M.go_map("bar", "porta")
	M.state = "busy"
	M.player.global_position = R(96, 128); M.player.face("n")
	await _pay_adilson()

## METE O LOUCO do primeiro dia: teste de sorte + atributo, uma linha de narração. Devolve true se deu certo.
func _louco_dia1(pid: String, attr: String, ok_txt: String, no_txt: String) -> bool:
	var ok := randf() < 0.38 + 0.08 * GS.attr(pid, attr)
	Sfx.play("ooh" if ok else "fracasso", -5)
	await M.narrate(ok_txt if ok else no_txt)
	GS.mexe({attr: 10 if ok else 3, "moral": 3 if ok else -4}, "meteu o louco", pid)
	GS.record("Meteu o louco e %s" % ("deu certo" if ok else "deu ruim"))
	return ok

func _pay_adilson() -> void:
	var gp: float = float(GS.f("garrafas_pct", 0.7))
	if gp >= 0.85: await M.say("osvaldo", "Chegou tudo inteiro? Vou contar de novo. Eu não confio em milagre.")
	elif gp < 0.5: await M.say("osvaldo", "Isso aqui era cerveja. Agora é caco molhado. Vou descontar até o cheiro.")
	await M.say("osvaldo", "Serviço feito. Ó: ou te dou trinta conto agora, ou quarenta de crédito aqui no bar. Escolhe.", "v19_15")
	var c: int = await M.choose("adilson", "Pagamento:", [
		{"t": "Trinta no bolso."},
		{"t": "Quarenta de crédito no bar."},
		{"t": "Cinquenta, ou conto pro Firmino que o senhor bota água na pinga.", "tag": "BOTA PILHA"},
		{"t": "Quero os trinta, o crédito e a chave do freezer", "tag": "METE O LOUCO"},
	])
	if c == 3:
		if await _louco_dia1("adilson", "coragem", "O Osvaldo riu tanto que engasgou. Quando voltou a respirar, botou cinco reais a mais na tua mão: 'pela piada, magrelo'.", "O Osvaldo te entregou o crédito na caderneta. E um rodo. 'A chave do freezer é esse rodo. Passa no chão que ele abre.'"):
			GS.add_money(5, "adilson", "pela piada")
			c = 0
		else:
			c = 1
	var base := 20.0 if GS.f("adiantado") else 30.0
	# gorjeta e desconto são um lançamento à parte: valem pra qualquer escolha e não mexem no valor falado
	if gp >= 0.85: GS.add_money(5.0, "adilson", "gorjeta das garrafas")
	elif gp < 0.5: GS.add_money(-minf(5.0, float(GS.chars["adilson"]["money"])), "adilson", "desconto dos cacos")
	match c:
		0:
			GS.add_money(base, "adilson", "pelos engradados")
			GS.record("Pegou o pagamento em dinheiro")
			await M.desfecho("Dinheiro na mão", "Dá pra comer até sexta. Se for só pão. E se sexta chegar rápido.", {"malandragem": 5, "moral": 5})
		1:
			GS.setf("credito_bar", 40)
			await M.say("osvaldo", "Anotado. Na caderneta boa, a de crédito. É a mais fininha.", "v19_16")
			GS.record("Pegou R$ 40 de crédito no bar")
			await M.desfecho("Saldo positivo", "Você é o primeiro freguês com crédito na história do bar. Seu Osvaldo pensou em emoldurar a página.", {"malandragem": 10, "moral": 10})
		2:
			# ele cai ou não conforme a entrega: garrafa inteira dá moral, caco tira (25/12, dúvida do André: antes era só sorte e lábia)
			if gp >= 0.85: await M.narrate("O Osvaldo olhou pros engradados, tudo inteiro. Depois olhou pra garrafa de pinga. Depois pro Firmino. Começou a suar.")
			elif gp < 0.5: await M.narrate("O Osvaldo olhou pro chão, cheio de caco. Depois olhou pra você. Quem quebra a cerveja não ameaça a pinga.")
			else: await M.narrate("O Osvaldo olhou pro Firmino. O Firmino olhou pro copo. O copo não quis se envolver.")
			if _check_labia(0.2 if gp >= 0.85 else (-0.2 if gp < 0.5 else 0.0), " + garrafas inteiras" if gp >= 0.85 else (" - cacos" if gp < 0.5 else "")):
				await M.say("osvaldo", "Fala baixo, desgraça! Toma cinquenta e cala essa boca.", "x08")
				GS.add_money(base + 20, "adilson", "chantagem de leve")
				GS.setf("osvaldo_bravo")
				GS.record("Arrancou mais dinheiro do Osvaldo na pilha (ele ficou bravo)")
				await M.desfecho("A verdade sobre a pinga", "O Osvaldo pagou cinquenta e passou o resto da tarde olhando a garrafa de pinga com culpa.", {"coragem": 15, "malandragem": 15, "moral": -10})
			else:
				await M.say("osvaldo", "Conta! Conta pra quem quiser! Vinte e cinco e some da minha frente.", "x09")
				await M.say("firmino", "Uai, eu já sabia da água, Osvaldo. Bebo assim mesmo, que é mais saudável, sô.", "x16")
				GS.add_money(base - 5, "adilson", "e ainda perdeu cinco")
				GS.record("Tentou chantagear o Osvaldo e perdeu R$ 5")
				await M.desfecho("Chantagem com prazo vencido", "O bairro inteiro já sabia da água na pinga. Você perdeu cinco reais e a moral.", {"coragem": 5, "labia": -5, "moral": -10})
	GS.add_xp(20, "bico no boteco")
	GS.advance_time(45)
	GS.step = "a1_cobrar"
	await M.say("osvaldo", "E vai lá cobrar o Tonhão, que ele me deve oitenta e cinco. Se ele te der o carro, me traz o dinheiro.", "v19_17")
	GS.save_game()

func _tonhao() -> void:
	var s := GS.step
	if GS.current == "adilson" and s == "a1_cobrar":
		await _cobrar_tonhao()
	elif GS.current == "adilson" and s.begins_with("a1"):
		await M.say("tonhao", "Adilson! Depois a gente conversa, tô no meio de uma cirurgia aqui.", "x21")
	elif GS.current == "osvaldo":
		await _tonhao_bobina()
	elif GS.current == "adilson":
		await M.say("tonhao", "Hoje eu ganhei o dia. Sem dinheiro, mas ganhei.", "x22")

func _cobrar_tonhao() -> void:
	await M.say("tonhao", "Ô, Adilson! Rapaz... tá mais magro. Tá comendo?", "v19_05")
	await M.say("adilson", "Tonhão. Seis meses. Cadê meu carro, porra?", "carro")
	await M.say("tonhao", "Tá pronto, meu rei. Só falta montar.", "pronto")
	await M.say("adilson", "E por que ele tá exatamente no mesmo lugar?", "v19_17")
	await M.say("tonhao", "Porque eu mexi por dentro, animal!", "pordentro")
	var c: int = await M.choose("adilson", "Como cobrar?", [
		{"t": "Na boa, Tonhão: me dá um prazo de verdade."},
		{"t": "Duvido que tu mexeu nesse carro. Abre o capô.", "tag": "DUVIDO!"},
		{"t": "Entrar no Del Rey e tentar ligar na marra.", "tag": "METE O LOUCO"},
	])
	match c:
		0:
			await M.say("tonhao", "Semana que vem. Sem falta, meu rei.", "semana")
			await M.say("adilson", "Tu disse isso no carnaval.", "v19_18")
			await M.say("tonhao", "E não falhei! Ainda não chegou a semana que vem.", "v19_06")
			GS.setf("cobranca", "educado")
			GS.record("Cobrou o Tonhão com educação")
			await M.desfecho("Prazo de mecânico", "Você aprendeu que 'semana que vem' é uma unidade de tempo que só existe dentro de oficina.", {"moral": 8, "labia": 5})
		1:
			if _check_labia():
				await M.say("tonhao", "Tá bom, tá bom! Fala baixo! ...Falta a bobina. Hoje eu resolvo. HOJE.", "v19_07")
				await M.say("adilson", "Hoje. Ouvi. O bairro ouviu. O Fiado ouviu.", "v19_19")
				GS.setf("prazo_hoje")
				GS.setf("cobranca", "duvido_ok")
				GS.record("DUVIDO! fez o Tonhão prometer o carro pra hoje")
				await M.desfecho("Capô aberto, jogo aberto", "O Tonhão abriu o capô e a boca: falta a bobina. Promessa pra HOJE, com o Fiado de testemunha.", {"labia": 25, "coragem": 10})
			else:
				await M.say("tonhao", "Abro nada. Capô fechado é segredo profissional. Que nem receita de vó.", "v19_08")
				Sfx.play("fracasso", -6)
				GS.setf("cobranca", "duvido_falhou")
				GS.record("DUVIDO! não colou com o Tonhão")
				await M.desfecho("Segredo profissional", "Você perdeu o DUVIDO! mas ganhou uma comparação com receita de vó. Já é alguma coisa.", {"labia": 5, "moral": -5})
		2:
			await M.say("adilson", "Agora vai!", "agoravai")
			M.state = "busy"
			Sfx.play("motor_falha")
			M.shake(6, 0.8)
			if M.auto: await M.narrate("O Del Rey tosse, engasga e solta um BUM pelo escapamento. O Fiado, que dormia debaixo do carro, sai correndo com alguma coisa brilhando na boca.")
			await Abre.bum(M)
			await M.say("tonhao", "Tá vendo, meu rei? Pegou fogo. Quer dizer que a faísca tá boa.")
			await M.say("tonhao", "MINHA CHAVE TREZE! Volta aqui, caramelo do capeta!", "x23")
			GS.setf("dog_key")
			GS.setf("cobranca", "louco")
			GS.achieve("Agora vai!")
			GS.record("Tentou ligar o Del Rey na marra (o Fiado fugiu com a chave 13)")
			await M.desfecho("BUM!", "Metade do bairro achou que era fogos. A outra metade se abaixou. E o Fiado fugiu com a chave 13 na boca.", {"coragem": 30, "malandragem": 5, "moral": -10})
	await M.say("adilson", "Eu volto mais tarde. E volto com testemunha.", "v19_20")
	GS.advance_time(30)
	if GS.demo_jogo:      # na demo a história segue pelos melhores momentos
		GS.add_xp(20, "fim do capítulo", "adilson")
		await Demo.segue(self, M)
		return
	GS.step = "t1_beto"
	GS.add_xp(20, "fim do capítulo", "adilson")
	await M.switch_to("tonhao", "oficina", "porta", "Adilson saiu bufando. Agora o problema é seu. E tem cliente chegando.")
	M.player.global_position = R(186, 130)
	M.player.face("s")
	await _beto_chega()

# --------------------------------------------------------------- ATO 2: TONHÃO
var _desconf := 0
var _cats_used := []
var _repetiu := 0

const DESCULPAS := [
	["peca", "A peça tá vindo de São Paulo."],
	["peca", "O fornecedor mandou a peça errada, acredita?"],
	["eletrica", "Deu um problema na parte elétrica."],
	["eletrica", "Rato comeu o chicote todinho."],
	["ajudante", "Meu ajudante sumiu com a ferramenta."],
	["familia", "Tive que buscar os moleque na escola. Os cinco."],
	["santo", "Hoje é dia de São Cristóvão. Não se mexe em carro."],
	["clima", "Com essa umidade o carburador não pega regulagem."],
]

func _beto_chega() -> void:
	M.state = "busy"
	var beto = M.add_npc("beto", R(128, 236), "n")
	await beto.walk_to(R(128, 176), 70)
	beto.face("e")
	M.player.face_to(beto.global_position)
	await M.say("beto", "Ô, Tonhão! Cadê minha caminhonete? Tá lá fora há três dias afogando que nem pato!", "f_caminhonete")
	_desconf = 20 if not GS.f("dog_key") else 35
	if GS.f("dog_key"):
		await M.say("beto", "E que BUM foi aquele agora há pouco? Tu tá consertando carro ou fazendo bomba?")
	_cats_used = []; _repetiu = 0
	var medo: Desconfia = Desconfia.abre(M, "DESCONFIÔMETRO DO BETO", _desconf)
	var pool := DESCULPAS.duplicate()
	pool.shuffle()
	var marra := GS.attr("tonhao", "marra")
	for round_i in 3:
		var opts := []
		var picks := []
		for k in 2:
			picks.append(pool.pop_back())
		# armadilha: a partir da 2ª rodada, uma das desculpas é de um tipo que você já usou
		if round_i >= 1:
			for p2 in pool:
				if _cats_used.has(p2[0]):
					picks[randi() % 2] = p2
					pool.erase(p2)
					break
		for p in picks:
			opts.append({"t": "\"%s\"" % p[1]})
		opts.append({"t": "Beto, esqueci. Me dá vinte minutos que eu faço agora.", "tag": "HONESTO"})
		if round_i == 0:
			opts.append({"t": "Leva assim mesmo, te dou 50% de desconto.", "tag": "METE O LOUCO"})
		var c: int = await M.choose("tonhao", ["E aí? Qual vai ser a desculpa?", "Ele não engoliu. Manda outra.", "Última. Capricha."][round_i], opts)
		if c >= 2 and medo: medo.queue_free(); medo = null
		if c == 2:
			await _beto_honesto()
			return
		if c == 3:
			await M.say("beto", "Cinquenta por cento? ...Fechado! Ô, beleza!", "x24")
			await M.say("beto", "Bem legal, fii.", "bemlegal")
			await M.say("tonhao", "(Ele levou. Afogando. Mas levou.)")
			await _beto_capinha(beto)
			await beto.walk_to(R(128, 250), 90)
			M.remove_npc("beto")
			GS.setf("beto_levou")
			GS.achieve("Garantia até a esquina")
			GS.record("Mandou o Beto levar a caminhonete do jeito que estava")
			await M.desfecho("Garantia até a esquina", "A caminhonete morreu na esquina, na frente da igreja, no meio da procissão. O padre benzeu o motor. Não pegou.", {"marra": 15, "honestidade": -15, "moral": -10})
			await _depois_beto()
			return
		var cat: String = picks[c][0]
		if _cats_used.has(cat): _repetiu += 1
		var inc := 45 if _cats_used.has(cat) else randi_range(16, 26)
		inc = maxi(6, inc - marra * 2)
		_desconf += inc
		_cats_used.append(cat)
		if medo:   # a barra sobe na cara do jogador e o Beto chega mais perto
			medo.vai(_desconf)
			Sfx.play("ooh" if inc >= 30 else "xp", -8)
			if inc >= 30: await Palco.treme(beto, 0.5, 3.0)
			await beto.walk_to(beto.global_position + Vector2(5, -2), 40.0)
			beto.face("e")
			await M.wait(0.35)
			if _desconf >= 100: medo.queue_free(); medo = null
		if _desconf >= 100:
			await M.say("beto", "Cê tá doido, rapaz do céu?! Essa tu já falou! Vou levar no Juvenal, que pelo menos mente diferente!", "f_doido")
			Sfx.play("fracasso", -6)
			await _beto_capinha(beto)
			await beto.walk_to(R(128, 250), 110)
			M.remove_npc("beto")
			GS.setf("beto_perdido")
			GS.record("Perdeu o Beto de cliente por repetir desculpa")
			await M.desfecho("Desculpa reciclada", "O Beto foi pro Juvenal e contou pro bairro todo que o Tonhão tem três desculpas e repete as três.", {"labia": -10, "honestidade": -5, "moral": -15})
			await _depois_beto()
			return
		var reac := [
			"Hum... sei.", "E eu nasci ontem, né?", "Tá. E a caminhonete, quando?", "Engraçado que sempre acontece com MEU carro.",
		]
		await M.say("beto", reac[randi() % reac.size()] if inc < 30 else "Essa tu já usou semana passada, Tonhão.")
	if medo: medo.queue_free()
	await M.say("beto", "Amanhã eu volto. E volto com advogado. Que é meu cunhado, mas é advogado.")
	GS.setf("beto_desconfiado")
	GS.record("Enrolou o Beto três vezes (ele volta amanhã desconfiado)")
	await M.desfecho("Enrolação de mestre", "%s Um advogado amanhã. Mas hoje? Hoje o Tonhão é um artista." % ("Três desculpas, nenhuma repetida." if _repetiu == 0 else "Três desculpas, uma repetida, e ele levou assim mesmo."), {"labia": 25, "marra": 10, "honestidade": -15})
	await _beto_capinha(beto)
	await beto.walk_to(R(128, 250), 80)
	M.remove_npc("beto")
	await _depois_beto()

func _beto_honesto() -> void:
	await M.say("beto", "Esqueceu?! ...Pelo menos é sincero. Vai, faz. Tô olhando.")
	var r: Dictionary = await M.run_minigame(Conserto.new("Regular o carburador do Beto", 3, GS.attr("tonhao", "gambiarra")))
	if r["score"] >= 3:
		await M.say("beto", "Olha isso! Tá ronronando! Faz uma proposta... não, deixa, tá pago. Sessenta.", "f_proposta")
		await M.say("beto", "Ôrra, bem legal, fii.", "bemlegal2")
		GS.add_money(60, "tonhao", "serviço do Beto")
		GS.add_xp(30, "conserto honesto")
		await M.desfecho("Honestidade dá lucro (às vezes)", "O Beto saiu buzinando de alegria e prometeu indicar a oficina pros primos. São onze primos.", {"honestidade": 25, "gambiarra": 15, "moral": 15})
	else:
		await M.say("beto", "Tá roncando mais que o Osvaldo depois do almoço... mas anda. Trinta e cinco e olhe lá.")
		GS.add_money(35, "tonhao", "serviço meia-boca")
		GS.add_xp(15, "conserto meia-boca")
		await M.desfecho("Ronca mas anda", "A caminhonete agora ronca igual ao Osvaldo depois do almoço. Mas ninguém pode dizer que o Tonhão mentiu.", {"honestidade": 20, "gambiarra": 5, "moral": 5})
	GS.setf("beto_honesto")
	GS.record("Falou a verdade pro Beto e consertou na hora")
	var beto = M.npc("beto")
	if beto:
		await _beto_capinha(beto)
		await beto.walk_to(R(128, 250), 80)
	M.remove_npc("beto")
	await _depois_beto()

## Gancho da semana: o Beto já está de olho no bar (na terça ele cola o aviso das capinhas).
func _beto_capinha(beto) -> void:
	if beto == null: return
	await beto.walk_to(R(128, 214), 90)
	beto.face_to(M.player.global_position)
	await M.wait(0.3)
	await M.say("beto", "Ah! E aquele bar do Osvaldo, hein? Bonito ponto, véio. Dava uma bela loja de capinha.")
	await M.say("tonhao", "Capinha? De chuva?")
	await M.say("beto", "Isso. De chuva.")
	GS.setf("beto_capinha")

func _depois_beto() -> void:
	GS.advance_time(20)
	GS.step = "t2_chave"
	GS.setf("searched", 0)
	await M.say("tonhao", "Ô... cadê a porra da chave treze, véi?!", "chave")
	if GS.f("prazo_hoje"):
		await M.say("tonhao", "Prometi pra HOJE. Por que eu prometo as coisas? Por quê?", "v19_09")
	M.state = "play"
	M.refresh_objective()

func _beto_talk() -> void:
	var ib := randi() % 2
	await M.say("beto", ["Faz uma proposta!", "Cê tá doido, rapaz do céu?"][ib], ["proposta", "doido"][ib])

func _search(id: String) -> void:
	var done: Array = GS.f("searched_list", [])
	if done.has(id):
		await M.say("tonhao", "Já revirei aí. Só achei poeira e um boleto de 2009.", "v19_10")
		return
	done.append(id)
	GS.setf("searched_list", done)
	var n: int = GS.f("searched", 0) + 1
	GS.setf("searched", n)
	Sfx.play("chave", -6)
	await Abre.revira(M, id)
	match id:
		"bancada":
			await M.say("tonhao", "Bancada... alicate, três parafusos, um terço... e o pão com mortadela de ontem! Guardado.", "v19_11")
			GS.give("Pão com mortadela", "tonhao")
		"caixa": await M.say("tonhao", "Caixa vermelha: chave 10, chave 12, chave 14. A 13 é a única que some. Sempre.", "v19_12")
		"pneus": await M.say("tonhao", "Embaixo dos pneus mora uma família de baratas. A chave não.", "v19_13")
		"mesa": await M.say("tonhao", "Mesa: nota fiscal, nota promissória, nota de falecimento... credo. Chave nenhuma.", "v19_14")
		"estante": await M.say("tonhao", "Estante: óleo, estopa, um rádio sem pilha. A chave, nada.", "v19_15")
	if n >= 3:
		if GS.f("dog_key"):
			await M.say("tonhao", "...Peraí. O Fiado! Aquele caramelo saiu daqui com a chave na boca! Tá lá na rua, aposto.", "v19_16")
			M.refresh_objective()
		else:
			Sfx.play("chave")
			await M.say("tonhao", "TAVA NO BOLSO DO MACACÃO. Tava no bolso. Tá sempre no bolso. Por que eu nunca olho no bolso?", "v19_17")
			_got_key()
			await M.desfecho("O bolso, sempre o bolso", "Trinta anos de profissão e a chave 13 continua escondida no lugar mais óbvio do universo.", {"gambiarra": 5, "marra": -3})
	else:
		M.refresh_objective()

func _got_key() -> void:
	GS.give("Chave 13", "tonhao")
	GS.add_xp(40, "achou a chave 13", "tonhao")
	GS.step = "t3_conserto"
	M.refresh_objective()

func _dog() -> void:
	Sfx.play("latido", -4)
	if GS.current == "tonhao" and GS.step == "t2_chave" and GS.f("dog_key"):
		if GS.f("searched", 0) < 3:
			await M.say("tonhao", "Fiado, cê viu minha chave? Não? Tá, tá.", "v19_18")
			return
		if GS.has("Pão com mortadela", "tonhao"):
			var c: int = await M.choose("tonhao", "O Fiado rosna com a chave 13 na boca.", [
				{"t": "Trocar pelo pão com mortadela."},
				{"t": "Correr atrás dele.", "tag": "METE O LOUCO"},
			])
			if c == 1:
				await M.narrate("Tonhão corre. O Fiado corre mais. Tonhão senta no meio-fio, sem ar.")
				await M.say("tonhao", "Tá bom... tá bom... toma o pão, desgraça.", "v19_19")
				await M.desfecho("Perdeu pro caramelo", "O bairro inteiro viu um mecânico com trinta anos de profissão ser driblado por um vira-lata. O Bira narrou ao vivo.", {"marra": -10, "moral": -5, "labia": 5})
			else:
				await M.desfecho("Negócio justo", "Um pão com mortadela por uma chave 13. O Fiado é o melhor negociador do bairro e nem fala.", {"gambiarra": 5, "moral": 5})
			GS.take("Pão com mortadela", "tonhao")
			await M.narrate("O Fiado larga a chave, pega o pão e sai abanando o rabo. Negócio justo.")
			GS.achieve("Perdeu pro caramelo")
			_got_key()
			M.remove_npc("fiado")
		else:
			await M.say("tonhao", "Ele não larga. Quer alguma coisa em troca... comida. Será que tem comida na oficina?", "v19_20")
		return
	var me := GS.current
	await M.say(me, ["O Fiado abana o rabo e cheira seu bolso. Nada de comida.", "Fiado, o caramelo oficial do bairro. Ninguém é dono. Todo mundo deve pra ele."][randi() % 2])

func _delrey() -> void:
	var s := GS.step
	if M.map_id == "rua":
		await enter_car()
		return
	if GS.current == "tonhao" and s == "t3_conserto":
		var r: Dictionary = await M.run_minigame(Conserto.new("Abrir o distribuidor do Del Rey", 3, GS.attr("tonhao", "gambiarra")))
		GS.setf("conserto_bom", r["score"] >= 3)
		if r["score"] >= 3:
			GS.add_xp(30, "diagnóstico perfeito", "tonhao")
			await M.desfecho("Diagnóstico de doutor", ("Três parafusos, nenhum espanado." if int(r.get("tries", 3)) <= 3 else "Espanou uns parafusos no caminho.") + " O distribuidor abriu feito flor. O Del Rey quase agradeceu.", {"gambiarra": 25, "marra": 5}, "", "tonhao")
		else:
			GS.add_xp(15, "diagnóstico na raça", "tonhao")
			await M.desfecho("Na raça (e no dedo)", "Abriu na força bruta, com um dedo a menos de sensibilidade. Gambiarra é isso: funciona, mas dói.", {"gambiarra": 10, "marra": 5}, "", "tonhao")
			await M.say("tonhao", "Ai, meu dedo. Mas abriu.", "v19_21")
		await M.say("tonhao", "Pronto. Bobina queimada. Por isso não pega. Simples.", "v19_22")
		await M.say("tonhao", "E a bobina nova eu tenho! Tá... tá... no Osvaldo. Deixei de garantia da minha conta. Puta que pariu.", "v19_23")
		GS.step = "t4_bobina"
		GS.save_game()
		M.refresh_objective()
	elif GS.current == "adilson":
		await M.say("adilson", "Meu Del Rey... de capô aberto, que nem eu no divórcio.", "v19_21")
	else:
		await M.say(GS.current, "O Del Rey do Adilson. Patrimônio histórico da oficina.")

# --------------------------------------------------------------- ATO 3: OSVALDO
func _to_osvaldo() -> void:
	GS.advance_time(25)
	GS.step = "o1_atender"
	GS.add_xp(20, "fim do capítulo", "tonhao")
	await M.switch_to("osvaldo", "bar", "balcao", "Tonhão entrou no seu bar com cara de quem vai pedir. Mas antes, fregueses com sede.")
	M.player.global_position = R(96, 84)
	M.player.face("s")
	await M.say("osvaldo", "Cinco da tarde. Hora de faturar. E o freezer... tá fazendo um barulho esquisito.", "v19_18")
	await M.say("osvaldo", "Senta aí e espera, Tonhão. Primeiro quem paga.", "x10")
	M.state = "play"
	M.refresh_objective()

func _atender() -> void:
	await M.narrate(BALCAO_PC if Pc.on() else "Hora do balcão: toque no isopor ou na pinga, ARRASTE o dedo pra baixo pra virar a garrafa e solte na linha verde. Depois arraste o copo até o freguês que pediu.")
	var r: Dictionary = await M.run_minigame(Balcao.new(GS.attr("osvaldo", "paciencia"), 4, false, "", ["cerveja", "pinga"]))
	GS.add_money(r["money"], "osvaldo", "no caixa")
	GS.add_xp(8 * r["ok"], "atendimento %d/%d" % [r["ok"], r["total"]], "osvaldo")
	if r["ok"] == r["total"]:
		await M.desfecho("Balcão de ouro", "Quatro fregueses, quatro copos no ponto. Ninguém derramou nada. O Firmino ficou tão desconfiado que conferiu o copo contra a luz.", {"paciencia": 20, "resenha": 10, "moral": 5}, "", "osvaldo")
	elif r["ok"] >= 3:
		await M.desfecho("Serviço de boteco", "Um copo de espuma aqui, um deslize no colo do Genivaldo ali. Ninguém reclamou: quem bebe fiado não tem direito a reclamação.", {"paciencia": 10}, "", "osvaldo")
	else:
		await M.desfecho("Pediu cerveja, veio banho", "Cerveja no chão, pinga no balcão, copo no colo do freguês. O Genivaldo diz que foi a melhor tarde da vida dele.", {"paciencia": -5, "resenha": 10}, "", "osvaldo")
	if r["ok"] <= 2:
		await M.say("firmino", "Osvaldo, eu pedi uma gelada e veio um copo de espuma. Num tô reclamando não, sô. Só tô informando.")
	await M.say("genivaldo", "A cerveja tá morna, Osvaldo... morna igual meu casamento.", "x25")
	await M.say("osvaldo", "É o freezer. Depois eu vejo. ...Agora sim, Tonhão. Fala.", "v19_19")
	GS.step = "o2_tonhao"
	M.refresh_objective()

func _tonhao_bobina() -> void:
	var s := GS.step
	if s == "o1_atender":
		await M.say("tonhao", "Osvaldo, é rapidinho...", "v19_24")
		await M.say("osvaldo", "Rapidinho é o fiado que tu pega. Espera.", "v19_20")
		return
	if s != "o2_tonhao":
		await M.say("tonhao", ["Tô bebendo pra comemorar. Não sei o quê ainda.", "Semana que vem eu te pago. Sem falta."][randi() % 2])
		return
	var tm: float = GS.c("tonhao")["money"]
	await M.say("tonhao", "Osvaldo, meu irmão... preciso daquela bobina que deixei aqui. É pro Del Rey do Adilson.", "v19_25")
	await M.say("osvaldo", "A bobina da garantia? Da conta de oitenta e cinco reais? Essa bobina?", "v19_21")
	if GS.f("beto_honesto"):
		await M.say("tonhao", "Hoje eu trabalhei honesto, Osvaldo. Tenho %s." % GS.brl(tm))
	elif GS.f("beto_levou"):
		await M.say("tonhao", "O Beto levou a caminhonete afogando... não me pagou. Tenho %s." % GS.brl(tm))
	else:
		await M.say("tonhao", "Tô com %s. E uma promessa." % GS.brl(tm))
	var opts := [
		{"t": "Paga os 85 e leva.", "disabled": tm < 85.0},
		{"t": "Conserta meu freezer que eu abato 40 e solto a bobina."},
		{"t": "O carro é do Adilson. Joga na conta DELE!", "tag": "BOTA PILHA"},
		{"t": "Sem dinheiro, sem bobina."},
	]
	if tm < 85.0:
		opts[0]["t"] = "Paga os 85 e leva. (ele não tem)"
	opts.append({"t": "Leiloar a bobina ali mesmo, no balcão", "tag": "METE O LOUCO"})
	var c: int = await M.choose("osvaldo", "Decisão do Osvaldo:", opts)
	if c == 4:
		c = 1 if await _louco_dia1("osvaldo", "pulso", "Leilão aberto. O Genivaldo deu um lance de três reais e um abraço. O Tonhão, desesperado, cobriu: 'eu conserto teu freezer, Osvaldo!'. Vendido.", "Leilão aberto. Ninguém deu lance. O Firmino ofereceu uma carta de baralho. A bobina voltou pra gaveta e o Tonhão, pra oficina.") else 3
	match c:
		0:
			GS.add_money(-85, "tonhao")
			GS.add_money(85, "osvaldo", "conta do Tonhão quitada")
			GS.fiado["Tonhão"] = 0.0
			await M.say("tonhao", "Tó. Pode riscar meu nome dessa caderneta maldita.", "v19_26")
			await M.say("osvaldo", "Risco com caneta. Que lápis tu apaga.", "v19_22")
			GS.setf("bobina_livre")
			GS.record("Recebeu os R$ 85 do Tonhão e soltou a bobina")
			await M.desfecho("Página virada", "O nome do Tonhão foi riscado de caneta. Foi a primeira vez em oito meses. O Firmino aplaudiu de pé (demorou um pouco).", {"pulso": 20, "negociacao": 10})
		1:
			await M.say("tonhao", "Freezer? Isso é cinco minutos.", "v19_27")
			await M.fade_out()
			Sfx.play("chave")
			await M.wait(0.8)
			Sfx.play("soco_mesa")
			await M.fade_in()
			await M.say("tonhao", "Pronto. Era o termostato. E um ninho de lagartixa. Removi a família com respeito.", "v19_28")
			GS.fiado["Tonhão"] = 45.0
			GS.setf("bobina_livre")
			GS.setf("freezer_ok")
			GS.achieve("Trabalhei de graça de novo")
			GS.mexe({"gambiarra": 15, "honestidade": 5}, "consertou o freezer", "tonhao")
			GS.record("Trocou a bobina pelo conserto do freezer (Tonhão ainda deve R$ 45)")
			await M.desfecho("Cerveja estupidamente gelada", "Freezer novo de graça, a lagartixa despejada com dignidade e o Tonhão ainda devendo 45. Negócio de mestre.", {"negociacao": 25, "resenha": 10, "moral": 10})
			await M.say("genivaldo", "A cerveja gelou! Osvaldo, cê é meu amigo de verdade, piá... bota mais uma na conta.", "x26")
		2:
			await M.say("tonhao", "Na conta do Adilson? Ele vai te matar.", "v19_29")
			await M.say("osvaldo", "Ele vai é dirigir. Quem dirige paga. É a lei.", "x11")
			GS.fiado["Adilson"] = GS.fiado.get("Adilson", 0.0) + 85.0
			GS.fiado["Tonhão"] = 0.0
			GS.setf("bobina_livre")
			GS.setf("conta_adilson")
			await M.say("firmino", "Uai, sô! O magrelo vai pagar a conta do Tonhão! Eu tô véio, num tô morto, porra!", "f_provoca")
			GS.record("Botou pilha: jogou a dívida do Tonhão na conta do Adilson")
			await M.desfecho("Quem dirige paga", "A dívida mudou de dono. O Adilson ainda não sabe. O bar inteiro sabe. Vai ser lindo quando ele souber.", {"resenha": 15, "negociacao": 10, "moral": -10})
		3:
			await M.say("tonhao", "Osvaldo... o carro do homem tá há seis meses parado...", "v19_30")
			await M.say("osvaldo", "E a minha conta tá há oito. Quer a bobina? Ganha dela no truco. Vou deixar com o Firmino de prêmio.", "v19_23")
			GS.setf("bobina_presa")
			GS.record("Segurou a bobina: virou prêmio do truco com o Firmino")
			await M.desfecho("A bobina vira troféu", "A peça do Del Rey agora mora no bolso do Firmino, que já fala dela como se fosse neta.", {"pulso": 25, "moral": -5})
	GS.step = "o3_cobrar"
	GS.setf("cobrados", 0)
	GS.advance_time(30)
	M.refresh_objective()

func _genivaldo() -> void:
	var me := GS.current
	if me == "osvaldo" and GS.step == "o3_cobrar" and not GS.f("cobrou_geni"):
		await M.say("osvaldo", "Genivaldo. Cento e quarenta e sete e cinquenta. Hoje.", "v19_24")
		await M.say("genivaldo", "Ô Osvaldo... cê é meu amigo de verdade. Esse povo aí não. Me dá mais uma aí!", "x27")
		var c: int = await M.choose("osvaldo", "Cobrar o Genivaldo:", [
			{"t": "Amo nada. Paga!"},
			{"t": "Paga o que tiver no bolso e o resto fica pra amanhã."},
			{"t": "Se pagar trinta, o Naldo canta uma pra você.", "tag": "BOTA PILHA"},
			{"t": "Cobrar cantando a dívida em ritmo de sofrência", "tag": "METE O LOUCO"},
		])
		if c == 3:
			if randf() < 0.35 + 0.08 * GS.attr("osvaldo", "pulso"):
				await M.narrate("O Osvaldo cantou: 'cento e quarenta e sete e cinquentaaa... desde o carnaval que tu não me pagaaa...'. O Genivaldo chorou no segundo verso.")
				_cobrar("Genivaldo 51", 30.0)
				await M.desfecho("Sofrência de cobrança", "O Genivaldo pagou trinta e pediu bis. O Naldo quer gravar. A dívida virou a música mais pedida do bar.", {"negociacao": 15, "moral": 5})
			else:
				Sfx.play("fracasso", -6)
				_cobrar("Genivaldo 51", 0.0)
				await M.desfecho("Chorou o bar inteiro", "O Osvaldo desafinou tanto que o bar inteiro chorou. De pena. O Genivaldo passou o chapéu pra ajudar o Osvaldo e ficou com o dinheiro.", {"paciencia": 6, "moral": -5})
		match c:
			0:
				if randf() < 0.3 + 0.1 * GS.attr("osvaldo", "negociacao"):
					await M.say("genivaldo", "Tá bom... vinte. Era do gás. O gás espera. Você não.")
					_cobrar("Genivaldo 51", 20.0)
					await M.desfecho("O gás espera", "O Genivaldo vai jantar frio hoje, mas a caderneta ficou mais leve.", {"negociacao": 15, "pulso": 10})
				else:
					await M.say("genivaldo", "Eu não tô bêbado... tô reflexivo. E reflexivo não tem dinheiro.", "f_reflexivo")
					Sfx.play("fracasso", -6)
					_cobrar("Genivaldo 51", 0.0)
					await M.desfecho("Reflexão sem fundos", "Você saiu da conversa sem dinheiro e com uma dúvida filosófica sobre o casamento do Genivaldo.", {"paciencia": 10, "negociacao": -5})
			1:
				await M.narrate("Genivaldo despeja no balcão: R$ 12,30 em moedas, um botão, um dente de alho e uma ficha de orelhão.")
				_cobrar("Genivaldo 51", 12.3)
				await M.desfecho("Pagamento em espécie(s)", "Doze e trinta, um botão, um alho e uma ficha de orelhão. O alho vai pro torresmo. O resto vai pra gaveta das relíquias.", {"paciencia": 10, "negociacao": 5})
			2:
				await M.say("naldo", "Essa aqui é pra quem ama escondido! E bebe fiado!", "escondido")
				await M.narrate("Naldo improvisa um brega sobre um homem que ama o boteco mais que a própria mãe. Genivaldo chora.")
				await M.say("genivaldo", "Que música linda... toma trinta. Era do aluguel. Vale a pena.")
				_cobrar("Genivaldo 51", 30.0)
				GS.achieve("Só mais uma")
				await M.desfecho("Show de cobrança", "O Naldo descobriu um novo mercado: brega sob encomenda pra devedor. Cobra comissão a partir de amanhã.", {"resenha": 20, "negociacao": 10})
		GS.setf("cobrou_geni")
		await _check_cobrancas()
		return
	var ig := randi() % 3
	await M.say("genivaldo", ["Mais uma e eu vou embora!", "Eu não tô bêbado... tô reflexivo.", "Me dá dez conto aí pra tomar uma. Não vou mentir: se fosse pra outra coisa eu falava!"][ig], ["maisuma", "reflexivo", "dezconto"][ig])
	if me == "adilson" and GS.step.begins_with("a1") and not GS.f("geni_dica"):
		await M.say("genivaldo", "Ô Adilson... o Tonhão é bom mecânico. O problema é que ele é melhor ainda contando desculpa.")
		GS.setf("geni_dica")
		GS.mexe({"malandragem": 5}, "papo de calçada")

func _cobrar(nome: String, valor: float) -> void:
	GS.fiado[nome] = maxf(0.0, GS.fiado.get(nome, 0.0) - valor)
	if valor > 0:
		GS.add_money(valor, "osvaldo", "fiado recebido")
	GS.add_xp(15 if valor > 0 else 5, "cobrança", "osvaldo")
	GS.setf("cobrados", GS.f("cobrados", 0) + 1)
	if nome.begins_with("Genivaldo"): GS.setf("geni_cobrado", true)
	GS.record("Cobrou %s: recebeu %s" % [nome, GS.brl(valor)])

func _check_cobrancas() -> void:
	M.refresh_objective()
	if GS.f("cobrados", 0) >= 2:
		await _adilson_chega()

func _nelsinho_bar() -> void:
	pass

func _firmino() -> void:
	var me := GS.current
	if me == "osvaldo" and GS.step == "o3_cobrar":
		await M.say("firmino", "Num olha pra mim, Osvaldo. Eu pago à vista, uai. A vista cansada, mas à vista.")
		return
	if me == "adilson" and GS.step == "f1_truco":
		await _desafio_truco()
		return
	if me == "adilson" and GS.step == "livre":
		var c: int = await M.choose("firmino", "Quer apanhar de novo, magrelo?", [{"t": "Bora mais uma!"}, {"t": "Hoje não."}, {"t": "Bora! E eu aposto a bicicleta do Nelsinho", "tag": "METE O LOUCO"}])
		if c == 2:
			c = 0 if await _louco_dia1("adilson", "coragem", "O Firmino arregalou o olho: 'bicicleta dos outro, sô? Ocê tem futuro!'. E embaralhou rindo.", "O Nelsinho ouviu lá da calçada e levou a bicicleta pra dentro de casa. O Firmino guardou o baralho: 'com caloteiro eu num jogo, uai'.") else 1
		if c == 0:
			var r: Dictionary = await M.run_minigame(Truco.new(6, false, "a honra"))
			if r["win"]:
				GS.mexe({"malandragem": 15, "coragem": 5}, "revanche de truco")
				await M.say("firmino", "Ah, sorte de principiante, sô. De novo. De NOVO, trem ruim!", "x18")
			else:
				GS.mexe({"malandragem": 5, "moral": -3}, "perdeu pro véio")
				await M.say("firmino", "Ô meu fio... senta aí e aprende, sô.", "aprende")
		return
	# o Firmino comenta o que está acontecendo com quem chegou na mesa dele
	var lf: Array = {"adilson": ["Ô, meu fio... divorciado, sem carro e de bicicleta emprestada. Ocê tá pior que eu, uai. E eu tô véio.", "adilson"],
		"tonhao": ["Ô Tonhão, o carro do Adilson ainda tá aí? Ocê conserta carro ou cria, sô?", "tonhao"],
		"osvaldo": ["Esse bar é meu sofá, Osvaldo. Se fechar, eu jogo truco onde, trem?", "osvaldo"]}.get(me, ["Ô meu fio... senta aí e aprende, sô.", "aprende"])
	await M.say("firmino", lf[0], lf[1])

func _gumercindo() -> void:
	var me := GS.current
	if me == "adilson" and not GS.f("conselho"):
		await M.say("gumercindo", "Mas bah, tchê! O Adilson! Senta aqui, vivente. Tu tá com cara de homem que precisa de conselho.", "f_bah")
		await M.say("gumercindo", "Primeiro mandamento do bagual: carro e mulher, nunca deixa na mão de outro por mais de seis meses.")
		await M.say("adilson", "...O carro tá no Tonhão faz seis meses.", "v19_22")
		await M.say("gumercindo", "Pois então. Eu disse que era mandamento, não disse que tu ia cumprir.")
		var c: int = await M.choose("adilson", "E agora?", [
			{"t": "E o segundo mandamento?"},
			{"t": "O senhor seguiu esses mandamentos?", "tag": "DUVIDO!"},
			{"t": "Agradecer e ir embora."},
			{"t": "Pedir o chapéu dele emprestado, pra dar sorte", "tag": "METE O LOUCO"},
		])
		if c == 3:
			c = 1 if await _louco_dia1("adilson", "coragem", "O Gumercindo ficou tão sem ação que tirou o chapéu. Embaixo tinha outro chapéu, menor. Ele ficou vermelho.", "O Gumercindo segurou o chapéu com as duas mãos. 'Guri, o chapéu de um gaúcho só sai no velório. E olhe lá.'") else 2
		match c:
			0:
				await M.say("gumercindo", "Mas bah, tchê! Segundo mandamento do macho bagual: em casa quem dá as coordenada sou eu. A patroa só manda. Barbaridade!")
				await M.say("gumercindo", "Terceiro, vivente: o bagual sai pro baile, volta de madrugada, e a prenda ainda esquenta um cafezinho. Tá com frio, meu bem? Bah, tri legal!")
				await M.say("adilson", "E isso funciona, Seu Gumercindo?")
				await M.say("gumercindo", "Funcionou uma vez, tchê, em oitenta e sete. Na segunda vez ela esquentou o café e atirou em mim. E trocou a fechadura, barbaridade!")
				await M.say("gumercindo", "Mas bagual que é bagual não se entrega, guri! Dormi três dia na caminhonete, abraçado no cusco. Toca-lhe ficha, tchê!")
				Sfx.play("meme_boing", -6); M.shake(2.0, 0.2)
				await M.narrate("TRIM! O celular do Gumercindo toca. Na tela: PATROA. Ele tira o chapéu antes de atender.")
				await M.say("gumercindo", "Oi, meu amor! Não, não, capaz! Ninguém tá falando de mandamento aqui. Tô indo, de vereda, tô indo, tchê!")
				await M.desfecho("Bagual de coleira", "O Gumercindo saiu ligeirinho, segurando o chapéu. Você aprendeu os mandamentos do macho bagual e viu, ao vivo, que a coleira dele toca no celular com o nome PATROA.", {"labia": 10, "moral": 5})
			1:
				await M.say("gumercindo", "Barbaridade! Segui. Quando a patroa deixava.", "f_barbaridade")
				await M.desfecho("O gaúcho confessou", "O Gumercindo admitiu ao vivo que a patroa manda. A calçada inteira ouviu. Ele vai negar até a morte.", {"labia": 10, "coragem": 10, "moral": 5})
			2:
				await M.say("gumercindo", "Vai com Deus, guri. E vai de bicicleta, que Deus anda devagar.")
				await M.desfecho("Deus anda devagar", "Você saiu com a bênção do gaúcho e a confirmação de que vai chegar atrasado em tudo.", {"moral": 8})
		if GS.f("bike"):
			await M.say("gumercindo", "Mas bah, tchê! Essa magrela aí é da Jurema, a sogra do Nelsinho! Devolve antes de domingo, guri, que nem bagual encara a Jurema!")
			GS.setf("sabe_jurema")
		GS.setf("conselho")
		GS.record("Ouviu um conselho do Gumercindo")
		return
	var iu := randi() % 5
	await M.say("gumercindo", ["Mas bah, tchê!", "Barbaridade, vivente!", "Tu tá louco, guri?", "Mas bah, tchê! Bagual não pede desculpa, vivente. Bagual pede pra patroa abrir a porta!", "Romântico na hora certa, tchê: na hora que ela pega o chinelo. Barbaridade!"][iu], ["bah", "barbaridade", "louco", "", ""][iu])

func _bira() -> void:
	if GS.current == "adilson" and GS.step.begins_with("a1") and not GS.f("bira_falou"):
		await M.say("bira", "Tá no ar! A Bira FM, a rádio do bairro!", "noar")
		await M.say("bira", "Reportagem ao vivo da calçada! Adilson, mande um alô pros ouvintes!", "f_alo")
		var c: int = await M.choose("adilson", "Mandar um alô:", [
			{"t": "Um alô pra minha mãe, que eu tô vivo."},
			{"t": "Uma dedicatória pra Sandra Furacão. Pra ver se ela lembra de mim.", "tag": "METE O LOUCO"},
			{"t": "Não, obrigado."},
		])
		match c:
			0:
				await M.say("bira", "Dona mãe do Adilson, ele tá vivo! Magro, mas vivo!")
				await M.desfecho("Mãe, tô vivo", "A mãe do Adilson ouviu na rádio, ligou pro bar e mandou ele comer direito. Ao vivo.", {"moral": 10})
			1:
				await M.say("bira", "Atenção, casal apaixonado! Dedicatória registrada! Vai pro ar no horário nobre, às sete da noite!", "f_casal")
				GS.setf("dedicatoria")
				GS.record("Mandou dedicatória pra Sandra Furacão na rádio")
				await M.desfecho("Dedicatória no ar", "Às sete da noite o bairro inteiro vai saber. Inclusive o atual namorado da Sandra, que é segurança.", {"paquera": 20, "coragem": 10})
			2:
				await M.say("bira", "Deu pane? Não deu, não! Isso é pausa artística!", "pausa")
		GS.setf("bira_falou")
		return
	var ir := randi() % 2
	await M.say("bira", ["Tá no ar! Bira FM, a rádio do bairro!", "Deu pane? Não deu, não! Isso é pausa artística!"][ir], ["noar", "pausa"][ir])

func _naldo() -> void:
	var inl := randi() % 3
	await M.say("naldo", ["Ai, ai, ai... coração!", "Não tô sofrendo, não. Tô investindo no próximo disco.", "Essa aqui é pra quem ama escondido! E bebe fiado!"][inl], ["coracao", "disco", "escondido"][inl])

func _radio() -> void:
	Sfx.play("clique")
	var news := []
	if GS.f("beto_levou"): news.append("Urgente: caminhonete do Beto do Rolo afogou na ladeira da igreja. Testemunhas dizem que ela tossiu igual o Genivaldo.")
	if GS.f("beto_perdido"): news.append("Beto do Rolo troca de mecânico e anuncia: 'Pelo menos o Juvenal mente diferente.'")
	if GS.f("cobranca") == "louco": news.append("Explosão na Oficina Deus Dará! Calma: era só um Del Rey dando escapamento. Cachorro Fiado foragido.")
	if GS.f("dedicatoria"): news.append("E atenção: dedicatória do Adilson pra Sandra Furacão! A Sandra respondeu: 'Que Adilson?'")
	if news.is_empty(): news.append("Tarde tranquila no bairro. Tranquila demais. Desconfie.")
	await M.say("bira", "Tá no ar! A Bira FM, a rádio do bairro!", "noar")
	await M.say("bira", news[randi() % news.size()])

func _freezer() -> void:
	if GS.f("freezer_ok"):
		await M.say(GS.current, "O freezer tá gelando que é uma beleza. Obra do Tonhão.")
	elif GS.step.begins_with("o") or GS.step.begins_with("f") or GS.step == "livre":
		await M.say(GS.current, "O freezer faz um barulho de trator. A cerveja sai morna. Um crime.")
	else:
		await M.say(GS.current, "Freezer cheio. Do jeito que a gente gosta.")

# --------------------------------------------------------------- FINAL
func _adilson_chega() -> void:
	await M.say("osvaldo", "Pronto. Caixa fechado, caderneta em dia... mais ou menos.", "v19_25")
	GS.add_xp(20, "fim do capítulo", "osvaldo")
	GS.advance_time(60)
	GS.step = "f1_truco"
	await M.switch_to("adilson", "bar", "porta", "Sete e meia da noite. Você volta ao bar para cobrar o Tonhão. E acha todo mundo junto.")
	await M.say("adilson", "Tonhão! Achei! Tá aqui bebendo enquanto meu carro...", "v19_23")
	await M.say("tonhao", "Calma! Só falta a bobina. E a bobina...", "v19_31")
	if GS.f("conta_adilson"):
		await M.say("osvaldo", "A bobina tá paga. Na tua conta, Adilson. Oitenta e cinco.", "x12")
		await M.say("adilson", "Oitenta e cinco na MINHA conta?! Eu nem bebi ainda!", "v19_24")
		await M.say("osvaldo", "Então bebe, que fica justo.", "v19_26")
		if GS.f("credito_bar", 0) > 0:
			var c: int = await M.choose("adilson", "Você tem R$ 40 de crédito no bar.", [{"t": "Usa meu crédito pra abater."}, {"t": "Guardo o crédito pra cerveja."}, {"t": "Abate com o crédito e me dá o troco", "tag": "METE O LOUCO"}])
			if c == 2:
				c = 0 if await _louco_dia1("adilson", "coragem", "O Osvaldo fez a conta três vezes, não entendeu e te deu uma bala de troco. Tá valendo.", "Troco de fiado não existe. O Osvaldo escreveu 'engraçadinho' do lado do teu nome. A caneta.") else 1
			if c == 0:
				GS.fiado["Adilson"] = GS.fiado["Adilson"] - 40.0
				GS.setf("credito_bar", 0)
				await M.say("osvaldo", "Abatido. Agora deve quarenta e cinco. Viu como eu sou bonzinho?", "v19_27")
	elif GS.f("bobina_presa"):
		await M.say("osvaldo", "A bobina tá com o Firmino. Quer? Ganha dele.", "v19_28")
	else:
		await M.say("tonhao", "...a bobina tá aqui no meu bolso! Me dá meia hora que eu monto.", "v19_32")
	if GS.f("dedicatoria"):
		await M.say("bira", "E agora, no horário nobre: dedicatória do Adilson pra Sandra Furacão! Atenção, casal apaixonado!", "x29")
		await M.say("naldo", "Ai, ai, ai... coração!", "coracao")
		await M.say("adilson", "Gente. Por favor. Não.", "v19_25")
		GS.achieve("O último a saber")
	await _desafio_truco()

func _desafio_truco() -> void:
	var stake := "a saideira e o apelido do perdedor"
	if GS.f("bobina_presa"):
		stake = "a bobina do Tonhão"
	if GS.f("bobina_presa"): await M.say("firmino", "Ô magrelo! Senta aqui, sô. Truco. Valendo a bobina do Tonhão.", "ts2")
	else: await M.say("firmino", "Ô magrelo! Senta aqui, sô. Truco. Valendo a saideira e o apelido do perdedor.", "ts1")
	var c: int = await M.choose("adilson", "Aceitar o desafio do Seu Firmino?", [
		{"t": "Bora, Seu Firmino."},
		{"t": "Truco com velho é covardia... com o velho.", "tag": "BOTA PILHA"},
		{"t": "Valendo o direito de dirigir o Del Rey no domingo!", "tag": "METE O LOUCO"},
	])
	var tilt := false
	match c:
		1:
			await M.say("firmino", "COVARDIA?! Uai, senta aí, minino! Eu vou te ensinar a respeitar cabelo branco!", "x19")
			tilt = true
			GS.record("Botou pilha no Firmino antes do truco (ele joga de cabeça quente)")
			GS.mexe({"coragem": 10, "malandragem": 10}, "pilha no Firmino")
		2:
			await M.say("firmino", "Valendo o Del Rey?! Aceito, sô! Faz vinte anos que eu num dirijo e quero começar com um trem que num é meu.")
			GS.setf("aposta_delrey")
			GS.record("Apostou o Del Rey do domingo no truco")
			GS.mexe({"coragem": 20}, "apostou o Del Rey")
	Sfx.play("embaralhar")
	var r: Dictionary = await M.run_minigame(Truco.new(6, tilt, stake))
	GS.setf("truco_venceu", r["win"])
	if r["win"]:
		Sfx.play("vitoria")
		await M.say("adilson", "TRUCO, porra! Ganhei! Ganhei do Seu Firmino!", "truco")
		await M.say("firmino", "Sorte de principiante... e de divorciado, uai. É o único sortudo que existe.")
		GS.add_xp(60, "venceu o Firmino no truco")
		GS.achieve("Rei da mesa (por hoje)")
		await M.desfecho("Rei da mesa (por hoje)", "O Firmino pagou a rodada pela primeira vez desde o Plano Real. Já está pedindo revanche pra quarta.", {"malandragem": 30, "moral": 20})
		GS.fiado["Seu Firmino (rodada)"] = 30.0
	else:
		await M.say("firmino", "Ô meu fio... senta aí e aprende. A partir de hoje teu nome é Pé de Chinelo, sô.", "f_aprende")
		GS.add_xp(30, "perdeu, mas jogou")
		GS.achieve("Pé de Chinelo")
		await M.desfecho("Pé de Chinelo", "Novo apelido oficial. A Bira FM já anunciou. Até o Fiado olha pra você com pena.", {"moral": -10, "malandragem": 5})
		GS.fiado["Adilson"] = GS.fiado.get("Adilson", 0.0) + 30.0
		if GS.f("aposta_delrey"):
			await M.say("firmino", "E domingo o Del Rey é meu, uai! Vou na missa buzinando.")
	if GS.f("bobina_presa"):
		if r["win"]:
			await M.say("firmino", "Toma a bobina, sô. Ganhou, levou. Palavra de véio.")
		else:
			await M.say("firmino", "...Ah, toma essa bobina também. Teu desespero me deu pena. Eu tô velho, não tô morto, mas também não sou ruim.")
			GS.achieve("O véio tem coração")
	await _epilogo()

func _epilogo() -> void:
	GS.advance_time(40)
	await M.fade_out()
	GS.step = "livre"
	await M.narrate("Meia hora depois, como prometido (milagre): Tonhão monta a bobina no Del Rey com a lanterna do celular do Genivaldo, que acabou a bateria duas vezes.")
	GS.setf("delrey_ok")
	await M.go_map("rua", "oficina", false, false)
	M.state = "busy"
	M.player.global_position = Vector2(930, 520)
	M.player.face("e")
	M.add_npc("tonhao", Vector2(1100, 520), "w")
	M.add_npc("osvaldo", Vector2(1060, 560), "n")
	await M.fade_in()
	await M.say("tonhao", "Vai. Liga. Com fé.", "v19_33")
	if not GS.f("conserto_bom", true):
		Sfx.play("motor_falha")
		M.shake(4, 0.6)
		await M.wait(2.2)
		await M.say("tonhao", "...Calma.", "v19_34")
		Sfx.play("soco_mesa")
		await M.narrate("Tonhão dá um tapa técnico no para-lama.")
	Sfx.play("motor_pega")
	await M.wait(2.4)
	await M.say("adilson", "AGORA VAI! Seis meses! SEIS MESES!", "f_agoravai")
	if GS.has("Cueca da sorte", "adilson"):
		Abre.cueca_antena(M, Vector2(1010, 470))
		await M.say("osvaldo", "E essa cueca na antena? É do carro ou é tua?")
		await M.say("adilson", "É a da sorte, Seu Osvaldo. Funcionou!")
	await M.say("osvaldo", "Bonito. Agora vai lá pagar a conta, motorista.", "x13")
	GS.add_xp(60, "Del Rey de volta", "adilson")
	await M.desfecho("SEIS MESES!", "O Del Rey bege voltou a rodar. Três vizinhos saíram na janela. Um deles chorou. Era o Tonhão.", {"coragem": 10, "moral": 20}, "", "adilson")
	GS.achieve("Patrimônio do bairro")
	if GS.f("beto_levou"):
		await M.narrate("Ao longe, a caminhonete do Beto do Rolo passa empurrada por três crianças.")
		await M.say("beto", "Faz uma proposta!", "proposta")
	var lines := []
	lines.append("Adilson recuperou o Del Rey" + (" — mas o Firmino dirige no domingo." if (GS.f("aposta_delrey") and not GS.f("truco_venceu")) else "."))
	lines.append("No truco: " + ("venceu o Seu Firmino." if GS.f("truco_venceu") else "perdeu e virou 'Pé de Chinelo'."))
	if GS.f("beto_honesto"): lines.append("Tonhão foi honesto com o Beto e ganhou um cliente fiel.")
	elif GS.f("beto_levou"): lines.append("Tonhão mandou o Beto embora afogando. O bairro inteiro já sabe.")
	elif GS.f("beto_perdido"): lines.append("Tonhão perdeu o Beto para o Juvenal por repetir desculpa.")
	else: lines.append("Tonhão enrolou o Beto. Ele volta amanhã... com o cunhado advogado.")
	if GS.f("conta_adilson"): lines.append("Osvaldo jogou a dívida do Tonhão na conta do Adilson.")
	elif GS.f("freezer_ok"): lines.append("Osvaldo trocou a bobina pelo conserto do freezer. Cerveja gelada voltou.")
	elif GS.f("bobina_presa"): lines.append("Osvaldo segurou a bobina e transformou tudo num truco.")
	else: lines.append("Osvaldo recebeu os R$ 85 do Tonhão. Milagre registrado em caderneta.")
	lines.append("Fiado do Adilson no bar: %s." % GS.brl(GS.fiado.get("Adilson", 0.0)))
	lines.append(" ")
	lines.append("Rejogue para ver as outras escolhas: DUVIDO!, BOTA PILHA e METE O LOUCO mudam o que acontece com os outros dois.")
	GS.save_game()
	M.menus.open_ending(lines)

func _osvaldo_final_talk() -> void:
	var dv: float = GS.fiado.get("Adilson", 0.0)
	if dv > 0:
		await M.say("osvaldo", "Adilson, tua conta tá em %s. Vira é homem e paga essa porra!" % GS.brl(dv), "paga")
		var am: float = GS.c("adilson")["money"]
		if am > 0:
			var c: int = await M.choose("adilson", "Você tem %s." % GS.brl(am), [{"t": "Pagar o que der."}, {"t": "Amanhã, Seu Osvaldo. Sem falta."}, {"t": "Pagar com um abraço e a promessa de ser um homem melhor", "tag": "METE O LOUCO"}])
			if c == 2:
				c = 0 if await _louco_dia1("adilson", "coragem", "O Osvaldo ficou duro que nem poste no abraço. Depois deu dois tapinhas nas tuas costas: 'tá, tá... agora paga'. Você pagou. Mas saiu abraçado.", "O Osvaldo desviou do abraço com uma agilidade que ninguém conhecia. 'Abraço eu não anoto na caderneta.'") else 1
			if c == 1:
				await M.desfecho("Amanhã sem falta", "A frase mais antiga do bairro. O Osvaldo anotou na caderneta, embaixo de outras 47 iguais.", {"malandragem": 10, "moral": -5})
			if c == 0:
				var pay := minf(am, dv)
				GS.add_money(-pay, "adilson")
				GS.fiado["Adilson"] = dv - pay
				GS.add_money(pay, "osvaldo")
				await M.say("osvaldo", "Viu? Não doeu. Doeu? Doeu um pouco.", "v19_29")
				await M.desfecho("Nome limpo (por enquanto)", "Você é a primeira pessoa da história a pagar o fiado no mesmo dia. O Osvaldo vai contar isso no velório dele.", {"moral": 15, "malandragem": -5})
	else:
		await M.say("osvaldo", "Tá limpo na caderneta. Aproveita, que isso dura pouco.", "v19_30")

# --------------------------------------------------------------- CARRO
func enter_car() -> void:
	if GS.current != "adilson" or not GS.f("delrey_ok"):
		await M.say(GS.current, "Não é teu carro.")
		return
	var at := Vector2(1010, 470)
	for c in M.map_data["ysort"].get_children():
		if c.name == "delrey":
			at = c.position
			c.queue_free()
	M.player.global_position = at
	var w = M.map_data["node"].get_node_or_null("delrey_wall")
	if w: w.queue_free()
	M.in_car = true
	if M.on_bike: M.set_bike(false)
	var s := Sprite2D.new(); s.name = "car"
	s.texture = M.Venda.carro_tex()
	s.scale = Vector2(1.4, 1.4); s.position = Vector2(0, -26)
	M.player.add_child(s)
	M.player.sprite.visible = false
	Sfx.play("motor_pega", -4)
	GS.achieve("Uber de pobre")

func leave_car() -> void:
	M.in_car = false
	var s = M.player.get_node_or_null("car")
	if s: s.queue_free()
	M.player.sprite.visible = true
	var pos: Vector2 = M.player.global_position
	var car := Maps.prop(M.map_data["ysort"], "delrey", pos, K)
	car.name = "delrey"; car.texture = M.Venda.carro_tex()
	M.player.global_position = pos + Vector2(0, 34)
	Sfx.play("porta", -6)

# --------------------------------------------------------------- REGRAS
func _check_labia(extra := 0.0, motivo := "") -> bool:
	var chance := clampf(0.35 + 0.1 * GS.attr("adilson", "labia") + extra, 0.05, 0.95)
	var ok := randf() < chance
	GS.toast.emit("DUVIDO! (Lábia %d%s → %d%%): %s" % [GS.attr("adilson", "labia"), motivo, int(round(chance * 100)), "convenceu!" if ok else "não colou"], "xp" if ok else "loss")
	return ok


# --------------------------------------------------------------- CASA DO ADILSON POR DENTRO (22/12)
const CASA_DENTRO := {
	"cama": ["Colchão de doação da igreja. Tem uma mola que espeta e um cheiro que reza.",
		"Cama de verdade! Tem pé, tem estrado e tem um cupim chamado Raimundo. Já é melhor que o colchão.",
		"Colcha de florzinha e nenhuma goteira. Na primeira noite eu estranhei o silêncio e acordei duas vezes."],
	"goteira": ["A goteira pinga no balde no ritmo do brega. O Naldo já pediu pra gravar.", "", ""],
	"fogao": ["Fogareiro de dois tijolos. Faz miojo, esquenta marmita e, se bobear, a lona.",
		"Fogão de duas bocas. Uma funciona. A outra é decorativa, segundo o Vardeci.",
		"Geladeira cheia de ímã: pizzaria, gás, borracharia e o número do Vardeci com NÃO LIGAR escrito em cima."],
	"tv_casa": ["", "TV de tubo que o Tico vendeu com garantia de vizinho. Só pega a missa e o leilão de boi.",
		"Agora pega todos os canais. A antena torta lá em cima é uma obra de engenharia que ninguém entende."],
}
func _casa_dentro(id: String) -> void:
	var nv: int = int(GS.f("casa_nivel", 0))
	var t: String = String(CASA_DENTRO[id][0 if nv <= 1 else (1 if nv <= 3 else 2)])
	if t == "": return
	if GS.current == "adilson": await M.say("adilson", t)
	else: await M.narrate("A casa do Adilson. " + t.replace(" eu ", " ele ").replace("Na primeira noite eu", "Na primeira noite ele"))
