extends RefCounted
## TIOZADA DA RUA (20/12/2026) — dois personagens originais criados a partir da pesquisa de humor
## (docs/pesquisa-humor/). Nada de pessoa real: só o jeito de falar e o tipo de situação.
##
## SEU DIRCEU — o tiozão da rua. Caipira do interior que veio parar no bairro, boné de distribuidora,
##   camisa listrada aberta, corrente, óculos na ponta do nariz, molho de chave no cinto. Sabe tudo,
##   conserta tudo na gambiarra, conta vantagem do tempo dele e dá sermão em quem não é filho dele.
##   Cenas: "Ilumina aqui, rapaz!" (dia 2+), "Negócio de tiozão" (dia 4+), sermão da madrugada (manhã
##   depois de beber), e o "no meu tempo" nas outras vezes.
## CÍCERO DIFERENCIADO — vaqueiro nordestino aposentado que vende espetinho na barraca da praça. Eufórico,
##   ri alto, come coisa absurda jurando que gosta e conta vantagem de coisa simples.
##   Cenas: "Espeto do Capeta" (dia 3+), "Caranguejo de bueiro" (dia 4+).
## Cada cena tem os dois desfechos prontos, sempre pastelão. Falas só escritas até a voz ser aprovada.

const DP := preload("res://scripts/semana/despejo.gd")
const CT := preload("res://scripts/semana/catacao.gd")
const POS_DIRCEU := Vector2(1800, 396)
const POS_CICERO := Vector2(1868, 650)   # do lado da barraca (antiga brasa do Severino)
const CORAGEM := {"adilson": "coragem", "tonhao": "marra", "osvaldo": "pulso"}
const MAO := {"adilson": "coragem", "tonhao": "gambiarra", "osvaldo": "paciencia"}

const NO_MEU_TEMPO := [
	"No meu tempo eu apontava lápis com facão. O meu, o da turma inteira e o da professora.",
	"Já te contei que minha mochila era saco de arroz? Passei de ano assim. Duas vezes no mesmo ano, mas passei.",
	"Isso de GPS é pra enganar besta. Eu me guio pelo cheiro da padaria. Nunca me perdi, só demorei.",
	"No meu tempo o carro ia na fé e na fita isolante. Hoje o carro apita se você esquece o cinto. Frescura.",
	"Celular? No meu tempo pra falar com alguém você ia até a casa da pessoa. E ela fingia que não tava.",
]

static func _nome(pid: String) -> String:
	return String(GS.NAMES.get(pid, pid)).split(" ")[0]

# ================================================================== SEU DIRCEU
static func dirceu(S, M) -> void:
	var me: String = GS.current
	var d: int = int(GS.f("dia", 2))
	var t: int = int(GS.f("turno", 0))
	if not GS.f("dirceu_conhece", false):
		GS.setf("dirceu_conhece", true)
		await M.say("dirceu", "Ô rapaz! Chega aí, senta aí. Eu sou o Dirceu. Moro aqui faz trinta anos e conserto tudo nessa rua. O que eu não conserto, eu explico por que não tem conserto.", "intro")
		var a: String = await S._menu(me, "O tiozão estendeu a mão. Ela tem graxa, cheiro de café e um band-aid de 1998.", [
			{"t": "Benção, Seu Dirceu.", "id": "bencao"},
			{"t": "Pedir a benção E vinte conto emprestado", "id": "louco", "tag": "METE O LOUCO"},
			{"t": "Só acenar e seguir.", "id": "nada"}])
		match a:
			"bencao":
				await M.desfecho("Moleque educado", "O Dirceu ficou tão emocionado que contou a vida inteira dele. Levou quarenta minutos. O casamento dele durou menos.", {"moral": 4})
			"louco":
				if S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Benção com juros"):
					GS.add_money(10.0, me, "empréstimo do Seu Dirceu")
					await M.desfecho("Benção com troco", "Ele riu, chamou de 'cara de pau', e deu dez. 'Os outros dez é a benção. Vale mais que dinheiro e não precisa devolver.'", {"moral": 2, String(CORAGEM[me]): 8})
				else:
					await M.desfecho("Benção negada", "'Vinte conto? Vá caçar o que fazer, rapaz!' Ele te deu um chinelo de presente. Na bunda.", {"moral": -3, String(CORAGEM[me]): 4})
			_:
				await M.say("dirceu", "Nem cumprimenta. É essa juventude. Eu com a sua idade já tinha três filhos e duas dívidas.", "n01")
		return
	await encontro(S, M, "dirceu")
	# sermão da madrugada: quem bebeu ontem leva a bronca do tiozão logo cedo
	if t == 0 and int(GS.f(me + "_ressaca", 0)) > 0 and int(GS.f("dirceu_sermao_dia", 0)) != d:
		GS.setf("dirceu_sermao_dia", d)
		await sermao(S, M)
		return
	var opts: Array = []
	if d >= 2 and not GS.f("dirceu_luz", false): opts.append({"t": "Ajudar o Dirceu a arrumar o poste", "id": "luz", "tag": "BICO"})
	if d >= 4 and not GS.f("dirceu_negocio", false): opts.append({"t": "Ver o 'negócio da China' do Dirceu", "id": "negocio", "tag": "DUVIDO!"})
	opts.append({"t": "Ouvir uma história do tempo dele", "id": "historia"})
	opts.append({"t": "Tô com pressa, Seu Dirceu.", "id": "nada"})
	Sfx.say("dirceu", "menu")
	var id: String = await S._menu("dirceu", "Ô rapaz! Chega aí que eu tô precisando de alguém com braço. Cabeça eu já tenho.", opts)
	match id:
		"luz": await poste(S, M)
		"negocio": await negocio(S, M)
		"historia":
			var k: int = int(GS.f("dirceu_hist", 0))
			GS.setf("dirceu_hist", k + 1)
			await M.say("dirceu", NO_MEU_TEMPO[k % NO_MEU_TEMPO.size()], "tempo%d" % (k % NO_MEU_TEMPO.size()))
		_:
			await M.say("dirceu", "Pressa! Ninguém tem tempo pra nada. Vai, vai. Depois não vem pedir ajuda.", "n02")

