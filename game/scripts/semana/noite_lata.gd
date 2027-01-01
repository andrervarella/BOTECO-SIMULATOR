extends RefCounted
## NOITE DA LATA (21/12/2026): o clímax jogável de domingo.
## O segredo do Beto: na final do truco de 1998, o Osvaldo apostou o BIGODE contra a Brasília amarela
## do Beto. Perdeu, disse que a carta tava marcada e fugiu pela porta dos fundos. O Beto esperou 28 anos.
## Pistas na semana: o Firmino conta a aposta (quarta+); o Genivaldo, bêbado, solta que o Beto também
## deve: apostou a mesma Brasília com o Firmino naquela noite e nunca entregou (quinta+, no bar).
## Também aqui: a bicicleta emprestada tem dono (domingo cedo), os áudios da ex do Adilson no zap
## e os epílogos de cada protagonista.

const Truco := preload("res://scripts/minigames/truco.gd")
const DP := preload("res://scripts/semana/despejo.gd")
const CARA := preload("res://scripts/semana/caramelo.gd")
const FAM := preload("res://scripts/semana/familia_tonhao.gd")

static func pistas() -> int: return int(GS.f("beto_pistas", 0))

# ------------------------------------------------------------------ pistas (opção extra na conversa)
static func pista_opcao(pid: String, map_id: String) -> Dictionary:
	var d: int = int(GS.f("dia", 2))
	if pid == "firmino" and d >= 3 and pistas() == 0:
		return {"t": "Perguntar por que o Beto tem tanta raiva do Osvaldo", "id": "pista_beto", "tag": "MISTÉRIO"}
	if pid == "genivaldo" and map_id == "bar" and d >= 4 and pistas() == 1:
		return {"t": "Pagar uma pro Genivaldo soltar a língua sobre o Beto (R$ 5)", "id": "pista_beto", "tag": "MISTÉRIO"}
	return {}

static func pista(S, M, pid: String) -> void:
	var me: String = GS.current
	if pid == "firmino":
		await M.say("firmino", "O Beto? Ah, minino... noventa e oito. Final do truco aqui no bar. O Osvaldo apostou o BIGODE contra a Brasília amarela do Beto. Perdeu, sô. Perdeu feio.")
		await M.say("firmino", "Aí falou que a carta tava marcada e saiu correndo pela porta dos fundos. Com o bigode. O Beto ficou com a navalha na mão e a cara no chão. Vinte e oito anos, uai.")
		GS.setf("beto_pistas", 1)
		await M.desfecho("O segredo do bigode", "Agora você sabe: o Beto não quer o bar. O Beto quer o BIGODE. O resto é desculpa com papel timbrado.", {"moral": 3}, "mistério do Beto", me)
	else:
		S._pagar(me, 5.0, "", "uma pro Genivaldo")
		await M.say("genivaldo", "Hic! Vou te contar uma que ninguém sabe... naquela mesma noite o Beto apostou a mesma Brasília com o Firmino. E perdeu. E nunca entregou. A Brasília tá lá na garagem dele até hoje, coberta com lona.")
		await M.say("genivaldo", "O Firmino nem lembra, coitado, daí. Ele lembra de mil novecentos e sessenta e dois inteirinho, mas de anteontem não. Hic! Não conta pra ninguém, piá. Conta pra todo mundo.")
		GS.setf("beto_pistas", 2)
		await M.desfecho("O calote da Brasília", "O Beto cobra bigode, mas deve uma Brasília. Guarda isso. Domingo à noite pode valer um bar.", {"resenha": 6}, "mistério do Beto", me)

