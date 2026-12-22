extends RefCounted
## RUBÃO DO PASSINHO (22/12/2026, pedido do André): tiozão marrento de mullet, bigodão e correntão de ferradura.
## Quase não fala, e toda frase termina num "tchau brigadu" rapidinho, cantado, de cantor saindo do palco.
## - Passa pela rua de bicicleta com uma caixinha de som amarrada na garupa tocando as músicas dele
##   (synth-pop anos 80, eurodance anos 90, "hands up" anos 2000: uma por dia, todas originais e instrumentais).
## - Desce da bicicleta, dança uns segundos com a mão no bolso e vai embora: "tchau brigadu".
## - Enquanto dança dá pra chegar nele: dançar junto (minigame de passinho), encarar de volta ou só assistir.
## - Todo dia de manhã manda o "bom dia, é nóis" no zap do bairro, e alguém comenta (o Beto: "bem legal, fii").
## - O correntão dele some: o Tico vende pra você. Depois o Rubão aparece atrás.
## Personagem original, inspirado no TIPO "tiozão marrento que dança" (não copia rosto, nome nem música de ninguém).

const Actor := preload("res://scripts/actor.gd")

## Uma música por dia (dia % 3) e o estilo do minigame de dança que combina com ela.
const MUSICAS := ["rubao80", "rubao90", "rubao2000"]
const ESTILO := {"rubao80": "rubao80", "rubao90": "rubao90", "rubao2000": "rubao2000"}

## fala -> chave da voz (todas terminam em "tchau, brigadu")
const FALA := {
	"bomdia": "Bom dia, é nóis. Tchau brigadu.",
	"boatarde": "Boa tarde, é nóis. Tchau brigadu.",
	"passinho": "Hoje tem passinho novo, hein? Ninguém faz igual. Tchau brigadu.",
	"encarada": "Ó a encarada. Tchau brigadu.",
	"enois": "É nóis, rapaziada. Tchau brigadu.",
	"aprende": "Quer aprender o passinho? Então olha e aprende. Tchau brigadu.",
	"errou": "Errou o passo, piá. Tá fraco. Tchau brigadu.",
	"aisim": "Aí sim, agora é nóis. Tchau brigadu.",
	"cade": "Cadê meu correntão? Quem pegou meu correntão? Tchau brigadu.",
	"devolve": "Esse correntão é meu, piá. Devolve. Tchau brigadu.",
	"tchau": "Tchau brigadu.",
}

## Quem comenta o vídeo de bom dia no zap (texto; o Beto tem voz).
const ZAP := [
	["beto", "Ôrra, o tiozão tá dançando de novo no zap. Bem legal, fii.", "zap_rubao"],
	["dirceu", "No meu tempo dançava de verdade. Isso aí é cãibra com música.", ""],
	["zemaria", "Rubão, cuidado que de tanto rebolar a bermuda cai e o zap cai junto. Rapaz!", ""],
	["tico", "Belo correntão, tiozão. Belo mesmo. Bem chamativo. Tá no seguro?", ""],
	["cotinha", "Mandei pro grupo da igreja com a legenda: 'o capeta tá de bermuda xadrez'.", ""],
	["genivaldo", "Esse vídeo me emocionou. Não sei por quê. Mas me emocionou.", ""],
]

static func musica_do_dia() -> String:
	return MUSICAS[int(GS.f("dia", 2)) % MUSICAS.size()]

static func diz(M, chave: String) -> void:
	await M.say("rubao", String(FALA[chave]), chave)

