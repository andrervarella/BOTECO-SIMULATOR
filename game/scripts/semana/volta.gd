extends RefCounted
## A ESCOLHA QUE VOLTA (23/12/2026): o que você faz num dia bate na porta em outro.
## Cada retorno tem gatilho, dia, turno, quem vem cobrar, duas saídas e dois desfechos prontos.
## No máximo um por turno. Se o dia já tem Dominó naquele turno, espera o próximo dia livre.
## Desfecho: [título, texto, aspectos, dinheiro, lata]. O dinheiro vai pro personagem do turno.

const P := preload("res://scripts/semana/palco.gd")
const DP := preload("res://scripts/semana/despejo.gd")
const AB := preload("res://scripts/semana/abertura.gd")
const HORA := {"adilson": 0, "tonhao": 1, "osvaldo": 2}

## espera = quantos dias depois; turno = 0 manhã, 1 tarde, 2 noite, -1 = no turno de quem aprontou
const L := {
	"advogado": {"espera": 0, "turno": 1, "pid": "beto", "lembra": "Ontem você enrolou o Beto. Ele prometeu voltar com advogado.",
		"fala": "Trouxe meu cunhado, Tonhão. Ele é advogado. De galinha, mas é advogado. Já ganhou causa contra raposa, véio!",
		"cena": "O cunhado abre a pasta. Dentro tem uma marmita e um diploma por correspondência.",
		"ops": [["Assinar o acordo: revisão de graça pro Beto", ""], ["Exigir ver a galinha", "DUVIDO!"]],
		"res": [["Acordo de galinheiro", "O acordo tem três cláusulas e uma receita de canja. O Beto saiu vitorioso e deixou dez reais de gorjeta sem querer.", {"honestidade": 12, "moral": 4}, 10.0, 0.0],
			["A testemunha cacarejou", "Ele tinha trazido a galinha. Ela depôs contra o Beto. O cunhado cobrou os honorários dele em milho.", {"marra": 12, "labia": 8}, 0.0, 0.0]]},
	"primo": {"espera": 0, "turno": 1, "pid": "beto", "lembra": "Ontem você foi honesto com o Beto. Ele tem onze primos.",
		"fala": "Tonhão! Falei bem de tu pros meus primos. São onze. Vieram os onze, porra!",
		"cena": "Onze homens com a mesma cara do Beto fazem fila na porta. Só um deles tem carro.",
		"ops": [["Atender o primo que tem carro (R$ 25)", ""], ["Cobrar consulta dos onze", "METE O LOUCO"]],
		"res": [["Primo é primo", "Carro pronto, vinte e cinco no bolso. Os outros dez ficaram pra ver. Aplaudiram a troca de óleo.", {"honestidade": 10, "gambiarra": 8}, 25.0, 0.0],
			["Consulta coletiva", "Onze consultas a três reais. Você botou o ouvido em dez barrigas e disse que era a correia. Todos concordaram.", {"labia": 12, "honestidade": -6}, 33.0, 0.0]]},
	"jurema": {"espera": 0, "dia": 4, "turno": 0, "pid": "jurema", "lembra": "Na segunda você pegou a bicicleta da sogra do Nelsinho.",
		"fala": "Oxe! É TU que tá com a minha bicicreta? Vôte! Eu nem SEI andar de bicicreta, hômi! Aquele meu genro é um cabra safado, um sem-vergonha da molesta!",
		"cena": "Se a magrela não é da Dona Jurema, de quem é? O Nelsinho tá atravessando a rua agachado.",
		"ops": [["Mostrar pra ela onde o Nelsinho tá escondido", "BOTA PILHA"], ["Jurar que o Nelsinho é um bom rapaz", ""]],
		"res": [["Entregue pela sogra", "A Dona Jurema acertou o chinelo de longe, sem olhar. Olimpíada perdeu um talento. Ela te deu dez reais pela informação.", {"malandragem": 10, "moral": 3}, 10.0, 0.0],
			["Mentira de amigo", "A Dona Jurema riu tanto que teve que sentar. Faz quarenta anos que ela não ri. O Nelsinho te deve uma, e o Nelsinho nunca paga.", {"labia": 10, "honestidade": -4}, 0.0, 0.0]]},
	"cliente_bom": {"espera": 2, "turno": 2, "pid": "*", "lembra": "O Tonhão consertou direito o carro dele. Agora ele tá no teu bar.",
		"fala": "Seu Osvaldo! O carro tá andando! O TONHÃO CONSERTOU! Bota uma pra mim e uma pra lata!",
		"cena": "O bar inteiro para de beber. Carro que sai andando da Deus Dará é notícia.",
		"ops": [["Passar a lata enquanto ele tá emocionado", ""], ["Botar o carro na porta e cobrar foto", "METE O LOUCO"]],
		"res": [["Emoção na lata", "Ele botou quinze e chorou. O Tonhão viu do canto e chorou também. O Genivaldo já tava chorando antes.", {"negociacao": 10, "moral": 5}, 0.0, 15.0],
			["Ponto turístico", "Dois reais a foto com o carro que o Tonhão consertou. Teve fila. O Expedito cobriu ao vivo. Tudo pra lata.", {"resenha": 14}, 0.0, 18.0]]},
	"cliente_mau": {"espera": 2, "turno": 2, "pid": "*", "lembra": "O Tonhão passou a perna nele na oficina. Agora ele tá no teu bar.",
		"fala": "Boa noite, Osvaldo. Hoje é tudo na conta do Tonhão. Ele me deve um carro andando.",
		"cena": "O Tonhão se abaixa atrás do freezer. O freezer é menor que o Tonhão.",
		"ops": [["Servir e anotar tudo pro Tonhão", "BOTA PILHA"], ["Defender o Tonhão: 'aqui cada um paga o seu'", ""]],
		"res": [["Conta de oficina", "Quatro geladas e um torresmo na conta do Tonhão. Ele pagou na hora, só pra ninguém ler em voz alta.", {"negociacao": 12, "moral": -3}, 18.0, 0.0],
			["Amigo é pra essas coisas", "O freguês foi beber no Juvenal. O Tonhão saiu de trás do freezer e te abraçou com as costas geladas. Botou cinco na lata.", {"moral": 8, "pulso": 4}, 0.0, 5.0]]},
	"capacete": {"espera": 1, "turno": 2, "pid": "*", "lembra": "Ontem você varreu ele do bar.",
		"fala": "Boa noite, Osvaldo! Hoje eu vim preparado!",
		"cena": "Ele entrou com uma panela na cabeça, o cabo virado pra trás e uma almofada amarrada na bunda.",
		"ops": [["Buscar a vassoura de novo. Agora é honra.", "METE O LOUCO"], ["Cobrar aluguel da panela, que é do bar", ""]],
		"res": [["Som de sino", "A vassoura bateu na panela e deu um dó maior. O bar pediu bis. Virou atração: ele volta amanhã com um tamborim.", {"pulso": 10, "resenha": 10}, 0.0, 6.0],
			["Aluguel de utensílio", "A panela era do bar mesmo. Tinha até feijão. Ele pagou oito de aluguel e lavou a louça.", {"negociacao": 12}, 8.0, 0.0]]},
	"zizico": {"espera": 1, "turno": 2, "pid": "dico", "lembra": "Alguém pendurou um pão com mortadela no teu nome na vendinha.",
		"fala": "Égua, Osvaldo! Tu tá me devendo um pão com mortadela, macho. Vim cobrar.",
		"cena": "O Osvaldo, sendo cobrado por fiado, no próprio bar. O Firmino chamou os outros pra assistir.",
		"ops": [["Dizer a frase: 'fiado só amanhã'", "DUVIDO!"], ["Pagar os seis reais na frente de todo mundo", ""]],
		"res": [["Provou do próprio veneno", "O Zizico olhou a placa na parede, leu duas vezes e foi embora confuso. Volta amanhã. E amanhã a placa ainda vai estar lá.", {"pulso": 12, "resenha": 6}, 0.0, 0.0],
			["O dia em que o Osvaldo pagou", "O bar levantou e aplaudiu de pé. Três caloteiros se emocionaram e botaram dinheiro na lata. Pouco, mas botaram.", {"honestidade": 10, "moral": 6}, -6.0, 14.0]]},
	"metro": {"espera": 1, "turno": -1, "pid": "expedito", "lembra": "Você deu entrevista de secretário e prometeu metrô.",
		"fala": "Secretário! O povo quer saber: cadê o metrô? A Dona Cotinha já comprou o bilhete!",
		"cena": "Tem seis pessoas esperando o metrô no ponto de ônibus. Uma trouxe cadeira.",
		"ops": [["Inaugurar um buraco", "METE O LOUCO"], ["Confessar que não é secretário de nada", ""]],
		"res": [["Estação Buraco", "Você cortou a fita de um buraco que já existia. Foi a única obra entregue no ano. Te deram cinco reais de 'passagem'.", {"labia": 12, "honestidade": -6}, 5.0, 0.0],
			["Exonerado", "O povo aceitou bem. Disseram que você mentiu menos que o secretário de verdade. Pediram pra você continuar.", {"honestidade": 12, "moral": 5}, 0.0, 0.0]]},
	"craque": {"espera": 1, "turno": -1, "pid": "lourival", "lembra": "Você narrou um gol que não existiu.",
		"fala": "Bah, eu procurei a noite inteira quem fez aquele golaço. Tu tava lá, tchê. Me diz o nome do guri!",
		"cena": "O Seu Lourival tem um contrato na mão. É um guardanapo.",
		"ops": [["Dizer que foi você", "METE O LOUCO"], ["Dizer que foi o Genivaldo", "BOTA PILHA"]],
		"res": [["Craque de rádio", "Contratado. Luvas: dez reais e um par de meias. Uma meia. O exame médico foi ele olhar pra tua barriga e suspirar.", {"coragem": 10, "marra": 6}, 10.0, 0.0],
			["Reforço de peso", "O Genivaldo assinou o guardanapo e depois limpou a boca nele. O contrato foi rescindido por manchas.", {"malandragem": 12}, 0.0, 0.0]]},
	"contapref": {"espera": 1, "turno": 2, "pid": "prefeito", "lembra": "O Tonhão pendurou cerveja na conta da prefeitura.",
		"fala": "Meu povo! Eu soube que a prefeitura tem conta neste bar. Vim usar!",
		"cena": "Ele sentou, abriu um santinho e perguntou se a prefeitura tem limite.",
		"ops": [["Servir e anotar: 'vence no próximo mandato'", ""], ["Cobrar a conta toda, com juros de obra pública", "DUVIDO!"]],
		"res": [["Restos a pagar", "Ele bebeu três e prometeu uma ponte. O bar encheu pra ver político bebendo fiado. Vendeu bem.", {"paciencia": 10}, 14.0, 0.0],
			["Superfaturado", "Uma cerveja: noventa reais. Ele achou normal e pagou doze de entrada. O resto ele licitou.", {"negociacao": 14}, 12.0, 0.0]]},
	"multa": {"espera": 1, "turno": -1, "pid": "beto", "lembra": "Você comprou a caminhonete do Beto por um e vinte.",
		"fala": "Parabéns, dono! Chegou a multa da TUA caminhonete. E o IPVA. E a cartinha do guincho, porra!",
		"cena": "O documento é de 1987. A foto do motorista é o Beto com cabelo.",
		"ops": [["Vender de volta por dois reais", "METE O LOUCO"], ["Pagar a multa de cinco reais e ficar com a glória", ""]],
		"res": [["Lucro de oitenta centavos", "O Beto comprou de volta sem perceber que tinha perdido. É a primeira vez que alguém dá volta no Beto. Teve gente que filmou.", {"malandragem": 14, "labia": 8}, 0.8, 0.0],
			["Dono de caminhonete", "A caminhonete é tua: sem motor, sem banco e com uma galinha morando dentro. A galinha é advogada.", {"moral": 6}, -5.0, 0.0]]},
	"cartas": {"espera": 1, "turno": -1, "pid": "firmino", "lembra": "O Firmino correu do teu seis de mentira.",
		"fala": "Minino, eu num dormi. Fiquei pensando naquele seis. Ocê tinha as carta, num tinha?",
		"cena": "Ele tá com olheira, o chapéu torto e o baralho inteiro na mão.",
		"ops": [["Contar que era o cardápio", ""], ["Jurar que tinha zap, sete copas e espadilha", "METE O LOUCO"]],
		"res": [["Cardápio de seis", "O Firmino ficou um minuto calado. Depois riu até cair a dentadura. Te deu cinco reais e a bênção.", {"honestidade": 10, "moral": 6}, 5.0, 0.0],
			["Lenda do truco", "Ele tirou o chapéu e saiu contando pra todo mundo. Agora são quatro zaps e um relâmpago. Ninguém mais aposta contra você.", {"labia": 10, "resenha": 10}, 0.0, 0.0]]},
}
const LOUCO := {"vendinha": "zizico", "exp_menu": "metro", "bira_menu": "craque", "bar_tonhao": "contapref"}