# ------------------------------------------------------------------ a bicicleta tem dono (domingo cedo)
static func bicicleta(S, M) -> void:
	if GS.f("bike_dono_feito", false) or not GS.has("Bicicleta emprestada", "adilson"): return
	GS.setf("bike_dono_feito", true)
	await M.say("uelinton", "ADILSON! Essa bicicleta é MINHA! O Nelsinho 'pegou emprestado' na segunda e te alugou. Tô fazendo entrega A PÉ desde segunda! Perdi quatro quilos e dois clientes!")
	var c: int = await M.choose("adilson", "O Uélinton tá suado, bravo e segurando uma marmita fria.", [
		{"t": "Devolver e pedir desculpa"},
		{"t": "Propor sociedade: 'eu pedalo, você entrega'", "tag": "METE O LOUCO"}])
	if c == 0:
		GS.take("Bicicleta emprestada", "adilson")
		await M.desfecho("Devolvida (com pneu furado)", "O Adilson devolveu. O pneu tava furado, o banco torto e tinha um chiclete no guidão. O Uélinton saiu pedalando e chorando. De alegria ou de raiva, ninguém sabe.", {"honestidade": 12, "moral": 4}, "a bicicleta", "adilson")
	elif await S._check("adilson", "labia", 0.4, 0.08, "Sociedade das entregas"):
		GS.setf("bike_socio", true)
		await M.desfecho("Delivery Del Rey", "Sociedade fechada: o Adilson pedala, o Uélinton grita o endereço da garupa. É o delivery mais lento e mais barulhento do Brasil. Os clientes pedem só pra ver passar.", {"labia": 12, "malandragem": 8}, "a bicicleta", "adilson")
	else:
		GS.take("Bicicleta emprestada", "adilson")
		Sfx.play("fracasso", -2)
		await M.desfecho("Sócio de quê?", "O Uélinton pegou a bicicleta e uma das duas marmitas: a do Adilson. 'Sociedade é isso: eu fico com a minha parte.' Saiu pedalando e comendo.", {"labia": 3, "moral": -4}, "a bicicleta", "adilson")

# ------------------------------------------------------------------ a ex do Adilson no zap
const ROSI := {
	3: "[áudio de 4 minutos] Adilson, o cachorro sente tua falta. Mentira, ele nem lembra de você. Mas a pensão ele lembra.",
	4: "Vi que tu tá no bar todo dia. Pensão tu não paga, mas cerveja tu paga, né? Tá anotado. Print tirado.",
	5: "Soube que guincharam teu Del Rey. Tô rindo desde as sete da manhã. A vizinha também. Ela nem te conhece.",
	6: "Quem é essa tal de Sandra Furacão? Não que eu me importe. É só uma pergunta. Responde. RESPONDE.",
}
static func zap_rosi(MO, M = null) -> void:
	var d: int = int(GS.f("dia", 2))
	if not ROSI.has(d): return
	MO.zap_add("Rosimeire (ex do Adilson)", String(ROSI[d]))
	if M != null and not M.auto and int(GS.f("rosi_vista", 0)) < d and d in [2, 4, 6]:   # ela aparece em pessoa 3x, sem voz
		GS.setf("rosi_vista", d)
		Sfx.play("meme_grilo", -6)
		await M.say("rosi", String(ROSI[d]))

## Osvaldo raspado: troca o sprite de quem já está na tela (o retrato troca sozinho).
static func _troca_cara(M) -> void:
	var A = preload("res://scripts/actor.gd")
	var lista: Array = M.npcs.values()
	if M.player: lista.append(M.player)
	for a in lista:
		if is_instance_valid(a) and String(a.pid) == "osvaldo":
			a.sprite.sprite_frames = A._frames("osvaldo"); a.play_idle()


# ------------------------------------------------------------------ cena animada com os sprites
static func _R(x: float, y: float) -> Vector2: return preload("res://scripts/story.gd").R(x, y)

static func _anda(M, pid: String, de: Vector2, para: Vector2, spd := 80.0) -> void:
	if M.auto: return
	var a = M.add_npc(pid, de, "n")
	a.set_meta("cena", true)
	await a.walk_to(para, spd)

static func _pula(M, pid: String, vezes := 3) -> void:
	if M.auto or not M.npcs.has(pid): return
	var a: Node2D = M.npcs[pid]
	for i in vezes:
		var tw: Tween = M.create_tween()
		tw.tween_property(a, "position:y", a.position.y - 10.0, 0.09)
		tw.tween_property(a, "position:y", a.position.y, 0.09)
		await tw.finished

static func _foge(M, pid: String, para: Vector2) -> void:
	if M.auto or not M.npcs.has(pid): return
	await M.npcs[pid].walk_to(para, 190.0)
	M.remove_npc(pid)