## "Ilumina aqui, rapaz!": ele conserta o poste na gambiarra e você é o ajudante que nunca acerta.
## A piada final: ele procura o alicate enfurecido e o alicate está na mão dele.
static func poste(S, M) -> void:
	var me: String = GS.current
	GS.setf("dirceu_luz", true)
	await M.narrate("O poste da esquina pisca faz três semanas. A prefeitura prometeu trocar. O Dirceu prometeu resolver hoje. Só um dos dois cumpre promessa, e não é a prefeitura.")
	var pedidos := [
		["ALICATE!", "Alicate", ["Chave de fenda", "O chinelo dele"]],
		["Fita isolante, rapaz! Rápido!", "Fita isolante", ["Fita crepe", "Esparadrapo do kit da Dona Cotinha"]],
		["ILUMINA AQUI, RAPAZ! Faz alguma coisa!", "Lanterna do celular", ["Isqueiro", "Apontar com o dedo"]],
	]
	var certos := 0
	var np := 0
	for p in pedidos:
		Sfx.say("dirceu", "p%d" % np); np += 1
		var alts: Array = [{"t": String(p[1]), "id": "ok"}]
		for w in (p[2] as Array): alts.append({"t": String(w), "id": "x"})
		alts.shuffle()
		var r: String = await S._menu("dirceu", String(p[0]), alts)
		if r == "ok":
			certos += 1
			Sfx.play("xp", -6)
			await M.say("dirceu", ["Isso! Tá vendo que você não é inútil?", "Até que enfim, rapaz!", "Ó! Ó! Agora sim!"][certos % 3])
		else:
			Sfx.play("fracasso", -6)
			await M.say("dirceu", ["Além de lerdo, é surdo, rapaz?", "Isso aqui parece alicate pra você? Pelo amor!", "A caneta é mais leve que a enxada e mesmo assim você não pega nenhuma das duas!"][randi() % 3])
	Sfx.say("dirceu", "alicate")
	var fim: String = await S._menu("dirceu", "CADÊ O ALICATE?! Sumiu! Alguém pegou meu alicate! Eu ponho uma coisa aqui e some!", [
		{"t": "Seu Dirceu... tá na sua mão.", "id": "mao"},
		{"t": "Procurar dentro do bueiro", "id": "bueiro"},
		{"t": "Culpar o Fiado", "id": "fiado"}])
	if fim == "mao": certos += 1
	if certos >= 3:
		await M.say("dirceu", "...AAAAAH! E você me fala só agora, rapaz?! Fica me olhando procurar!", "n03")
		await M.narrate("O poste acendeu. A rua inteira aplaudiu da janela. O Dirceu agradeceu como se tivesse ganhado eleição. Ninguém comenta que o fio agora passa por dentro do varal da Dona Cotinha.")
		if me == "adilson" and not "calota" in CT.pecas():
			var pc: Array = CT.pecas().duplicate(); pc.append("calota"); GS.setf("dr_pecas", pc)
			await M.desfecho("Luz na esquina", "De pagamento, o Dirceu tirou do quartinho uma calota de Opala que ele guarda 'pra uma ocasião especial' desde oitenta e dois. Serve no Del Rey se ninguém olhar de perto.", {"moral": 8, String(MAO[me]): 8})
		else:
			GS.add_money(12.0, me, "ajudou o Seu Dirceu no poste")
			await M.desfecho("Luz na esquina", "O Dirceu pagou doze reais, uma coxinha de ontem e um conselho que ninguém pediu: 'nunca confie em homem que usa sandália com meia'.", {"moral": 8, String(MAO[me]): 8})
	else:
		Sfx.play("motor_falha", -4)
		await M.narrate("O Dirceu juntou os fios do jeito dele. Deu um estalo, uma faísca e um cheiro de churrasco. O poste acendeu, a geladeira do bar apagou e o seu cabelo ficou em pé até quinta-feira.")
		await M.desfecho("Choque de realidade", "O Dirceu jurou que a culpa foi sua: 'eu falei ilumina, não falei encosta'. O Seu Osvaldo vai cobrar a cerveja quente de alguém. Adivinha de quem.", {"moral": -5, String(MAO[me]): 4})
	await S._acao("ajudou o Seu Dirceu no poste")