static func dia() -> int: return int(GS.f("dia", 2))
static func fila() -> Array: return GS.f("voltas", [])

static func agenda_louco(key: String, me: String) -> void:
	if LOUCO.has(key): agenda(String(LOUCO[key]), {"eu": me})

## Marca um retorno. Cada um acontece uma vez só por semana.
static func agenda(id: String, extra := {}) -> void:
	if not L.has(id) or bool(GS.f("volta_" + id, false)): return
	if id == "cliente_bom" and bool(GS.f("volta_cliente_mau", false)): return
	if id == "cliente_mau" and bool(GS.f("volta_cliente_bom", false)): return
	var c: Dictionary = L[id]
	var d: int = int(c.get("dia", dia() + int(c["espera"])))
	var t: int = int(c["turno"])
	if t < 0: t = int(HORA.get(extra.get("eu", GS.current), 0))
	if d > 7: return
	GS.setf("volta_" + id, true)
	var F: Array = fila().duplicate(true)
	F.append({"id": id, "dia": d, "turno": t, "pid": extra.get("pid", c["pid"])})
	GS.setf("voltas", F)

## Terça cedo: o que você fez no primeiro dia entra na fila.
static func do_primeiro_dia() -> void:
	if GS.f("beto_honesto", false): agenda("primo")
	elif GS.f("beto_desconfiado", false) or GS.f("beto_levou", false): agenda("advogado")
	if GS.has("Bicicleta emprestada", "adilson"): agenda("jurema")