# ------------------------------------------------------------------ o clímax
## Devolve se o bar ficou. Também marca se o Osvaldo perdeu o bigode.
static func noite(S, M) -> bool:
	var salvo: bool = DP.salvo()
	GS.setf("bigode_raspado", false)
	Sfx.music("truco")
	Sfx.play("porta", -4)
	await preload("res://scripts/semana/fila_lata.gd").palco(M)
	Freguesia.livra_balcao(M)
	await _anda(M, "beto", _R(128, 236), _R(112, 112), 70.0)
	if not M.auto and M.npc("beto") != null: preload("res://scripts/semana/beto_rondas.gd")._na_mao(M.npc("beto"), "letreiro")
	await M.narrate("Domingo, oito da noite. O Beto do Rolo entra no bar com uma calculadora de feira e o letreiro 'BETO CELULARES & CAPINHAS' debaixo do braço. O bairro inteiro tá de plateia.")
	await M.say("beto", "Boa noite, povo. Vim contar a lata. E vim buscar uma coisa que me devem desde mil novecentos e noventa e oito, porra!")
	# o último Dono do Pedaço: antes de contar, ele tenta levar no papo, na capinha e na navalha
	await Chefes.entrada(M, "beto")
	var bt: Dictionary = await M.run_minigame(load("res://scripts/donos/chefe_beto.gd").new())
	Chefes.sai(M); Sfx.music("truco")
	var abalado: bool = bt.get("win", false)
	GS.setf("beto_abalado", abalado)
	if abalado:
		GS.setf("lata_bar", DP.lata() + 30.0); GS.toast.emit("Caíram R$ 30,00 do bolso do Beto. Direto na lata.", "money"); Sfx.play("moedas", -2)
		await Chefes.vence(M, "beto", "osvaldo")
	else: GS.toast.emit("O Beto tá cheio de si: começa o truco na frente.", "loss")
	salvo = DP.salvo()
	if salvo:
		await M.say("beto", "Duzentos e... duzentos e quarenta... duzentos e cinquenta... Deu. DEU, desgraça. Tinha até figurinha da Copa aqui dentro, porra, meu!")
	else:
		GS.toast.emit("Na lata: %s. Faltou %s." % [GS.brl(DP.lata()), GS.brl(DP.falta())], "loss")
		await M.say("beto", "Faltou dinheiro nessa lata, Osvaldo. Tem mais figurinha que nota, véio. O bar é meu. A não ser que...")
	if pistas() >= 1:
		await M.say("osvaldo", "Eu sabia que essa história ia voltar. Fala logo, Beto. É o bigode, né?")
	await M.say("beto", "É o BIGODE! Final do truco de noventa e oito! Tu apostou e perdeu! Falou que a carta tava marcada e fugiu pela porta dos fundos! VINTE E OITO ANOS eu espero esse bigode!")
	var opts: Array = []
	if salvo:
		opts.append({"t": "Aceitar a revanche: truco valendo o bigode", "id": "truco", "tag": "METE O LOUCO"})
		opts.append({"t": "Recusar: 'bigode não se aposta duas vezes'", "id": "recusa"})
	else:
		opts.append({"t": "Raspar o bigode aqui, na frente de todo mundo (o bar fica)", "id": "raspa"})
		opts.append({"t": "Revanche no truco: valendo o bar E o bigode", "id": "truco", "tag": "METE O LOUCO"})
		opts.append({"t": "Entregar a chave do bar", "id": "chave"})
	if pistas() >= 2:
		opts.insert(0, {"t": "Jogar na cara: 'e a Brasília que tu deve pro Firmino?'", "id": "brasilia", "tag": "BOMBA"})
	if CARA.tem_pergunta(): opts.insert(randi() % (opts.size() + 1), {"t": "Perguntar pro Beto de quem é o bar no papel", "id": "dono"})
	var id: String = String(opts[await M.choose("osvaldo", "O bar ficou em silêncio. Até o freezer parou de fazer barulho pra ouvir.", opts)].get("id", ""))
	match id:
		"dono":
			await CARA.dono(S, M)
			salvo = true
		"brasilia":
			await M.say("osvaldo", "Tu quer meu bigode? Então cadê a BRASÍLIA que tu apostou com o Firmino naquela mesma noite, caloteiro?")
			await M.say("firmino", "A BRASÍLIA! É MINHA, UAI! Eu lembrei agora! Amarela, banco de couro, cheiro de cigarro! MINHA!")
			Sfx.play("meme_boom", -4)
			M.shake(6.0, 0.4)
			await _pula(M, "firmino", 4)
			Sfx.play("cadeira", -4)
			await _foge(M, "beto", _R(20, 110))
			GS.setf("brasilia_firmino", true)
			await M.desfecho("A noite da Brasília", "O Firmino subiu na cadeira, a cadeira quebrou, o bar inteiro gritou 'CALOTEIRO'. O Beto saiu correndo pela porta dos fundos, a mesma de 98, e esqueceu o letreiro. O Osvaldo pendurou o letreiro no banheiro. O Firmino ganhou a chave da Brasília.", {"resenha": 20, "moral": 10}, "noite da lata", "osvaldo")
			salvo = true
		"recusa":
			await M.say("osvaldo", "Bigode não se aposta duas vezes, Beto. Isso aqui é patrimônio do bairro.")
			if M.npcs.has("beto") and not M.auto: await M.npcs["beto"].walk_to(_R(128, 236), 45.0)
			await _anda(M, "fiado", _R(150, 236), _R(136, 236), 50.0)
			Sfx.play("latido", -4)
			if not M.auto: M.remove_npc("beto")
			await M.desfecho("O bar ficou (o bigode também)", "O Beto saiu chorando, com o letreiro debaixo do braço. O Fiado fez xixi no letreiro na saída. O bairro considerou isso o voto final.", {"pulso": 10, "moral": 6}, "noite da lata", "osvaldo")
		"raspa":
			GS.setf("bigode_raspado", true); _troca_cara(M)
			await _anda(M, "genivaldo", _R(60, 210), _R(92, 122), 70.0)
			Sfx.play("meme_trombone", -4)
			for i in 3:
				M.shake(2.0, 0.15); Sfx.play("meme_scratch", -10)
				if not M.auto: await M.wait(0.35)
			await M.desfecho("A raspagem do século", "O Genivaldo segurou a bacia. O Naldo tocou marcha fúnebre no cavaquinho. O Beto raspou devagar, chorando, filmando e narrando. O Osvaldo sem bigode parece um bebê de 58 anos. Mas o bar ficou.", {"moral": 12, "resenha": 8}, "noite da lata", "osvaldo")
			salvo = true
		"truco":
			await M.say("firmino", "Eu dou as cartas, sô! E dessa vez ninguém marca nada, que eu tô de olho. De um olho só, mas tô.")
			var tr = Truco.new(4, false, "O BIGODE" if salvo else "O BAR E O BIGODE")
			tr.score = [1, 0] if abalado else [0, 1]      # quem ganhou a encarada larga com um ponto
			var r: Dictionary = await M.run_minigame(tr)
			if r.get("win", false):
				Sfx.play("vitoria", -2)
				await _pula(M, "firmino", 2)
				await M.desfecho("Revanche de 98", "O Osvaldo gritou o último TRUCO tão alto que o letreiro do Beto caiu e quebrou. O Beto pagou a aposta dele: raspou a sobrancelha. As duas. O bairro tirou foto. A foto tá no grupo.", {"resenha": 20, "moral": 8}, "noite da lata", "osvaldo")
				salvo = true
			else:
				GS.setf("bigode_raspado", true); _troca_cara(M)
				Sfx.play("fracasso", -2)
				if salvo:
					await M.desfecho("Perdeu de novo", "Vinte e oito anos depois, o Osvaldo perdeu de novo. Dessa vez não deu pra fugir: o Gumercindo segurou a porta dos fundos. Bigode raspado. Pelo menos o bar ficou.", {"resenha": 6, "moral": 4}, "noite da lata", "osvaldo")
				else:
					await M.desfecho("A noite do duplo", "Perdeu o bar E o bigode na mesma noite. O bairro chama de 'a noite do duplo'. O Beto pendurou o bigode num quadro, do lado do alvará.", {"moral": -4}, "noite da lata", "osvaldo")
		_:
			await M.desfecho("A chave", "O Osvaldo entregou a chave, o avental e um copo que era dele desde 1989. O Beto tentou abraçar. O Osvaldo não deixou.", {"moral": -2}, "noite da lata", "osvaldo")
			salvo = false
	if id != "dono": await passado(S, M, salvo)
	return salvo