## Negócio de tiozão: ele pechincha bravo e, no calor da briga, acaba oferecendo MAIS do que você pediu.
static func negocio(S, M) -> void:
	var me: String = GS.current
	GS.setf("dirceu_negocio", true)
	await M.say("dirceu", "Ó o negócio da China: um rádio toca-fitas, uma bicicleta sem o banco e o Pirata, meu canário. Tudo por cinquenta conto. Coisa de primeira.", "n04")
	var a: String = await S._menu(me, "O canário olha pra você como quem pede socorro.", [
		{"t": "Oferecer dez conto e um pastel", "id": "pastel", "tag": "DUVIDO!"},
		{"t": "Oferecer só o pastel. E pedir troco.", "id": "louco", "tag": "METE O LOUCO"},
		{"t": "Agradecer e não comprar nada", "id": "nada"}])
	if a == "nada":
		await M.say("dirceu", "Depois não chora quando o Prefeito comprar. Ele já ofereceu um santinho e um aperto de mão.", "n05")
		return
	await M.say("dirceu", "VÁ PRO INFERNO, RAPAZ! Tá me achando com cara de trouxa? Faz o seguinte então...", "n06")
	var ok: bool = S._check(me, S._asp_papo(me), 0.5 if a == "pastel" else 0.35, 0.1, "Pechinchar com tiozão")
	if a == "pastel" and GS.c(me)["money"] >= 10.0: GS.add_money(-10.0, me, "negócio do Seu Dirceu")
	if ok:
		await M.say("dirceu", "...eu te dou o toca-fitas, a bicicleta, o Pirata, e ainda te volto cinco conto. Pode ser? PODE SER?! Fechado! AÊÊÊ, RAPAZ! Isso que é negócio!", "n07")
		GS.add_money(5.0, me, "troco do negócio do Dirceu")
		await M.desfecho("Negócio da China", "Você saiu com uma bicicleta sem banco, um toca-fitas que só toca uma fita de brega e um canário que canta no mesmo tom da fita. O Dirceu saiu com um pastel e jurando que te passou a perna. Os dois estão felizes.", {"moral": 6, S._asp_papo(me): 10})
	else:
		await M.say("dirceu", "...eu fico com o toca-fitas, você fica com o Pirata, e você me deve um pastel por semana até o Natal. Fechado! Aperta aqui!", "n08")
		await M.desfecho("Sócio de canário", "Você é dono de um canário que só canta às cinco da manhã, na sua janela. O Dirceu passa toda segunda cobrando o pastel. Com juros: agora é de queijo.", {"moral": -3, S._asp_papo(me): 4})
	await S._acao("fechou negócio com o Seu Dirceu")

## Sermão da madrugada: o tiozão dá bronca de pai em quem não é filho dele. Derrete com pão quentinho.
static func sermao(S, M) -> void:
	var me: String = GS.current
	await M.say("dirceu", "Ô! ISSO É HORA, RAPAZ? Seis e meia da manhã chegando com essa cara? Você não dá valor, rapaz! Vive atrás de festa, atrás de bar...", "n09")
	var opts: Array = [{"t": "Mostrar o saquinho de pão quentinho (R$ 3)", "id": "pao"},
		{"t": "Ouvir o sermão inteiro de cabeça baixa", "id": "ouvir"},
		{"t": "Lembrar que ele não é seu pai", "id": "louco", "tag": "METE O LOUCO"}]
	var a: String = await S._menu(me, "Ele está de chinelo, com a escova de dente na boca e a pasta escorrendo. É sério.", opts)
	match a:
		"pao":
			if GS.c(me)["money"] >= 3.0:
				GS.add_money(-3.0, me, "pão pro Seu Dirceu")
				await M.say("dirceu", "...mas é de agora? Tá quentinho? Hm. Tá bom, tá bom. Vai dormir, vai, rapaz. Deixa o pão aqui que eu vejo se tá bom.", "n10")
				S._comer(me, 1)
				await M.desfecho("Suborno de padaria", "Toda a moral do Dirceu evaporou em três segundos de pão francês. Ele ainda te deu metade. A metade menor, mas deu.", {"moral": 4})
			else:
				await M.say("dirceu", "Nem pão você trouxe? Nem pão! Você não traz vergonha só pra mim não, traz pra rua inteira!", "n11")
				await M.desfecho("Sem pão, sem perdão", "O sermão durou até o almoço. A Dona Cotinha anotou os melhores trechos no caderninho.", {"moral": -3})
		"ouvir":
			await M.desfecho("Sermão completo", "Quarenta minutos sobre o tempo dele, a mochila de saco de arroz e o lápis apontado no facão. No final ele perguntou se você já tinha comido. Tiozão é assim: grita e alimenta.", {"moral": 3, "paciencia" if me == "osvaldo" else "moral": 2})
		_:
			if S._check(me, String(CORAGEM[me]), 0.45, 0.1, "Responder o tiozão"):
				await M.say("dirceu", "...não sou seu pai, não. Mas sou do bairro. E no bairro todo mundo é meio pai. Agora vai dormir que eu não quero conversa!", "n12")
				await M.desfecho("Pai do bairro", "Ele ficou quieto um tempão. Depois passou na sua porta e deixou um café na garrafa térmica. Com bilhete: 'não acostuma'.", {"moral": 2, String(CORAGEM[me]): 8})
			else:
				await M.say("dirceu", "Se fosse meu filho já tinha levado um chinelo voando! Ó o chinelo! Ó!", "n13")
				Sfx.play("meme_bonk", -4)
				await M.desfecho("Chinelo teleguiado", "O chinelo do Dirceu voou dez metros e te acertou na nuca. A rua inteira disse que foi o melhor arremesso do bairro desde o pênalti do Genivaldo.", {"moral": -2, String(CORAGEM[me]): 4})