# ------------------------------------------------------------------ ZAP DE BOM DIA
## Manhã: chega o vídeo do Rubão no zap do bairro e alguém comenta. Não para o jogo.
static func zap_bom_dia(M) -> void:
	var d := int(GS.f("dia", 2))
	if GS.step != "semana" or int(GS.f("turno", 0)) != 0 or int(GS.f("rubao_zap", 0)) == d: return
	if not preload("res://scripts/semana/abertura.gd").aparece("rubao"): return
	GS.setf("rubao_zap", d)
	var chave := "bomdia" if randi() % 3 != 0 else "passinho"
	GS.toast.emit("ZAP DO BAIRRO: o Rubão mandou vídeo dançando na cozinha. \"%s\"" % String(FALA[chave]), "info")
	Sfx.say("rubao", chave)
	var z: Array = ZAP[d % ZAP.size()]
	if String(z[0]) == GS.current: z = ZAP[0] if String(ZAP[0][0]) != GS.current else ZAP[1]
	await M.wait(3.4)
	GS.toast.emit("%s comentou: \"%s\"" % [GS.NAMES.get(String(z[0]), String(z[0])), String(z[1])], "info")
	if String(z[2]) != "": Sfx.say(String(z[0]), String(z[2]))

# ------------------------------------------------------------------ PASSAGEM DE BICICLETA
## Chamado pelas cenas de rua (gags.gd). Passa de bicicleta com a caixinha tocando, para, dança, vai embora.
## Enquanto ele dança, vira um NPC de verdade: dá pra tocar nele e abrir o menu (interact "rubao").
static func passa(M) -> void:
	var d := int(GS.f("dia", 2))
	GS.setf("rubao_passou_" + str(d) + "_" + str(int(GS.f("turno", 0))), true)
	var p: Vector2 = M.player.global_position
	var dir := 1.0 if randi() % 2 == 0 else -1.0
	var y: float = p.y + 34.0
	var x0: float = p.x - 330.0 * dir
	var para := Vector2(p.x - 70.0 * dir, y)
	var bike := Sprite2D.new()
	bike.texture = load("res://assets/chars/rubao_bike.png")
	bike.offset = Vector2(0, -30)
	bike.flip_h = dir < 0.0
	bike.z_index = 0
	M.map_data["ysort"].add_child(bike)
	bike.global_position = Vector2(x0, y)
	var antes: String = Sfx._wanted
	var mus := musica_do_dia()
	Sfx.music(mus)
	GS.toast.emit("Vem vindo uma bicicleta com uma caixinha de som amarrada na garupa...", "info")
	await _pedala(M, bike, para, 120.0)
	if not is_instance_valid(bike): Sfx.music(antes); return
	# desce e dança
	bike.global_position += Vector2(-26.0 * dir, -2.0)
	var a = M.add_npc("rubao", para + Vector2(10.0 * dir, 2.0), "s")
	a.set_meta("cena", true)
	if a.sprite.sprite_frames.has_animation("danca"): a.sprite.play("danca")
	var ch: String = ["passinho", "enois", "boatarde" if int(GS.f("turno", 0)) == 1 else "bomdia"][randi() % 3]
	Sfx.say("rubao", ch)   # sem caixa de diálogo: a cena de rua não para o jogo
	GS.toast.emit("Rubão: \"%s\"" % String(FALA[ch]), "info")
	GS.toast.emit("O Rubão desceu da bicicleta e começou o passinho. Toque nele pra dançar junto!", "info")
	var t := 0.0
	while (t < 11.0 or (M.state != "play" and t < 240.0)):   # se você estiver falando com ele, ele espera
		await M.get_tree().process_frame
		t += M.get_process_delta_time()
		if not is_instance_valid(a): break
		if M.state == "play" and a.sprite.sprite_frames.has_animation("danca") and a.sprite.animation != "danca": a.sprite.play("danca")
	if is_instance_valid(a):
		Sfx.say("rubao", "tchau")
		GS.toast.emit("Rubão: \"Tchau brigadu.\"", "info")
		M.remove_npc("rubao")
	if is_instance_valid(bike):
		bike.flip_h = dir < 0.0
		await _pedala(M, bike, Vector2(p.x + 360.0 * dir, y), 140.0)
		if is_instance_valid(bike): bike.queue_free()
	Sfx.music(antes)