# ------------------------------------------------------------------ por que o Beto odeia o bar (31/12)
## Em 98 o Beto tinha dezenove anos e lavava copo aqui. O Osvaldo perdeu o truco, gritou "carta marcada", fugiu e, no outro dia, botou ele pra fora.
## Duas saídas, nenhuma marcada como certa: a cadeira ou o microfone. Muda o epílogo.
static func passado(_S, M, salvo: bool) -> void:
	if not M.auto:
		await M.fade_out(); Sfx.music("sofrencia")
		for k in M.npcs.keys(): if not k in ["osvaldo", "genivaldo"]: M.remove_npc(k)      # quase vazio: sobrou o Genivaldo, claro
		Freguesia.fecha(M)
		await M.fade_in()
	await M.narrate("Dez e meia. O bar quase vazio. O Beto volta pela porta dos fundos, sem calculadora e sem pressa.")
	await _anda(M, "beto", _R(128, 236), _R(112, 118), 45.0)
	await M.say("beto", "Eu lavava copo aqui, Osvaldo. Tinha dezenove anos. Minha mãe fritava pastel ali atrás.")
	await M.say("beto", "Tu gritou que eu marcava carta e fugiu. No outro dia, me botou pra fora na frente do bairro inteiro. Eu não tinha marcado nada, meu.")
	await M.say("osvaldo", "Eu sei, Beto. Quem fugiu fui eu. Era mais fácil te chamar de ladrão do que perder o bigode.")
	var c: int = await M.choose("osvaldo", "O Beto tá em pé, no mesmo lugar de noventa e oito. O microfone do Bira ficou ligado em cima da mesa.", [
		{"t": "Puxar uma cadeira pra ele"}, {"t": "Pegar o microfone e contar isso pro bairro inteiro"}])
	GS.setf("beto_fim", "cadeira" if c == 0 else "microfone")
	if c == 0:
		await M.say("beto", "Tá frio esse pastel. Tá igualzinho o da minha mãe, porra.")
		await M.desfecho("A cadeira do Beto", "O Beto sentou, comeu três pastéis e chorou em dois. Pagou com capinha." + (" Toda terça ele lava os copos. Ninguém pode elogiar, senão ele cobra." if salvo else " O bar continua dele no papel. Mas ele deixou uma mesa pro povo, sem cobrar. Quase sem cobrar."), {"moral": 14, "paciencia": 10}, "noite da lata", "osvaldo")
	else:
		await M.say("beto", "Pode rir. Eu já fui embora daqui uma vez. Sei o caminho.")
		GS.add_money(40.0, "osvaldo", "o bairro voltou pra ouvir de novo")
		await M.desfecho("Ao vivo na Bira FM", "O terror do comércio lavava copo de avental florido. O bairro riu até segunda, voltou pra ouvir de novo e deixou R$ 40,00. " + ("O Beto saiu devagar, pela porta da frente. Dessa vez ninguém correu." if salvo else "O Beto ficou no balcão, que agora é dele, lavando o mesmo copo até de manhã."), {"resenha": 16, "pulso": 6, "moral": -4}, "noite da lata", "osvaldo")