# ================================================================== CÍCERO DIFERENCIADO
static func cicero(S, M) -> void:
	var me: String = GS.current
	var d: int = int(GS.f("dia", 2))
	if not GS.f("cicero_conhece", false):
		GS.setf("cicero_conhece", true)
		await M.say("cicero", "Cuida, papai! Cícero Diferenciado, espetinho que num é brinquedo não, visse? Vim do sertão com um carrinho, uma faca e uma vontade. A faca ainda tá comigo!", "n01")
		await M.say("cicero", "Aqui o sabor da vida é diferente, papai! Espeto de carne, de frango, de coração... e o especial da casa, que só os home de coragem pede. Óia! Óia! Eita, chama!", "n02")
		await M.say("cicero", "Sabe por que eu vim pra cá? A minha filha passou em medicina aqui na capital. Eu vendo espeto pra pagar o livro dela. Cada livro custa um boi, papai. Já vendi dois boi em espeto.", "n03")
		return
	await encontro(S, M, "cicero")
	if randi() % 4 == 0:
		await M.say("cicero", ["Cá entre nós, papai: eu odeio pimenta. Mas o povo gosta de me ver sofrer, e o povo paga. Sofrimento diferenciado!", "Minha filha ligou. Tirou dez em anatomia. Eu nem sei o que é anatomia, mas tirei dez em orgulho! Chama!", "Saudade do sertão? Só do silêncio, papai. Aqui o Bira não desliga a caixa de som nem pra dormir."][randi() % 3])
	var opts: Array = []
	opts.append({"t": "Espeto de carne normal (R$ 4)", "id": "carne"})
	if d >= 3 and not GS.f("cicero_capeta", false): opts.append({"t": "Encarar o ESPETO DO CAPETA", "id": "capeta", "tag": "METE O LOUCO"})
	if d >= 4 and not GS.f("cicero_bueiro", false): opts.append({"t": "Perguntar por que ele tá deitado no bueiro", "id": "bueiro"})
	opts.append({"t": "Tchau e obrigado, Cícero.", "id": "nada"})
	var id: String = await S._menu("cicero", "Bora dar no que é bom, papai! Vai querer o quê? Hoje tá diferenciado!", opts)
	match id:
		"carne":
			if GS.c(me)["money"] >= 4.0:
				GS.add_money(-4.0, me, "espetinho do Cícero")
				S._comer(me, 2)
				await M.say("cicero", "Salzinho diferenciado, farofinha safadinha por cima... chama e aperta! Tchau e obrigado, papai!", "n04")
			else:
				await M.say("cicero", "Sem dinheiro? Eita, chama! Toma esse pedacinho de pão de alho que caiu no chão. Caiu do lado limpo.", "n05")
				S._comer(me, 1)
		"capeta": await capeta(S, M)
		"bueiro": await bueiro(S, M)
		_:
			await M.say("cicero", "Tchau e obrigado! Volta quando tiver coragem, papai!", "n06")

## Espeto do Capeta: limão inteiro, sal grosso, pimenta e torresmo. Quem come sem chorar não paga.
## A piada: dizer "eu gosto" enquanto o corpo inteiro desmente.
static func capeta(S, M) -> void:
	var me: String = GS.current
	GS.setf("cicero_capeta", true)
	await M.say("cicero", "Aquele velho espeto de limão, papai! Três limão inteiro, sal grosso, a pimenta safadinha do bico largo... e um torresmo no topo, pra dar coragem. Comeu sem chorar, não paga. Chorou, paga dez e ainda vira vídeo!", "n07")
	await M.narrate("O bar inteiro saiu na porta. O Seu Osvaldo trouxe o rolo de papel higiênico, 'por precaução'. O Zé Maria já estava rindo antes de começar.")
	if S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Espeto do Capeta"):
		await M.say(me, "...hm. Hmmm. Eu... eu gosto. EU GOSTO! Chega me arrepiei todinho... EU GOSTO!")
		await M.say("cicero", "ÓIA! ÓIA! Olha de novo! Esse é dos meu, papai! É DIFERENTE! O povo do sertão te saúda!", "n08")
		DP_lata(me, 15.0)
		await M.desfecho("Eu gosto!", "Você comeu tudo, chorando por dentro e sorrindo por fora. O Cícero te contratou de garoto-propaganda e botou quinze reais na lata do bar. A sua língua só volta a sentir gosto na sexta.", {"moral": 10, String(CORAGEM[me]): 12})
	else:
		await M.say(me, "Eu go... eu gos... ÁGUA! ÁGUA! CADÊ A ÁGUA?! Eu gosto... eu gosto NADA!")
		await M.cena_ida(642.0, "pe", "O protagonista atravessou a rua correndo em direção ao banheiro do bar, com o Seu Osvaldo atrás segurando o rolo de papel e cobrando: 'esse rolo é dois reais, hein!'")
		GS.add_money(-minf(10.0, maxf(0.0, float(GS.c(me)["money"]))), me, "espeto do capeta (chorou)")
		await M.desfecho("Chorou, pagou", "Você chorou, pagou dez e virou figurinha no zap do bairro: 'o dia que o sertão venceu'. O Cícero manda o vídeo pra todo freguês novo, de graça.", {"moral": -4, String(CORAGEM[me]): 5})
	await S._acao("encarou o espeto do Capeta")