static func _pedala(M, bike: Sprite2D, alvo: Vector2, spd: float) -> void:
	var guard := 0
	var tt := 0.0
	while is_instance_valid(bike) and bike.global_position.distance_to(alvo) > 3.0 and guard < 900:
		var dt: float = M.get_physics_process_delta_time()
		tt += dt
		bike.global_position = bike.global_position.move_toward(alvo, spd * dt)
		bike.offset.y = -30.0 - absf(sin(tt * 9.0)) * 1.5      # sacolejo da pedalada
		guard += 1
		await M.get_tree().physics_frame

# ------------------------------------------------------------------ MENU (tocar nele enquanto dança)
static func rubao(S, M) -> void:
	var me: String = GS.current
	var d := int(GS.f("dia", 2))
	if not GS.f("rubao_conhece", false):
		GS.setf("rubao_conhece", true)
		await M.narrate("Rubão do Passinho: mullet até o ombro, bigodão, correntão de ferradura e a mão esquerda SEMPRE no bolso. Ninguém sabe o que tem nesse bolso. Ninguém tem coragem de perguntar.")
	await diz(M, "aprende")
	var opts: Array = [{"t": "Dançar junto (passinho)", "id": "danca", "tag": "METE O LOUCO"},
		{"t": "Encarar de volta", "id": "encara", "tag": "DUVIDO!"}]
	if GS.f("rubao_sem_correntao", false) and GS.f("tico_comprou_correntao", false) and not GS.f("rubao_correntao_ok", false):
		opts.insert(0, {"t": "Devolver o correntão de ferradura", "id": "correntao"})
	opts.append({"t": "Só assistir e bater palma", "id": "nada"})
	var id: String = await S._menu("rubao", "O Rubão não para de dançar. Ele te encara sem piscar, com o braço direito socando o ar no ritmo.", opts)
	match id:
		"danca": await _danca(S, M)
		"encara": await _encara(S, M)
		"correntao": await _devolve(S, M)
		_:
			Sfx.play("risada", -6)
			await M.say(me, ["Isso aí é dança ou é briga, Rubão?", "Vai, Rubão! Ninguém faz igual!", "Toma cuidado que a bermuda cai, hein."][randi() % 3])
			await diz(M, "tchau")

static func _danca(S, M) -> void:
	var me: String = GS.current
	var est := String(ESTILO[musica_do_dia()])
	var asp: String = {"adilson": "paquera", "tonhao": "marra", "osvaldo": "resenha"}[me]
	var r: Dictionary = await M.run_minigame(load("res://scripts/minigames/danca.gd").new(me, GS.attr(me, asp), "rubao", est))
	Sfx.music(musica_do_dia())
	if r.get("win", false):
		GS.setf("rubao_amigo", true)
		await diz(M, "aisim")
		await M.desfecho("Passinho aprovado", "O Rubão parou, te olhou de cima a baixo e tirou a mão do bolso pela primeira vez na história do bairro. Pra apertar a sua. Agora vocês são parceiros: quando alguém te enrolar, ele aparece pra dar a encarada.", {asp: 14, "moral": 8})
		GS.achieve("Parça do passinho")
	else:
		await diz(M, "errou")
		await M.desfecho("Passinho reprovado", "Você dançou no tempo de outra música. O Rubão balançou a cabeça devagar, como quem vê um filho perdido, e voltou pro passinho dele sem dizer nada. Só o \"tchau brigadu\".", {asp: 4, "moral": -2})