## Chamado na abertura do turno: vê se alguém veio cobrar.
static func cobra(S, M, t: int) -> void:
	var F: Array = fila().duplicate(true)
	for i in F.size():
		var v: Dictionary = F[i]
		if int(v["turno"]) != t or int(v["dia"]) > dia(): continue
		var pid: String = String(v["pid"])
		if not AB.aparece(pid): continue
		if pid == GS.current: F.remove_at(i); GS.setf("voltas", F); return
		F.remove_at(i); GS.setf("voltas", F)
		GS.setf("voltas_feitas", int(GS.f("voltas_feitas", 0)) + 1)
		await _cena(S, M, String(v["id"]), pid)
		return

static func _cena(S, M, id: String, pid: String) -> void:
	var c: Dictionary = L[id]
	var me: String = GS.current
	M._banner("LEMBRA DISSO?", String(c["lembra"]))
	if M.auto: print("  VOLTA: ", id)
	else: await M.wait(2.2)
	var ja: bool = M.npc(pid) != null
	var casa := Vector2.ZERO
	var a = null
	if P.liga(M):
		if M.map_id != "rua":   # vem pro meio do salão: na porta a caixa de fala tapava todo mundo
			await P.vai(M.player, P.R(142, 138), 110.0); M.player.face("s")
		var ao_lado: Vector2 = M.player.global_position + Vector2(52, 4)
		if ja: casa = M.npc(pid).global_position
		var de: Vector2 = casa if ja else (P.saida(M, M.player) if M.map_id == "rua" else P.R(128, 250))
		a = await P.entra(M, pid, de, ao_lado, 110.0)
		P.vira(a, M.player); P.vira(M.player, a)
		if id == "capacete":
			Sfx.play("meme_bonk", -4); await P.pula(a, 1)
		if id == "jurema":
			Sfx.play("meme_apito", -4); M.shake(4, 0.3); await P.pula(a, 2)
	await M.say(pid, String(c["fala"]))
	await M.narrate(String(c["cena"]))
	var opts: Array = []
	for o in c["ops"]:
		var d := {"t": String(o[0])}
		if String(o[1]) != "": d["tag"] = String(o[1])
		opts.append(d)
	var k: int = await M.choose(me, "E agora?", opts)
	if P.liga(M):
		if id == "jurema" and k == 0:
			Sfx.play("desliza", -4)
			await P.joga(M, "chinelo", a.global_position + Vector2(0, -44), a.global_position + Vector2(300, -10), 90.0, 0.7, 22.0, false, 3.0)
			Sfx.play("meme_bonk", -2)
		elif id == "capacete" and k == 0:
			await P.joga(M, "vassoura", M.player.global_position + Vector2(0, -40), a.global_position + Vector2(0, -54), 20.0, 0.25, 34.0)
			Sfx.play("meme_bonk", 0); await P.treme(a, 0.6)
		else: await P.pula(a, 1, 8.0)
	var r: Array = c["res"][k]
	if float(r[3]) != 0.0: GS.add_money(float(r[3]), me, "voltou pra você")
	if float(r[4]) > 0.0:
		GS.setf("lata_bar", DP.lata() + float(r[4]))
		GS.toast.emit("+%s na lata. %s" % [GS.brl(float(r[4])), DP.barra()], "xp")
	await M.desfecho(String(r[0]), String(r[1]), r[2], "a escolha que voltou", me)
	if a != null and is_instance_valid(a):
		if ja: P.vai(a, casa, 110.0)
		else:
			await P.vai(a, P.saida(M, a) if M.map_id == "rua" else P.R(128, 256), 150.0)
			M.remove_npc(pid)