## Caranguejo de bueiro: o Cícero jura que tem caranguejo no bueiro do bairro e enfia o braço.
static func bueiro(S, M) -> void:
	var me: String = GS.current
	GS.setf("cicero_bueiro", true)
	await M.say("cicero", "Tem caranguejo nesse bueiro, papai! Eu ouvi ele! No sertão a gente pega no braço, visse? Aqui é no braço! Segura minhas perna que eu vou entrar!", "n09")
	var a: String = await S._menu(me, "O Cícero já está com o braço até o ombro no bueiro. O chapéu de couro caiu lá dentro também.", [
		{"t": "Segurar as pernas do Cícero", "id": "segurar"},
		{"t": "Enfiar o SEU braço no bueiro", "id": "louco", "tag": "METE O LOUCO"},
		{"t": "Chamar o Expedito pra filmar", "id": "filmar"}])
	match a:
		"segurar":
			await M.narrate("Você segurou as pernas do Cícero. O Cícero puxou. O bueiro puxou de volta. Durante um minuto, foi um cabo de guerra entre um vaqueiro e o esgoto.")
			await M.say("cicero", "PEGUEI! PEGUEI, PAPAI! Óia o tamanho dele! ...ah. É o chinelo do Jurandir. Mas tá inteiro, visse?", "n10")
			await M.desfecho("Pesca urbana", "Não era caranguejo. Era o chinelo do Jurandir, perdido desde o carnaval. Ele chorou de emoção e pagou uma rodada de cajuína. O Cícero jura que o caranguejo fugiu pro bueiro do vizinho.", {"moral": 5})
		"louco":
			if S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Braço no bueiro"):
				GS.add_money(20.0, me, "achado do bueiro")
				await M.say("cicero", "Óia! Óia! Óia! Tirou o quê?! Tirou DINHEIRO?! Eita, chama! Esse bueiro é diferenciado, papai!", "n11")
				await M.desfecho("Bueiro premiado", "Você enfiou o braço até o pescoço e saiu com uma nota de vinte, um pouco molhada e muito fedida. Dinheiro é dinheiro. O Cícero quer sociedade no bueiro.", {"moral": 3, String(CORAGEM[me]): 12})
			else:
				Sfx.play("fracasso", -4)
				await M.say("cicero", "Tirou o quê? ...isso é uma dentadura, papai! Tá sorrindo pra gente!", "n12")
				await M.desfecho("O sorriso do bueiro", "Você tirou do bueiro uma dentadura. O Seu Firmino reconheceu na hora e não quis de volta: 'essa aí já viu coisa demais'. O seu braço vai feder até domingo.", {"moral": -3, String(CORAGEM[me]): 5})
		_:
			await M.say("expedito", "Plantão do Expedito! Ao vivo de um bueiro! Um homem, um chapéu de couro e um mistério. Fica comigo que depois do intervalo a gente descobre se tem caranguejo!", "n01")
			await M.desfecho("Ao vivo do bueiro", "O Expedito filmou meia hora. Não tinha caranguejo, tinha um rato que ficou famoso. Virou mascote do Plantão. O Cícero cobra cachê dele.", {"moral": 4})
	await S._acao("ajudou o Cícero no bueiro")

## põe dinheiro na lata do bar (meta da semana) sem depender de quem está jogando
static func DP_lata(me: String, v: float) -> void:
	GS.setf("lata_bar", DP.lata() + v)
	GS.toast.emit("+%s na lata do bar" % GS.brl(v), "money")

# ================================================================== TICO DESAPEGO
## O "empreendedor" do bairro (personagem original; tipo estudado em vídeos de humor de quebrada).
## Todo dia aparece com UMA coisa que "achou": inventa qualidade absurda, jura procedência ("caiu do
## caminhão", "tava de bobeira"), pede caro e no fim aceita quase nada. Uma venda por dia, em ordem,
## pra ir conhecendo ele aos poucos. Cada venda tem os dois desfechos prontos, sempre pastelão.
const POS_TICO := Vector2(1280, 652)
const EXTENSO := {120: "cento e vinte", 150: "cento e cinquenta", 60: "sessenta", 200: "duzentos"}
const TICO_ITENS := [
	{"id": "aspirador", "nome": "aspirador de pó", "preco": 120,
		"pitch": "Ó o bagulho, cachorro: aspirador importado. Funciona até fora da tomada! Puxa poeira, puxa sujeira, puxa até problema da tua vida. Isso aí na loja tá mais de mil conto.",
		"origem": "Da onde veio? Caiu do caminhão de mudança, mano. Caiu sozinho. Eu só tava passando embaixo."},
	{"id": "som", "nome": "som de porta-malas", "preco": 150,
		"pitch": "Ó isso aqui: som de porta-malas, dois mil watts, grave que mexe até a dentadura do Firmino. Tu liga e a rua inteira vira baile. Coisa de playboy.",
		"origem": "Tava de bobeira em cima de um carro, mano. Ninguém tava usando. Eu salvei ele do sol."},
	{"id": "pizza", "nome": "pizza", "preco": 60,
		"pitch": "Pizza, cachorro! Direto da Itália! Borda recheada com mais chocolate que fábrica de chocolate. Já vem até com morango embutido, ó. Italiana legítima.",
		"origem": "Da onde? Da Itália, já falei. Da Itália de Itaquera, mas Itália."},
	{"id": "cachorro", "nome": "cachorro de raça", "preco": 200,
		"pitch": "Ó o bichinho: misturado com pitbull, mano. Ensaiado! Senta, deita, rola e ainda vigia teu carro. Cachorro de rico, documento e tudo. O documento eu perdi.",
		"origem": "A palavra não faz curva, mano. De onde eu peguei não te interessa. Ele que me seguiu, juro por Deus."},
]