static func _encara(S, M) -> void:
	var me: String = GS.current
	var at: String = {"adilson": "coragem", "tonhao": "marra", "osvaldo": "pulso"}[me]
	await diz(M, "encarada")
	await M.narrate("Vocês ficam se encarando. Ele não pisca. A caixinha de som continua tocando. Um cachorro atravessa a rua e volta, assustado.")
	if S._check(me, at, 0.35, 0.1, "Encarada do Rubão"):
		GS.setf("rubao_amigo", true)
		await diz(M, "aisim")
		await M.desfecho("Empate de encarada", "Depois de dois minutos ninguém piscou. O Rubão deu um aceno curto de respeito, coisa rara. Ele te adicionou no zap e agora você recebe o passinho todo dia de manhã. De presente: a encarada dele fica à sua disposição.", {at: 12, "moral": 6})
	else:
		await diz(M, "tchau")
		await M.desfecho("Piscou primeiro", "Você piscou em quatro segundos. O Rubão nem comemorou. Só montou na bicicleta e foi embora rebolando, com a caixinha no talo. O Zé Maria viu tudo e já contou pro bairro.", {at: 3, "moral": -3})

# ------------------------------------------------------------------ CORRENTÃO (rolo com o Tico)
## Final da venda do correntão (chamado pelo tiozada.gd): o Rubão aparece atrás do correntão dele.
static func fim_correntao(S, M) -> void:
	var me: String = GS.current
	GS.setf("rubao_sem_correntao", true)
	await M.narrate("Mal o Tico sumiu na esquina, a rua inteira ouviu uma caixinha de som chegando a mil por hora. Uma bicicleta freou do seu lado, levantando poeira.")
	await diz(M, "cade")
	await M.narrate("O Rubão olha pro correntão na sua mão. Depois pra você. Depois pro correntão. A música da caixinha para sozinha, de medo.")
	await diz(M, "devolve")
	var a: String = await S._menu(me, "A mão esquerda dele continua no bolso. A direita fechou.", [
		{"t": "Devolver o correntão na hora", "id": "dev"},
		{"t": "Dizer que foi o Tico, que ele vende de tudo", "id": "tico"},
		{"t": "Ficar com o correntão e encarar", "id": "louco", "tag": "METE O LOUCO"}])
	match a:
		"dev":
			await _devolve(S, M)
		"tico":
			GS.setf("rubao_correntao_ok", true)
			await M.say(me, "Rubão, eu comprei do Tico! Eu ia te devolver! Juro!")
			await diz(M, "aisim")
			await M.desfecho("O Tico que lute", "O Rubão pegou o correntão de volta, montou na bicicleta e foi atrás do Tico com a caixinha no volume máximo. Dizem que o Tico fugiu três quarteirões ouvindo eurodance. Você ficou sem o dinheiro, mas com a amizade.", {"moral": 6})
			GS.setf("rubao_amigo", true)
		_:
			var at: String = {"adilson": "coragem", "tonhao": "marra", "osvaldo": "pulso"}[me]
			if S._check(me, at, 0.25, 0.08, "Encarada no correntão"):
				GS.setf("rubao_correntao_ok", true)
				await diz(M, "encarada")
				await M.desfecho("Correntão de aluguel", "Vocês se encararam até o sol mudar de lugar. No fim, o Rubão propôs um acordo: o correntão fica com você até domingo, mas você tem que dançar com ele no zap. O vídeo já tem mais visualização que o Prefeito.", {at: 10, "moral": 2})
			else:
				GS.setf("rubao_correntao_ok", true)
				await diz(M, "tchau")
				await M.desfecho("Correntão confiscado", "Ele pegou o correntão da sua mão tão rápido que você nem viu. Nem tirou a outra mão do bolso. Foi embora dançando. Você ficou com a marca da ferradura na palma da mão.", {"moral": -5})

static func _devolve(S, M) -> void:
	GS.setf("rubao_correntao_ok", true)
	GS.setf("rubao_amigo", true)
	await diz(M, "aisim")
	await M.desfecho("Correntão de volta", "O Rubão botou o correntão no pescoço, ajeitou o mullet e, de gratidão, fez um passinho exclusivo só pra você no meio da rua. Agora vocês são parceiros: quando alguém tentar te enrolar, ele chega pra dar a encarada.", {"moral": 10})