# ------------------------------------------------------------------ SEXTA: o Fiado foge com a lata
## O susto da semana: a lata quase cheia sai correndo na boca do cachorro. Dá pra salvar quase tudo.
static func lata_roubada(S, M) -> void:
	if GS.f("lata_roubada", false) or DP.lata() < 60.0: return
	GS.setf("lata_roubada", true)
	var tem: float = DP.lata()
	var leva: float = snappedf(clampf(tem * 0.3, 20.0, 60.0), 1.0)
	var f = null
	if P.liga(M):
		await P.vai(M.player, P.R(142, 138), 110.0)
		var lt: Vector2 = P.R(66, 138)
		f = await P.entra(M, "fiado", P.R(128, 250), lt, 170.0)
		P.grita(M, f, "...", 0.6)
		await M.wait(0.6)
		Sfx.play("latido", -2)
		f.set_meta("cena", true)
		P.grita(M, M.player, "A LATA!", 1.2, Color("ff9d6b"))
		M.shake(5, 0.4)
		for pt in [P.R(140, 140), P.R(60, 215)]: await P.vai(f, pt, 200.0)
	await M.narrate("O FIADO PEGOU A LATA! A lata passou a semana do lado da estufa e pegou cheiro de linguiça. Agora ele tá dando volta no bar com ela na boca.")
	var opts := [
		{"t": "Correr atrás dele", "tag": "METE O LOUCO"},
		{"t": "Trocar por um espeto de linguiça (R$ 8)"}]
	var c: int = await M.choose("osvaldo", "Tem %s aí dentro. E o cachorro tá olhando pra porta." % GS.brl(tem), opts)
	var perde := leva
	if c == 0:
		var pegou: bool = await S._check("osvaldo", "pulso", 0.42, 0.1, "Pegar o Fiado")
		if f != null and is_instance_valid(f):
			var meu: Vector2 = M.player.global_position
			for pt in [P.R(210, 225), P.R(150, 140), P.R(60, 140), P.R(128, 215)]:
				P.vai(f, pt, 185.0); await P.vai(M.player, pt + Vector2(26, 0), 170.0)
			if pegou: Sfx.play("latido", -4); await P.pula(M.player, 2)
			else:
				await P.tomba(M.player); await P.vai(f, P.R(128, 256), 200.0); await P.levanta(M.player)
			await P.vai(M.player, meu, 120.0)
		if pegou:
			perde = 0.0
			await M.desfecho("Mergulho no caramelo", "O Osvaldo voou por cima da sinuca e pousou abraçado com o cachorro e com a lata. Não caiu nem uma moeda. Caiu o Osvaldo.", {"pulso": 14, "moral": 5}, "a lata", "osvaldo")
		else:
			await M.desfecho("Driblado por um vira-lata", "A lata voltou. Com marca de dente e %s a menos. O Fiado jura que já tava assim." % GS.brl(leva), {"pulso": 4, "moral": -4}, "a lata", "osvaldo")
	else:
		GS.add_money(-8.0, "osvaldo", "linguiça do Fiado")
		perde = snappedf(leva * 0.35, 1.0)
		await M.desfecho("Resgate com linguiça", "Ele soltou a lata, pegou a linguiça e ainda ficou com %s de troco. Cachorro de boteco aprende rápido." % GS.brl(perde), {"negociacao": 10}, "a lata", "osvaldo")
	if perde > 0.0:
		GS.setf("lata_bar", maxf(0.0, DP.lata() - perde))
		GS.toast.emit("-%s da lata. %s." % [GS.brl(perde), DP.barra()], "loss")
	if f != null and is_instance_valid(f): M.remove_npc("fiado")