static func _tico_item() -> Dictionary:
	var k: int = int(GS.f("tico_vendas", 0))
	return TICO_ITENS[k] if k < TICO_ITENS.size() else {}

static func tico(S, M) -> void:
	var me: String = GS.current
	var d: int = int(GS.f("dia", 2))
	if not GS.f("tico_conhece", false):
		GS.setf("tico_conhece", true)
		await M.say("tico", "Ó, ó, chega aí, cachorro. Tico Desapego, empreendedor do bairro. Tudo que tu precisar eu arrumo. Tudo que tu não precisar eu arrumo também. Satisfação, é nós.", "n01")
		await M.say(me, "Tico, essas coisas que tu vende... vem de onde?")
		await M.say("tico", "Que pergunta é essa, mano? Tá achando que eu sou noia? Eu sou comerciante! Mudei de vida. Tô indo até pra igreja. Boa noite.", "n02")
		await M.narrate("Era meio-dia.")
		return
	await encontro(S, M, "tico")
	if int(GS.f("tico_dia", 0)) == d:
		await M.say("tico", ["Hoje já foi, cachorro. Amanhã eu trago um bagulho mais top. Tô vendo uma geladeira ali que tá dando sopa.", "Tô na correria, mano. Vai, vai, vai. Se alguém perguntar, tu nem me viu.", "Tô mudando de vida, mano. Hoje só amanhã."][randi() % 3])
		return
	var it: Dictionary = _tico_item()
	if it.is_empty():
		await M.say("tico", "Acabou o estoque, cachorro. O bairro tá vigiado. O Expedito tá filmando tudo. Mês que vem eu volto com novidade.", "n03")
		return
	await pechincha(S, M, it)

## Pechincha do Tico: ele pede caro, você chora o preço, ele desce até quase nada.
## Opções iguais em toda rodada: dezão, cinquentão, "tá caro", METE O LOUCO (um pastel) e sair.
static func pechincha(S, M, it: Dictionary) -> void:
	var me: String = GS.current
	GS.setf("tico_dia", int(GS.f("dia", 2)))
	await M.say("tico", String(it["pitch"]), "pitch_" + String(it["id"]))
	await M.say("tico", "Nem pra mim nem pra você: me dá %s conto e o bagulho é teu." % String(EXTENSO[int(it["preco"])]), "pede_" + String(it["id"]))
	var preco: float = float(it["preco"])
	var fechou := -1.0
	var pastel := false
	for rodada in 3:
		var opts: Array = [{"t": "Pago dezão.", "id": "dez"}, {"t": "Pago cinquentão, e olhe lá.", "id": "cinq"},
			{"t": "Tá caro, hein! Tá caro, nossa!", "id": "caro", "tag": "DUVIDO!"},
			{"t": "Oferecer meio pastel mordido", "id": "pastel", "tag": "METE O LOUCO"}]
		if rodada == 0: opts.append({"t": "Perguntar de onde veio isso", "id": "origem"})
		opts.append({"t": "Não quero, Tico.", "id": "nao"})
		var r: String = await S._menu(me, "O Tico olha pros dois lados e morde a unha. Ele quer %s pelo %s." % [GS.brl(preco), String(it["nome"])], opts)
		match r:
			"nao":
				await M.say("tico", "Tu gosta de me humilhar, né, mano? Vai, vai. Depois não chora quando o Prefeito comprar.", "n04")
				return
			"origem":
				await M.say("tico", String(it["origem"]), "orig_" + String(it["id"]))
				continue
			"dez":
				await M.say(me, "Pago dezão.", "pg_dez")
				if rodada < 2:
					preco = maxf(10.0, preco * 0.45)
					await M.say("tico", ["DEZ?! Tá achando que eu sou noia, maluco? Isso aí é importado! Tá, tá... faz %s, vai." , "Dez conto, mano? Tu tá me tirando... Faz %s e eu ainda te dou um abraço."][rodada] % GS.brl(preco))
				else:
					fechou = 10.0
			"cinq":
				await M.say(me, "Pago cinquentão, e olhe lá.", "pg_cinq")
				if preco <= 50.0:
					fechou = 50.0
					await M.say("tico", "FECHOU! É nós, cachorro! ...podia ter chorado mais, viu? Eu ia aceitar vinte.", "n05")
				else:
					preco = maxf(50.0, preco * 0.6)
					await M.say("tico", "Cinquenta? Pô, mano... tá bom, tá bom, me dá %s que eu tô precisando comprar uma marmita." % GS.brl(preco))
			"caro":
				await M.say(me, "Tá caro, hein! Tá caro, nossa!", "pg_caro")
				preco = maxf(5.0, preco * 0.5)
				await M.say("tico", "Caro?! Pô, tu não tem coração. Tá... %s. Abaixo disso eu tô pagando pra trabalhar." % GS.brl(preco))
			"pastel":
				if S._check(me, S._asp_papo(me), 0.4, 0.1, "Pastel por bagulho"):
					pastel = true; fechou = 0.0
					await M.say("tico", "...meio pastel? É de carne? ...dá aqui, dá aqui. Tô com fome mesmo. É nós, cachorro.", "n06")
				else:
					await M.say("tico", "Meio pastel?! Mordido?! Tá me achando com cara de mendigo, mano? Quem tá com cara de mendigo?! Agora é o preço cheio, %s!" % GS.brl(preco))
		if fechou >= 0.0: break
	if fechou < 0.0:
		fechou = minf(preco, maxf(2.0, floor(float(GS.c(me)["money"]))))
		await M.say("tico", "Ó, nem pra mim nem pra você: me dá o que tiver no bolso. %s? ...tá bom, vai. É nós." % GS.brl(fechou))
	var tem: float = float(GS.c(me)["money"])
	if fechou > tem:
		await M.say("tico", "Não tem? Nem isso? Me dá o que tiver, cachorro, eu aceito até moeda.", "n07")
		fechou = maxf(0.0, floor(tem))
	if fechou > 0.0: GS.add_money(-fechou, me, "comprou %s do Tico" % String(it["nome"]))
	GS.setf("tico_vendas", int(GS.f("tico_vendas", 0)) + 1)
	await M.say("tico", "Ó... já que eu te fiz esse precinho... me dá um pedacinho? Não? Fominha! Rabiola de pipa! Tamo junto, hein. Se alguém perguntar, tu nem me viu.", "n08")
	match String(it["id"]):
		"aspirador": await _fim_aspirador(S, M)
		"som": await _fim_som(S, M)
		"pizza": await _fim_pizza(S, M)
		"cachorro": await _fim_cachorro(S, M)
	await S._acao("comprou %s do Tico Desapego" % String(it["nome"]))