# ------------------------------------------------------------------ epílogos
static func epilogos(S, M) -> void:
	var a := "ADILSON: "
	if GS.f("sandra_ok", false): a += "a Sandra virou namorada oficial e agora anda no Del Rey %s. " % ("buzinando sozinho" if not GS.f("dr_guinchado", false) else "que voltou do pátio com adesivo de 'RECOLHIDO'")
	else: a += "a Sandra dança com o Gumercindo, mas guardou o número do Adilson 'pra caso de emergência de flashback'. "
	a += "A Rosimeire viu tudo pelo status e mandou um áudio de seis minutos. Ele ouviu em 2x. Ainda foi longo."
	if GS.f("bike_socio", false): a += " O delivery de bicicleta com o Uélinton já tem até slogan: 'chega frio, mas chega rindo'."
	await M.narrate(a)
	await M.narrate(FAM.epilogo())
	var o := "OSVALDO: "
	if not GS.f("bar_salvo", true):
		o += ("sem bar e sem bigode, virou 'consultor' da Beto Celulares. Consultoria: ficar na porta dizendo 'aqui era melhor'. O movimento dobrou." if GS.f("bigode_raspado", false)
			else "virou 'consultor' da Beto Celulares. Fica no balcão, de bigode penteado, vendendo capinha fiado. O Beto já perdeu R$ 300 em capinha pendurada.")
	elif GS.f("bigode_raspado", false): o += "o bigode voltou a crescer em três semanas, mais ralo e mais branco. Ele diz que agora é 'bigode de vitória'. Ninguém contesta, por medo."
	elif GS.f("brasilia_firmino", false): o += "o bigode ficou, o Firmino ganhou a Brasília e agora leva o Osvaldo pra pescar todo domingo. Andam a 20 por hora. Chegam na segunda."
	else: o += "o bigode continua intacto, penteado com pente de bolso toda manhã, na frente do espelho do banheiro, onde agora mora o letreiro do Beto."
	if GS.f("dono_bairro", false): o = CARA.EPILOGO
	await M.narrate(o)
	match String(GS.f("beto_fim", "")):
		"cadeira": await M.narrate("BETO: fechou a loja às terças. Diz que é balanço. É copo. O bairro inteiro sabe e ninguém fala, porque ele lava bem.")
		"microfone" when not GS.f("bar_salvo", true): await M.narrate("BETO: ficou com o ponto e pendurou um banco na porta: 'RESERVADO PRA QUEM FOI MANDADO EMBORA'. O primeiro a sentar foi o Osvaldo.")
		"microfone": await M.narrate("BETO: abriu outra loja, bem em frente ao bar. Na porta tem um banco com a placa 'RESERVADO PRA QUEM FOI MANDADO EMBORA'. Vive cheio.")
	var fe: String = preload("res://scripts/semana/gags.gd").epilogo()
	if fe != "": await M.narrate(fe)