static func _fim_aspirador(S, M) -> void:
	var me: String = GS.current
	await M.narrate("Funciona até fora da tomada. Porque não é aspirador: é um soprador de folha. Ligado no bar, ele soprou a serragem, os guardanapos e a caderneta do fiado direto pra rua.")
	if randf() < 0.5:
		await M.desfecho("Ventania do fiado", "A caderneta voou pela rua inteira. Metade das dívidas do bairro sumiu no bueiro. O Seu Osvaldo jura que vai cobrar de cabeça. O bairro inteiro jura que ele não lembra de nada.", {"moral": 6})
	else:
		await M.say("osvaldo", "MINHA CADERNETA! Trinta anos de fiado! Quem trouxe esse ventilador do capeta pra dentro do meu bar?!", "n01")
		await M.desfecho("Procurado pelo Osvaldo", "Você passou a tarde catando folha de caderneta na rua, com o Seu Osvaldo apontando de dentro do bar. Achou todas. Inclusive a sua dívida, que agora tá escrita em vermelho.", {"moral": -4})

static func _fim_som(S, M) -> void:
	var me: String = GS.current
	await M.say("naldo", "Peraí... ESSE SOM É MEU! É o som da minha serenata! Eu deixei ele em cima do carro pra pegar um sol!", "n01")
	var a: String = await S._menu(me, "O Naldo Serenata reconheceu o som. Ele está com os olhos cheios d'água e um microfone na mão.", [
		{"t": "Devolver o som pro Naldo", "id": "dev"}, {"t": "Dizer que comprou, é seu agora", "id": "fica", "tag": "METE O LOUCO"}])
	if a == "dev":
		await M.desfecho("Serenata de agradecimento", "O Naldo cantou uma música pra você na porta do bar, com o som no talo. Era romântica. Os vizinhos acharam que era pedido de casamento. A Dona Cotinha já espalhou.", {"moral": 8, "paquera" if me == "adilson" else "moral": 3})
	else:
		if me == "adilson" and not "som" in CT.pecas():
			var pc: Array = CT.pecas().duplicate(); pc.append("som"); GS.setf("dr_pecas", pc)
		await M.desfecho("Serenata à capela", "O som foi pro Del Rey. O Naldo passou a semana fazendo serenata sem som, na voz, embaixo da sua janela, cantando 'devolve meu grave'. Às três da manhã.", {"moral": -5, String(CORAGEM[me]): 6})

static func _fim_pizza(S, M) -> void:
	var me: String = GS.current
	await M.narrate("Abriram a caixa no balcão. A pizza tinha chocolate, morango, uma azeitona perdida e o carimbo de uma padaria de outro bairro.")
	if randf() < 0.55:
		S._comer(me, 2)
		await M.desfecho("Italiana de Itaquera", "Estava boa! Ninguém sabe como, ninguém quer saber. O bar dividiu em doze pedaços. O Genivaldo chorou e disse que lembrava a mãe dele. A mãe dele nunca fez pizza.", {"moral": 5})
	else:
		await M.desfecho("A borda do mal", "O chocolate da borda era molho de churrasco. O morango era tomate. O bar inteiro passou a noite revezando o banheiro, e o Seu Osvaldo cobrou o papel por folha.", {"moral": -3})

static func _fim_cachorro(S, M) -> void:
	var me: String = GS.current
	await M.say("tico", "Ah, cachorro... só um detalhe: tem que vacinar. Ele tá com raiva. TCHAU!", "n09")
	await M.narrate("O Tico saiu correndo pela rua. O 'pitbull' tem o tamanho de um chinelo e latiu pra própria sombra.")
	if S._check(me, String(CORAGEM[me]), 0.45, 0.1, "Domar o pitbull"):
		await M.desfecho("Segurança do bairro", "Você levou o bichinho pra vacinar. Ele não tinha raiva nenhuma, só fome. Agora ele e o Fiado fazem ronda juntos. O Fiado manda, o pequeno late.", {"moral": 8, String(CORAGEM[me]): 8})
	else:
		Sfx.play("latido", -3)
		await M.desfecho("Mordido de raça", "Ele mordeu o seu calcanhar, o santinho do Prefeito e a barra da calça do Seu Dirceu. Tudo antes do almoço. O Dirceu disse que no tempo dele cachorro mordia com educação.", {"moral": -4, String(CORAGEM[me]): 4})

# ================================================================== ENCONTROS (os novos com o bairro)
## Conversas curtas entre os personagens novos e os antigos. Cada uma acontece uma vez no jogo,
## no máximo uma por dia, quando você fala com o personagem novo.
const ENCONTROS := {
	"dirceu": [
		["dirceu_tico", [["dirceu", "Ô TICO! Vá trabalhar, rapaz! Na sua idade eu já tinha três empregos e nenhum dente de leite!"],
			["tico", "Eu trabalho, tio! Sou empreendedor! Ó, quer uma fita isolante importada? Faço barato."],
			["dirceu", "Essa fita é MINHA, rapaz! Tava na minha mão agora há pouco!"],
			["tico", "Então pra você faço mais barato ainda. É nós, tio."]]],
		["dirceu_firmino", [["firmino", "Dirceu, no meu tempo a gente ia pra escola a pé, uai. Doze quilômetro."],
			["dirceu", "Doze? No meu tempo eram vinte. Subindo. Na ida E na volta."],
			["firmino", "No meu tempo a escola mudava de lugar todo dia, sô. A gente tinha que achar ela."],
			["dirceu", "...essa você ganhou, Firmino. Essa você ganhou."]]],
	],
	"cicero": [
		["cicero_osvaldo", [["osvaldo", "Ô Cícero! Esse teu espetinho aí na praça tá roubando meu freguês!"],
			["cicero", "Roubando nada, papai! Espeto dá sede, sede pede cerveja, cerveja é tua! Eu sou teu sócio e tu nem sabia!"],
			["osvaldo", "...então paga metade do aluguel, sócio."],
			["cicero", "Tchau e obrigado, papai!"]]],
		["cicero_zemaria", [["zemaria", "Ô Cícero, meu fíi... tu gosta de espeto?"],
			["cicero", "Gosto demais, papai! Quanto maior, melhor! Eu como até três de uma vez!"],
			["zemaria", "TRÊS DE UMA VEZ! Ô Osvaldo, anota aí! O bar todo ouviu!"],
			["cicero", "...eita. Caí, foi? Caí bonito. Cuida!"]]],
	],
	"tico": [
		["tico_expedito", [["expedito", "Plantão do Expedito! Onda de sumiço no bairro: um som de carro, um aspirador e a paciência do Seu Osvaldo. Tico, você sabe de alguma coisa?"],
			["tico", "Eu? Tô mudando de vida, Expedito. Tô indo pra igreja. Fica com Deus. Boa noite."],
			["expedito", "...era meio-dia, minha gente. Fica comigo que depois do intervalo tem mais."]]],
		["tico_cicero", [["tico", "Ó, Cícero, cachorro... te faço um carrinho de espeto novo, motor de geladeira, roda de skate. Me dá trinta."],
			["cicero", "Papai, esse carrinho aí é o MEU! Tu pintou de azul!"],
			["tico", "Então te faço vinte, porque tu é cliente antigo. É nós."]]],
	],
}

static func encontro(S, M, quem: String) -> void:
	var d: int = int(GS.f("dia", 2))
	if int(GS.f("enc_dia", 0)) == d or randf() > 0.55: return
	for e in ENCONTROS.get(quem, []):
		var k: String = String(e[0])
		if GS.f("enc_" + k, false): continue
		if k == "tico_expedito" and int(GS.f("tico_vendas", 0)) < 2: continue   # o Expedito cita o som e o aspirador
		if k == "dirceu_tico" and not GS.f("tico_conhece", false): continue
		if k == "tico_cicero" and not GS.f("cicero_conhece", false): continue
		GS.setf("enc_" + k, true); GS.setf("enc_dia", d)
		var i := 0
		for fala in (e[1] as Array):
			await M.say(String(fala[0]), String(fala[1]), "enc_%s_%d" % [k, i])
			i += 1
		return
