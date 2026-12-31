extends RefCounted
## TIOZADA DA RUA (20/12/2026) — dois personagens originais criados a partir da pesquisa de humor
## (docs/pesquisa-humor/). Nada de pessoa real: só o jeito de falar e o tipo de situação.
##
## SEU DIRCEU — o EX-SOGRO DO ADILSON (decisão do André, 21/12): pai da ex, mora na rua. Nada que o Adilson
##   faz presta; compara tudo com o genro novo (o instrutor da autoescola). Com os outros é o tiozão que reclama de
##   tudo e acha que no tempo dele era melhor. Secundário: quase jogou no Flamengo, o joelho estourou e hoje avisa chuva.
##   Cenas: bico na casa dele (dia 2+, paga com a fofoca do Beto que vale no domingo), o genro novo (só Adilson,
##   dia 3+), bronca da madrugada (manhã depois de beber), fofoca do dia e "no meu tempo".
## CÍCERO DIFERENCIADO — vaqueiro nordestino aposentado que vende espetinho na barraca da praça. Eufórico,
##   ri alto, come coisa absurda jurando que gosta e conta vantagem de coisa simples.
##   Cenas: "Espeto do Capeta" (dia 3+), "Caranguejo de bueiro" (dia 4+).
## Cada cena tem os dois desfechos prontos, sempre pastelão.

const DP := preload("res://scripts/semana/despejo.gd")
const CT := preload("res://scripts/semana/catacao.gd")
const POS_DIRCEU := Vector2(1800, 396)
const POS_CICERO := Vector2(1868, 650)   # do lado da barraca (antiga brasa do Severino)
const RB := preload("res://scripts/semana/rubao.gd")
const CORAGEM := {"adilson": "coragem", "tonhao": "marra", "osvaldo": "pulso"}
const MAO := {"adilson": "coragem", "tonhao": "gambiarra", "osvaldo": "paciencia"}

## Seu Dirceu, o EX-SOGRO DO ADILSON (decisão do André, 21/12): pai da ex, mora na rua, nada que o Adilson
## faz presta, compara tudo com o genro novo (o instrutor da autoescola). Com os outros é o tiozão que
## reclama de tudo e acha que no tempo dele era melhor. Secundário: quase jogou no Flamengo; o joelho
## estourou e hoje só serve pra avisar chuva.
const NO_MEU_TEMPO := [
	"No meu tempo eu jogava bola descalço no asfalto quente. Ia pro Flamengo, rapaz. Aí o joelho estourou. Hoje ele só serve de meteorologista.",
	"No meu tempo o ônibus atrasava três horas e a gente agradecia, porque pelo menos passava. Hoje vocês reclamam de cinco minutos olhando pro celular.",
	"No meu tempo a gente respeitava os mais velho. Eu olhava torto e o menino já pedia desculpa. Hoje eu olho torto e o menino me filma.",
	"Quase fui do Flamengo, rapaz. O olheiro falou: esse menino tem futuro. E eu tinha. Gastei tudo no joelho.",
	"No meu tempo televisão a gente consertava no tapa. Um tapa do lado, um em cima. Se não voltasse, a gente assistia pela janela do vizinho.",
]
const FOFOCAS := [
	"Ó... o Naldo tá cantando serenata pra três janela diferente na mesma rua. Coitado. Que dó. Eu não falei nada, hein. Aposentado não fofoca, aposentado informa.",
	"O Prefeito comprou dentadura nova pra campanha. A velha ele deu pro irmão. Que dó dos dois. Eu não falei nada.",
	"A Dona Zuleide disse que tá de dieta. Ontem eu vi ela atrás do isopor do Cícero com dois espeto em cada mão. Que dó. Fome é doença.",
	"O Expedito filma tudo, né? Pois a câmera dele nem liga. Ele narra pro nada faz dois ano. Coitado. Aposentado sabe de tudo.",
	"O Padre Quirino tá aprendendo truco. Diz que é pra entender o pecado. Ganhou do Zé Maria ontem. Que dó do Zé Maria.",
]

static func _nome(pid: String) -> String:
	return String(GS.NAMES.get(pid, pid)).split(" ")[0]

# ================================================================== SEU DIRCEU
static func dirceu(S, M) -> void:
	var me: String = GS.current
	var d: int = int(GS.f("dia", 2))
	var t: int = int(GS.f("turno", 0))
	var ad: bool = me == "adilson"
	if not GS.f("dirceu_conhece", false):
		GS.setf("dirceu_conhece", true)
		if ad:
			await M.say("dirceu", "Olha só quem voltou pro bairro. O ex-genro! A minha filha te largou e quem ficou com o desgosto fui eu.", "intro_ad")
		else:
			await M.say("dirceu", "Ô rapaz! Dirceu, trinta anos nessa rua. Sou o ex-sogro do Adilson. Ex, graças a Deus.", "intro")
		var a: String = await S._menu(me, "O tiozão está na cadeira de praia na calçada, de chinelo, com o rádio no jogo e um joelho que estala quando ele respira.", [
			{"t": "Benção, Seu Dirceu.", "id": "bencao"},
			{"t": "Chamar ele de 'sogrão'" if ad else "Perguntar se é verdade que ele quase jogou no Flamengo", "id": "louco", "tag": "METE O LOUCO"},
			{"t": "Só acenar e seguir.", "id": "nada"}])
		match a:
			"bencao":
				if ad:
					await M.desfecho("Benção de ex-sogro", "Ele não deu a benção. Deu quarenta minutos de sermão sobre como a filha dele merecia mais. No fim, ofereceu café. Ex-sogro é assim: xinga e alimenta.", {"moral": 4})
				else:
					await M.desfecho("Moleque educado", "O Dirceu ficou tão emocionado que contou a história do teste no Flamengo. Duas vezes. Na segunda versão o joelho já estourava no primeiro minuto.", {"moral": 4})
			"louco":
				if await S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Sogrão" if ad else "Flamengo"):
					GS.add_money(10.0, me, "o Seu Dirceu deu dez")
					if ad: await M.desfecho("Sogrão", "Ele ficou roxo, depois riu, depois quase chorou. 'Sogrão é o instrutor, rapaz!' Mas te deu dez reais 'pra comprar um pouco de vergonha'.", {"moral": 2, String(CORAGEM[me]): 8})
					else: await M.desfecho("Ouvinte oficial", "Ele contou a história inteira com gestos, chute no ar e o joelho estalando no lance decisivo. No fim te deu dez reais, 'porque ninguém nunca perguntou'.", {"moral": 3, String(CORAGEM[me]): 8})
				else:
					Sfx.play("meme_bonk", -4)
					await M.desfecho("Chinelo do ex-sogro" if ad else "Chinelo de quase-craque", "O chinelo dele voou dez metros e te acertou na nuca. 'Isso é chute de quem quase foi do Flamengo!' A rua inteira concordou.", {"moral": -3, String(CORAGEM[me]): 4})
			_:
				await M.say("dirceu", "Nem cumprimenta. É essa juventude. Por isso que nada nesse bairro presta.", "n01")
		return
	await encontro(S, M, "dirceu")
	# quem chegou de madrugada leva bronca logo cedo
	if t == 0 and int(GS.f(me + "_ressaca", 0)) > 0 and int(GS.f("dirceu_sermao_dia", 0)) != d:
		GS.setf("dirceu_sermao_dia", d)
		await sermao(S, M)
		return
	var opts: Array = []
	if d >= 2 and not GS.f("dirceu_luz", false): opts.append({"t": "Ajudar o Seu Dirceu a arrumar a casa", "id": "servico", "tag": "BICO"})
	if ad and d >= 3 and not GS.f("dirceu_negocio", false): opts.append({"t": "Ouvir sobre o genro novo", "id": "genro", "tag": "DUVIDO!"})
	opts.append({"t": "Ouvir a fofoca do dia", "id": "fofoca"})
	opts.append({"t": "Ouvir como era no tempo dele", "id": "historia"})
	opts.append({"t": "Tô com pressa, Seu Dirceu.", "id": "nada"})
	Sfx.say("dirceu", "menu")
	var id: String = await S._menu("dirceu", "Ô rapaz, chega aqui! Serviço lá em casa. Eu mando, você faz, e no fim eu falo que ficou ruim. Combinado?", opts)
	match id:
		"servico": await poste(S, M)
		"genro": await negocio(S, M)
		"fofoca":
			var f: int = int(GS.f("dirceu_fof", 0))
			GS.setf("dirceu_fof", f + 1)
			await M.say("dirceu", FOFOCAS[f % FOFOCAS.size()], "fof%d" % (f % FOFOCAS.size()))
		"historia":
			var k: int = int(GS.f("dirceu_hist", 0))
			GS.setf("dirceu_hist", k + 1)
			await M.say("dirceu", NO_MEU_TEMPO[k % NO_MEU_TEMPO.size()], "tempo%d" % (k % NO_MEU_TEMPO.size()))
		_:
			await M.say("dirceu", "Pressa! Todo mundo tem pressa. Eu tive pressa uma vez e estourei o joelho. Vai, vai.", "n02")

## Bico na casa do ex-sogro: ele arruma a casa pra visita da filha e do genro novo, com o seu braço. Nada presta.
## Virada: a foto pro grupo da família sai com ele "fazendo tudo sozinho". Paga com uma fofoca que vale no domingo.
static func poste(S, M) -> void:
	var me: String = GS.current
	GS.setf("dirceu_luz", true)
	await M.narrate("No domingo a filha do Seu Dirceu vem almoçar com o genro novo, o instrutor da autoescola. O Seu Dirceu resolveu arrumar a casa inteira. Com o braço dos outros.")
	var pedidos := [
		["Segura essa escada! Firme! FIRME, rapaz! Mas não aperta, que machuca a escada!", "Segurar com as duas mãos e o peito", ["Segurar com o pé", "Chamar o Fiado pra segurar"]],
		["Agora pinta o muro. Reta, hein! RETA! O genro novo pinta reto até de olho fechado.", "Usar fita crepe de guia", ["Pintar no olho", "Passar o rodo do bar"]],
		["Mexe na antena que o jogo vai começar! Mais pra esquerda! Pra direita! Voltou! Segura aí! Não respira!", "Ficar parado segurando a antena", ["Enrolar palha de aço na ponta", "Subir no telhado com o celular de lanterna"]],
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
			await M.say("dirceu", ["Tá torto. Não, tá reto. Mas tá com cara de torto.", "Hm. Passa. No meu tempo eu fazia isso com uma mão só.", "Bom. Bom não, razoável. Razoável puxado pro bom."][certos % 3])
		else:
			Sfx.play("fracasso", -6)
			await M.say("dirceu", ["Que é isso, rapaz?! Aprendeu isso onde, na escola?!", "Se o Flamengo visse isso, fechava as porta!", "Nem eu com o joelho estourado faço tão mal!"][randi() % 3])
	Sfx.say("dirceu", "foto")
	var fim: String = await S._menu("dirceu", "Agora tira uma foto minha aqui, pro grupo da família. Você não aparece. Lá eu falo que fiz tudo sozinho.", [
		{"t": "Tirar a foto direitinho", "id": "ok"},
		{"t": "Tirar a foto com o dedo na frente", "id": "dedo"},
		{"t": "Entrar na foto fazendo joinha", "id": "joinha", "tag": "METE O LOUCO"}])
	if fim == "ok": certos += 1
	elif fim == "joinha" and await S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Roubar a foto"): certos += 1
	if certos >= 3:
		await M.say("dirceu", "Ó eu trabalhando! Essa vai pro grupo da família. Legenda: o Dirceu resolvendo, sem ajuda de ninguém.", "n03")
		GS.setf("fofoca_beto", true)
		if me == "adilson" and not "calota" in CT.pecas():
			var pc: Array = CT.pecas().duplicate(); pc.append("calota"); GS.setf("dr_pecas", pc)
			await M.desfecho("Casa arrumada", "Ficou bom, e ele disse que ficou ruim. De pagamento, uma calota de Opala que ele guardava 'pra ocasião especial' e uma fofoca no ouvido: 'o Beto do Rolo deve três meses de pensão pra ex-sogra. SOGRA, rapaz. Guarda isso pro domingo.'", {"moral": 8, String(MAO[me]): 8})
		else:
			GS.add_money(10.0, me, "bico na casa do Seu Dirceu")
			await M.desfecho("Casa arrumada", "Ficou bom, e ele disse que ficou ruim. Pagou dez reais e uma fofoca no ouvido: 'o Beto do Rolo deve três meses de pensão pra ex-sogra. SOGRA, rapaz. Guarda isso pro domingo.'", {"moral": 8, String(MAO[me]): 8})
	else:
		Sfx.play("meme_bonk", -4)
		await M.narrate("Na hora da foto a escada balançou. O Seu Dirceu ficou pendurado no muro, abraçado na antena, gritando o placar do jogo pra rua inteira.")
		await M.desfecho("Pendurado na antena", "Ele desceu jurando que a culpa foi do seu jeito de segurar. A foto pro grupo da família saiu dele pendurado, e ele mandou mesmo assim, com a legenda 'consertando sozinho'.", {"moral": -5, String(MAO[me]): 4})
	await S._acao("fez um bico na casa do Seu Dirceu")

## O genro novo (só com o Adilson): o ex-sogro compara tudo com o instrutor da autoescola que reprovou o Adilson quatro vezes.
static func negocio(S, M) -> void:
	var me: String = GS.current
	GS.setf("dirceu_negocio", true)
	await M.say("dirceu", "Sabe o genro novo? Instrutor de autoescola. Tem carro, tem carteira, tem paciência. E você tem o quê? Uma bicicleta que nem é sua.", "n04")
	var a: String = await S._menu(me, "Ele fala olhando pro horizonte, com a mão na cintura, como quem anuncia o resultado do jogo.", [
		{"t": "Concordar: o instrutor é melhor mesmo", "id": "concordar"},
		{"t": "Lembrar que o instrutor te reprovou quatro vezes", "id": "discutir", "tag": "DUVIDO!"},
		{"t": "Desafiar ele pra uma pelada: joelho do Flamengo contra canela da pensão", "id": "louco", "tag": "METE O LOUCO"}])
	match a:
		"concordar":
			await M.say("dirceu", "Concordou? Assim, de primeira? Nem pra brigar você presta, rapaz. Toma, toma esse café.", "n05")
			await M.desfecho("Desarmado", "Sem briga, o Seu Dirceu ficou sem assunto. Passou a tarde contando que o genro novo tem medo de cachorro e não sabe trocar pneu. No fundo, ele também não gosta muito do instrutor.", {"moral": 5})
		"discutir":
			if await S._check(me, S._asp_papo(me), 0.45, 0.1, "Plantar a dúvida"):
				await M.say("dirceu", "Quatro vezes?! Ele reprovou você quatro vezes e aprovou a minha filha de primeira? Hm. Isso tá estranho. Vou ficar de olho nesse instrutor.", "n06")
				await M.desfecho("Desconfiança plantada", "No almoço de domingo, o Seu Dirceu fez o instrutor estacionar o carro na frente da família inteira. Três tentativas. A sua ex mandou um áudio de doze minutos.", {"moral": 3, S._asp_papo(me): 10})
			else:
				await M.say("dirceu", "Reprovou porque você dirige que nem joga bola: torto e com medo! Vai, vai!", "n07")
				await M.desfecho("Torto e com medo", "Ele contou essa frase pra rua inteira. O Zé Maria transformou em música. O Bira tocou na rádio.", {"moral": -3, S._asp_papo(me): 4})
		_:
			if await S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Pelada com o ex-sogro"):
				await M.say("dirceu", "Pelada? Comigo? Rapaz, eu quase fui do Flamengo! ...tá bom, tá bom, hoje não, que vai chover. O joelho tá avisando.", "n08")
				await M.desfecho("Adiado pela chuva", "Choveu mesmo, cinco minutos depois. O joelho dele acerta mais que a previsão do tempo. Ele saiu dizendo que você amarelou. Você saiu seco.", {"moral": 4, String(CORAGEM[me]): 12})
			else:
				Sfx.play("meme_bonk", -4)
				await M.desfecho("Golaço do ex-sogro", "Ele aceitou. Chutou uma vez só, de bico. O joelho estalou, a bola acertou seu peito e você caiu sentado na poça. O vídeo já está no grupo da família.", {"moral": -2, String(CORAGEM[me]): 4})
	await S._acao("ouviu sobre o genro novo")

## Bronca da madrugada: quem chega de manhã com cara de bar ouve do Seu Dirceu.
static func sermao(S, M) -> void:
	var me: String = GS.current
	if me == "adilson":
		await M.say("dirceu", "Ô! Seis e meia da manhã chegando agora?! É por isso que a minha filha te largou!", "n09")
	else:
		await M.say("dirceu", "Ô! Seis e meia da manhã chegando agora?! É por isso que esse bairro não vai pra frente!", "n09b")
	var a: String = await S._menu(me, "Ele está de chinelo na calçada, com a caneca de café e o rádio no ouvido. O joelho estala de indignação.", [
		{"t": "Oferecer um cafezinho da padaria (R$ 2)", "id": "cafe"},
		{"t": "Pedir pelo amor de Deus pra ele não contar pra ninguém", "id": "pedir"},
		{"t": "Lembrar que viu ele saindo do bingo dos idosos às cinco", "id": "louco", "tag": "METE O LOUCO"}])
	match a:
		"cafe":
			if GS.c(me)["money"] >= 2.0:
				GS.add_money(-2.0, me, "café pro Seu Dirceu")
				await M.say("dirceu", "É com açúcar? É. Hm. Tá bom. Eu não vi nada. Vi, mas o café apagou.", "n10")
				await M.desfecho("Café apagador", "O Seu Dirceu é incorruptível. Menos com café de padaria. Ainda te contou uma fofoca de brinde.", {"moral": 4})
			else:
				await M.desfecho("Sem café, com sermão", "Você não tinha nem dois reais. Ele contou isso também, pra rua inteira: 'chegou de madrugada e sem dinheiro pro café'.", {"moral": -2})
		"pedir":
			await M.say("dirceu", "Não conto. Não conto pra ninguém. Só pro grupo da família, que não é ninguém, é família.", "n11")
			await M.desfecho("Viralizou na família", "Em dez minutos, a família inteira sabia a hora que você chegou. A Dona Cotinha mandou áudio de oração. O Bira leu no ar.", {"moral": -2})
		_:
			if await S._check(me, String(CORAGEM[me]), 0.45, 0.1, "Bingo dos idosos"):
				await M.say("dirceu", "Não fala alto, rapaz! Se a Dona Neusa descobre, eu durmo no sofá até o Natal! Tá bom, tá bom. Ninguém viu ninguém.", "n12")
				await M.desfecho("Acordo de cavalheiros", "Vocês fecharam um pacto de silêncio. Você não conta do bingo, ele não conta da madrugada. A Dona Neusa sabe de tudo mesmo assim.", {"moral": 2, String(CORAGEM[me]): 8})
			else:
				await M.say("dirceu", "Bingo é esporte, rapaz! Tem regra, tem cartela e tem atleta! Agora eu conto pra todo mundo duas vezes!", "n13")
				await M.desfecho("Atleta do bingo", "Ele passou meia hora explicando que bingo exige reflexo e preparo físico. Mostrou o joelho como prova. O joelho estalou. Choveu.", {"moral": -2, String(CORAGEM[me]): 4})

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
	if S.DD.laco_pode(): opts.append({"t": "Ajudar a pegar a encomenda que fugiu", "id": "laco", "tag": "BICO"})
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
		"laco": await S.DD.laco(S, M)
		"bueiro": await bueiro(S, M)
		_:
			await M.say("cicero", "Tchau e obrigado! Volta quando tiver coragem, papai!", "n06")

## Espeto do Capeta: espeto de carne afogado na pimenta mais brava do sertão. Quem come sem chorar não paga.
## A piada: dizer "eu gosto" enquanto o corpo inteiro desmente.
static func capeta(S, M) -> void:
	var me: String = GS.current
	GS.setf("cicero_capeta", true)
	await M.say("cicero", "O espeto do capeta, papai! Picanha do sertão afogada na pimenta bico-de-capeta, que nem passarinho come... e um torresmo no topo, pra dar coragem. Comeu sem chorar, não paga. Chorou, paga dez e ainda vira vídeo!", "n07")
	await M.narrate("O bar inteiro saiu na porta. O Seu Osvaldo trouxe o rolo de papel higiênico, 'por precaução'. O Zé Maria já estava rindo antes de começar.")
	if await S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Espeto do Capeta"):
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
			if await S._check(me, String(CORAGEM[me]), 0.4, 0.1, "Braço no bueiro"):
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
## O "empreendedor" do bairro (personagem original). Jeitão paulista, "cachorro", "é nós" (bordões mantidos
## a pedido do André). Todo dia aparece com UMA coisa que "achou": inventa qualidade absurda, pede caro e no
## fim aceita quase nada. A pergunta "isso aí não é roubado não, né?" rende uma desculpa NOVA a cada vez.
## O dono sempre aparece depois procurando a coisa, e dá rolo. Uma venda por turno (manhã ou tarde), em ordem.
## A terceira é a caderneta do fiado: essa você é OBRIGADO a comprar (senão ele vende pro Beto do Rolo).
## Ordem pensada pra chegada do Tico na sexta: aspirador (o Prefeito volta), colchão (o Dirceu já está no bairro),
## caderneta (o rolo maior) e depois som, pizza e cão de guarda pra quem rejogar ou tiver turno sobrando.
const POS_TICO := Vector2(1280, 652)
const POS_TICO_TARDE := Vector2(560, 650)   # de tarde ele muda de esquina
const EXTENSO := {100: "cem", 120: "cento e vinte", 150: "cento e cinquenta", 60: "sessenta", 200: "duzentos", 90: "noventa", 80: "oitenta"}
const TICO_ITENS := [
	{"id": "aspirador", "nome": "aspirador de pó", "preco": 120,
		"pitch": "Ó o bagulho, cachorro: aspirador turbo, sete velocidade. A sétima puxa até o sinal do wi-fi do vizinho. E liga sozinho de madrugada pra limpar, é inteligente. Na loja tá mais de mil conto."},
	{"id": "colchao", "nome": "colchão ortopédico", "preco": 90,
		"pitch": "Colchão ortopédico magnético, cachorro! Tem memória: lembra até de quem dormiu nele antes. Uma noite nele e tu acorda com a coluna de atleta. Eu dormi e acordei sabendo inglês."},
	{"id": "caderneta", "nome": "caderneta do fiado", "preco": 80, "obrigado": true,
		"pitch": "Ó, cachorro... achei isso aqui. Caderneta do fiado do bar do Osvaldo. Trinta ano de dívida do bairro inteiro. O Beto do Rolo já me ofereceu cem conto nela. Mas pra tu eu faço oitenta, porque eu sou do bairro."},
	{"id": "correntao", "nome": "correntão de ferradura", "preco": 100,
		"pitch": "Ó o brilho, cachorro: correntão de ouro maciço, com ferradura da sorte. Ouro de verdade, eu mordi e quase quebrei o dente. Dá sorte até no jogo do bicho."},
	{"id": "som", "nome": "som de porta-malas", "preco": 150,
		"pitch": "Ó isso aqui: som de porta-malas, dois mil watts, grave que mexe até a dentadura do Firmino. Tu liga e a rua inteira vira baile. Coisa de playboy."},
	{"id": "pizza", "nome": "pizza", "preco": 60,
		"pitch": "Pizza, cachorro! De restaurante chique, daqueles que o garçom fala francês. Veio inteira. Quase inteira. Faltam três pedaço, mas os três era os ruim."},
	{"id": "cachorro", "nome": "cão de guarda", "preco": 200,
		"pitch": "Ó o bichinho, cachorro: cão de guarda treinado. Late em três idioma. Já pegou ladrão! Pegou e trouxe pra mim, mas pegou."},
]
## Desculpas pra "isso aí não é roubado não, né?" — uma nova por venda, na ordem.
const DESCULPAS := [
	"Roubado?! Que isso, cachorro! É herança. Minha vó deixou pra mim. Ela ainda não sabe, mas deixou.",
	"Ganhei numa rifa, mano! Eu que organizei a rifa, eu que vendi os número, mas ganhei limpo.",
	"É doação, cachorro. O dono doou. Ele tava dormindo, mas no sonho ele doou, eu senti.",
	"Achei. Tava perdido. Perdido dentro de uma casa, com o portão fechado, mas perdido.",
	"Troquei, mano! Troquei por um favor. O favor foi eu sair correndo antes do dono chegar.",
	"Sobra de campanha do Prefeito, cachorro. Ele que distribuiu. Pra mim. Às três da manhã. Pela janela.",
	"Roubado nada, cachorro. O tiozão do passinho tava dançando tanto que o correntão voou longe. Eu só peguei no ar. Foi um passe.",
]
const PERGUNTA_ROUBO := {"adilson": "Isso aí não é roubado não, né, Tico?", "tonhao": "Ô Tico, isso aí não é roubado não, né, véi?", "osvaldo": "Tico, isso aí não é roubado não, né?"}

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
		await M.say("tico", "De onde?! Do mercado, cachorro! Do mercado livre. Livre de nota, livre de dono, livre de tudo. Sou empreendedor, tenho até CNPJ. É o meu RG, mas eu chamo de CNPJ.", "n02")
		return
	await encontro(S, M, "tico")
	if int(GS.f("tico_dia", 0)) == d * 10 + int(GS.f("turno", 0)):
		await M.say("tico", ["Agora já foi, cachorro. Mais tarde eu trago um bagulho mais top. Tô vendo uma geladeira ali que tá dando sopa.", "Tô na correria, mano. Vai, vai, vai. Se alguém perguntar, tu nem me viu.", "Hoje não, cachorro. Hoje eu tô de folga. Folga de quem? Não te interessa."][randi() % 3])
		return
	var it: Dictionary = _tico_item()
	if it.is_empty():
		await M.say("tico", "Acabou o estoque, cachorro. O bairro tá vigiado. O Expedito tá filmando tudo. Mês que vem eu volto com novidade.", "n03")
		return
	await pechincha(S, M, it)

## "pelo aspirador", "da pizza": concorda com o nome do bagulho
static func _art(prep: String, it: Dictionary) -> String: return prep + ("a " if String(it["id"]) in ["pizza", "caderneta"] else "o ") + String(it["nome"])

## Preço de um bagulho em que a lupa já achou `furos` coisas (cada uma derruba pra 75%).
static func preco_lupa(preco: float, furos: int) -> float:
	for i in maxi(furos, 0): preco = maxf(5.0, round(preco * 0.75))
	return preco

## Pechincha do Tico: ele pede caro, você chora o preço, ele desce até quase nada.
## Na compra obrigatória (caderneta) não existe "não quero": é pagar caro ou pechinchar.
static func pechincha(S, M, it: Dictionary) -> void:
	var me: String = GS.current
	var obrigado: bool = it.get("obrigado", false)
	GS.setf("tico_dia", int(GS.f("dia", 2)) * 10 + int(GS.f("turno", 0)))
	var kl := "tico_lupa_" + String(it["id"])          # quantos furos a lupa já achou (-1: nunca olhou)
	var furos: int = int(GS.f(kl, -1))
	if furos >= 0:
		await M.say("tico", "Tu de novo? Esse aí tu já olhou até do avesso. Faz teu preço, vai.", "lp_volta")
	else:
		await M.say("tico", String(it["pitch"]), "pitch_" + String(it["id"]))
		await M.say("tico", "Nem pra mim nem pra você: me dá %s conto e o bagulho é teu." % String(EXTENSO[int(it["preco"])]), "pede_" + String(it["id"]))
	if obrigado:
		await M.narrate("Se essa caderneta cair na mão do Beto, ele prova que o bar vive de fiado e fecha o bar amanhã. Não tem escolha: ela tem que sair daqui com você. A dúvida é só por quanto.")
	var preco: float = preco_lupa(float(it["preco"]), furos)
	var fechou := -1.0
	var perguntou := false
	var rodada := -1
	while rodada < 2:
		rodada += 1
		var opts: Array = [{"t": "Tá caro, hein! Tá caro, nossa!", "id": "caro", "tag": "DUVIDO!"},
			{"t": "Oferecer meio pastel mordido", "id": "pastel", "tag": "METE O LOUCO"}]
		if preco < 50.0: opts.push_front({"t": "Fechado, %s." % GS.brl(preco), "id": "cheio"})
		if preco > 10.0: opts.push_front({"t": "Pago dezão.", "id": "dez"})
		if preco >= 50.0: opts.insert(1, {"t": "Pago cinquentão, e olhe lá.", "id": "cinq"})   # ninguém oferece mais do que ele pede
		if furos < 0: opts.append({"t": "Conferir com a lupa", "id": "lupa"})
		if not perguntou: opts.append({"t": "Isso aí não é roubado não, né?", "id": "roubo"})
		if GS.f("rubao_amigo", false) and String(it["id"]) != "correntao" and not GS.f("tico_encarado_" + String(it["id"]), false):
			opts.append({"t": "Chamar o Rubão pra dar a encarada", "id": "encarada", "tag": "PARÇA"})
		if obrigado and preco >= 50.0: opts.append({"t": "Pagar o que ele pediu (%s) e acabar logo com isso" % GS.brl(preco), "id": "cheio"})
		if not obrigado: opts.append({"t": "Não quero, Tico.", "id": "nao"})
		var r: String = await S._menu(me, "O Tico olha pros dois lados e morde a unha. Ele quer %s %s." % [GS.brl(preco), _art("pel", it)], opts)
		match r:
			"lupa":
				if not GS.f("tico_lupa_intro", false):
					GS.setf("tico_lupa_intro", true)
					await M.narrate("Você tira do bolso a lupa de ler jornal que o Seu Firmino esqueceu no balcão. O Tico para de roer a unha.")
				var lr: Dictionary = await M.run_minigame(load("res://scripts/minigames/lupa.gd").new(String(it["id"]), preco))
				furos = int(lr.get("score", 0)); GS.setf(kl, furos)
				preco = float(lr.get("preco", preco))
				rodada -= 1                                  # conferir não gasta uma rodada da pechincha
				continue
			"nao":
				if furos >= 2 and not GS.f("tico_fofoca_" + String(it["id"]), false):      # a fofoca só corre uma vez
					GS.setf("tico_fofoca_" + String(it["id"]), true)
					await M.say("tico", "Vai espalhar, né? Vai lá, fofoqueiro! Eu tenho uma reputação a zelar!", "lp_recusa")
					S._fofoca_add(6)
					await M.desfecho("Propaganda negativa", "Você não comprou nada, mas contou tudo o que leu na lupa. Em dez minutos a rua inteira já sabia %s do Tico. Ele teve que baixar o preço e a cabeça." % _art("d", it), {S._asp_papo(me): 6, "moral": 2})
					return
				await M.say("tico", "Tu gosta de me humilhar, né, mano? Vai, vai. Depois não chora quando o Prefeito comprar.", "n04")
				return
			"roubo":
				perguntou = true
				await M.say(me, String(PERGUNTA_ROUBO[me]), "pg_roubo")
				var k: int = int(GS.f("tico_desc", 0))
				GS.setf("tico_desc", k + 1)
				await M.say("tico", DESCULPAS[k % DESCULPAS.size()], "desc%d" % (k % DESCULPAS.size()))
				continue
			"encarada":
				GS.setf("tico_encarado_" + String(it["id"]), true)
				await M.narrate("Você dá um assobio. Do nada, uma caixinha de som chega pedalando. O Rubão desce, para do seu lado com a mão no bolso e encara o Tico sem piscar.")
				await RB.diz(M, "encarada")
				await M.say("tico", "Ô, ô, ô... calma, tiozão. Não precisa encarar assim não. Cinco conto, tá bom? Cinco. É nós.", "rubao_medo")
				fechou = 5.0
			"cheio":
				fechou = preco
			"dez":
				await M.say(me, "Pago dezão.", "pg_dez")
				if rodada < 2:
					preco = maxf(10.0, preco * 0.45)
					await M.say("tico", ["DEZ?! Tu tá achando que eu sou o quê, cachorro? Isso aí é importado! Tá, tá... faz %s, vai.", "Dez conto, mano? Tu tá me tirando... Faz %s e eu ainda te dou um abraço."][rodada] % GS.brl(preco))
				else:
					fechou = 10.0
					await M.say("tico", "...Dez. Tá. DEZ. Vou chorar no ônibus, cachorro. Mas é nós.")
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
				if await S._check(me, S._asp_papo(me), 0.4, 0.1, "Pastel por bagulho"):
					fechou = 0.0
					await M.say("tico", "...meio pastel? É de carne? ...dá aqui, dá aqui. Me deu uma fome do nada. É nós, cachorro.", "n06")
				else:
					await M.say("tico", "Meio pastel?! Mordido?! Tá me achando com cara de quê, mano? Agora é o preço cheio, %s!" % GS.brl(preco))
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
	GS.setf("tico_comprou_" + String(it["id"]), me)
	if String(it["id"]) == "pizza":
		await M.say("tico", "Ó... já que eu te fiz esse precinho... me dá um pedacinho? Não? Fominha! Tamo junto, hein. Se alguém perguntar, tu nem me viu.", "n08")
	else:
		await M.say("tico", ["Tamo junto, cachorro. Se alguém perguntar, tu nem me viu.", "É nós. E não fala pra ninguém de onde veio, que nem eu sei.", "Valeu, mano. Garantia de sete dias. Sete segundos. Tchau."][randi() % 3])
	match String(it["id"]):
		"aspirador": await _fim_aspirador(S, M)
		"som": await _fim_som(S, M)
		"pizza": await _fim_pizza(S, M)
		"cachorro": await _fim_cachorro(S, M)
		"colchao": await _fim_colchao(S, M)
		"caderneta": await _fim_caderneta(S, M)
		"correntao": await RB.fim_correntao(S, M)
	await S._acao("comprou %s do Tico Desapego" % String(it["nome"]))

static func _fim_aspirador(S, M) -> void:
	await M.narrate("Ligou sozinho de madrugada mesmo: não é aspirador, é um soprador de folha com o botão quebrado. Às três da manhã, dentro do bar, ele soprou a serragem, os guardanapos e a caderneta do fiado pra rua.")
	if randf() < 0.5:
		await M.desfecho("Ventania do fiado", "Metade das folhas da caderneta sumiu no bueiro. O Seu Osvaldo jura que vai cobrar de cabeça. O bairro inteiro jura que ele não lembra de nada.", {"moral": 6})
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
	await M.narrate("Abriram a caixa no balcão. A pizza tinha uma vela de aniversário espetada, escrito 'PARABÉNS ZÉ MARIA' de ketchup, e faltavam três pedaços.")
	if randf() < 0.55:
		S._comer(me, 2)
		await M.desfecho("Parabéns pra quem?", "Estava boa! O bar dividiu em nove pedaços e cantou parabéns pro Zé Maria, que não estava lá. Quando ele chegou, só sobrou a vela. Ele assoprou mesmo assim.", {"moral": 5})
	else:
		await M.say("zemaria", "Ô meu fíi... essa pizza aí é a MINHA! A do meu aniversário! Eu deixei no muro pra esfriar!", "tico_pizza")
		await M.desfecho("Aniversário roubado", "O Zé Maria fez você cantar parabéns pra ele no meio do bar, com a vela acesa e o bar inteiro filmando. Três vezes. Na terceira ele chorou. Você também, de vergonha.", {"moral": -3})

static func _fim_cachorro(S, M) -> void:
	var me: String = GS.current
	await M.narrate("O 'cão de guarda' cheirou o ar, abanou o rabo e saiu correndo direto pra porta do bar. Deitou no tapete. Ele é caramelo. Ele é... o Fiado.")
	await M.say("osvaldo", "Ô! Esse é o FIADO! O meu cachorro! Ele saiu pra fazer xixi faz dez minutos! Quem vendeu o meu cachorro pra você?!", "tico_fiado")
	var a: String = await S._menu(me, "O Fiado está olhando pra você com a cara mais inocente do mundo. O Seu Osvaldo está com o pano de prato na mão, girando.", [
		{"t": "Devolver o Fiado e contar tudo do Tico", "id": "dev"},
		{"t": "Cobrar 'resgate' do Osvaldo pelo próprio cachorro", "id": "louco", "tag": "METE O LOUCO"}])
	if a == "dev":
		await M.desfecho("Cão de guarda devolvido", "O Osvaldo pagou uma gelada pelo 'resgate do Fiado' e jurou vingança contra o Tico. O Fiado, agradecido, roubou um espetinho do Cícero e deixou no seu pé.", {"moral": 8})
	elif await S._check(me, String(CORAGEM[me]), 0.45, 0.1, "Resgate do Fiado"):
		GS.add_money(15.0, me, "resgate do Fiado")
		await M.desfecho("Sequestro relâmpago", "O Osvaldo pagou quinze reais de resgate, xingando você até a terceira geração. O Fiado nem percebeu que foi sequestrado. Ele achou que era passeio.", {"moral": -3, String(CORAGEM[me]): 10})
	else:
		Sfx.play("latido", -3)
		await M.desfecho("O Fiado escolheu", "Na hora do resgate, o Fiado mordeu a sua barra da calça e foi pro colo do Osvaldo. Você saiu sem dinheiro, sem cachorro e com a calça rasgada.", {"moral": -4, String(CORAGEM[me]): 4})

static func _fim_colchao(S, M) -> void:
	var me: String = GS.current
	await M.say("dirceu", "PARADO! Esse colchão é MEU! Deixei tomando sol no muro! No meu tempo a gente respeitava colchão alheio!", "tico_colchao")
	var a: String = await S._menu(me, "O Seu Dirceu está de chinelo, com o joelho estalando de raiva. O colchão ainda tem o formato do corpo dele.", [
		{"t": "Devolver o colchão e pedir desculpa", "id": "dev"},
		{"t": "Dizer que o colchão te escolheu", "id": "louco", "tag": "METE O LOUCO"}])
	if a == "dev":
		GS.setf("fofoca_beto", true)
		await M.desfecho("Colchão devolvido", "Ele aceitou o colchão de volta e, de gratidão, te contou uma fofoca: 'o Beto do Rolo deve três meses de pensão pra ex-sogra. Guarda isso pro domingo.' Depois reclamou que você devolveu torto.", {"moral": 6})
	elif await S._check(me, S._asp_papo(me), 0.45, 0.1, "Colchão escolhido"):
		await M.desfecho("O colchão escolheu", "Você convenceu o Dirceu que o colchão 'tem memória e escolheu um dono novo'. Ele ficou tão impressionado que te deu o travesseiro também. Agora ele dorme na rede e conta pra todo mundo do colchão místico, que no tempo dele colchão não escolhia ninguém.", {"moral": 2, S._asp_papo(me): 10})
	else:
		await M.desfecho("Colchão de volta pra casa", "O Dirceu levou o colchão nas costas, joelho estalando a cada passo, contando pra rua inteira que você é 'receptador de colchão'. Choveu no caminho. O colchão também.", {"moral": -4})

static func _fim_caderneta(S, M) -> void:
	var me: String = GS.current
	if me == "osvaldo":
		await M.desfecho("Comprou o próprio caderno", "O Seu Osvaldo pagou pra ter de volta a caderneta que já era dele. Ficou tão bravo que cobrou o Tico na hora: ele devia onze reais de fiado. O Tico pagou com o próprio dinheiro da venda.", {"moral": 6, "pulso": 6})
		return
	await M.say("osvaldo", "ESSA CADERNETA É MINHA! O que ela tá fazendo na sua mão?! Trinta anos de fiado, e você comprou do TICO?!", "tico_caderneta")
	var a: String = await S._menu(me, "O Seu Osvaldo está entre a raiva e o alívio. Ele ainda não sabe que, se não fosse você, ela estaria com o Beto.", [
		{"t": "Devolver e explicar que salvou ela do Beto", "id": "dev"},
		{"t": "Apagar a sua dívida antes de devolver", "id": "louco", "tag": "METE O LOUCO"}])
	if a == "dev":
		await M.desfecho("Herói do fiado", "Quando entendeu, o Osvaldo te deu um abraço de urso e apagou metade da sua dívida. A outra metade ele dobrou, 'pelo susto'. Mas apagou metade.", {"moral": 10})
	elif await S._check(me, S._asp_papo(me), 0.4, 0.1, "Borracha no fiado"):
		await M.desfecho("A borracha da sorte", "Você apagou o seu nome com a borracha do lápis e devolveu sorrindo. O Osvaldo nem percebeu. Só vai perceber quando for cobrar e achar uma página em branco escrito 'Deus pagará'.", {"moral": 3, S._asp_papo(me): 10})
	else:
		await M.desfecho("Pego no flagra", "O Osvaldo viu você apagando. Ele tomou a caderneta, reescreveu a sua dívida em caneta vermelha e embaixo colocou: 'ESSE APAGA'. Agora é o primeiro nome do caderno.", {"moral": -5})

## Os donos voltam procurando as coisas (pedido do André, 21/12): o Prefeito atrás do aspirador da campanha.
static func prefeito_volta(S, M) -> bool:
	var me: String = GS.current
	var quem: String = String(GS.f("tico_comprou_aspirador", ""))
	if quem == "" or GS.f("pref_aspirador", false): return false
	GS.setf("pref_aspirador", true)
	await M.say("prefeito", "Maninho! Sumiu o aspirador da campanha! Eu aspirava os santinho da calçada pra distribuir de novo! Economia é tudo! Tu viu um aspirador por aí?", "tico_asp0")
	var a: String = await S._menu(me, "O Prefeito Zé Promessa está com um santinho amassado em cada mão e cara de quem vai fazer discurso.", [
		{"t": "Confessar que comprou do Tico", "id": "conf"},
		{"t": "Dizer que viu o Tico vendendo pro Beto", "id": "louco", "tag": "METE O LOUCO"}])
	if a == "conf":
		await M.say("prefeito", "Comprou do Tico?! Então é meu eleitor, maninho! Fica com ele, fica! Mas no domingo tu vota em mim, que eu te dou o carregador!", "tico_asp1")
		await M.desfecho("Aspirador eleitoral", "Você ficou com um soprador de folha, um boné de campanha e a promessa de um carregador que não existe. Pelo menos foi honesto. O Prefeito achou isso esquisitíssimo.", {"moral": 6})
	elif await S._check(me, S._asp_papo(me), 0.45, 0.1, "Jogar a culpa no Beto"):
		await M.desfecho("Escândalo no bairro", "O Prefeito foi direto pro Beto do Rolo com o Expedito filmando: 'COMPRADOR DE ASPIRADOR PÚBLICO!'. O Beto passou a tarde explicando. Ninguém acreditou nele. Você dormiu feito anjo.", {"moral": 3, S._asp_papo(me): 10})
	else:
		Sfx.play("meme_trombone", -4)
		await M.desfecho("Pego na mentira", "O Expedito tinha filmado você comprando o aspirador do Tico. Passou no Plantão às sete. O Prefeito te nomeou 'ex-eleitor' em praça pública.", {"moral": -4})
	return true

# ================================================================== ENCONTROS (os novos com o bairro)
## Conversas curtas entre os personagens novos e os antigos. Cada uma acontece uma vez no jogo,
## no máximo uma por dia, quando você fala com o personagem novo.
const ENCONTROS := {
	"dirceu": [
		["dirceu_tico", [["dirceu", "Ô TICO! Vendendo coisa na frente da minha casa?! No meu tempo até ladrão tinha vergonha!"],
			["tico", "Ladrão não, tio! Empreendedor! Ó, tenho uma antena aqui novinha. Faço barato pro senhor, cachorro."],
			["dirceu", "Essa antena é a MINHA, rapaz! Tava no meu telhado hoje de manhã!"],
			["tico", "Então já vem até instalada. É nós, tio."]]],
		["dirceu_genivaldo", [["genivaldo", "Seu Dirceu, é verdade que o senhor quase jogou no Flamengo?"],
			["dirceu", "Quase, rapaz! Passei no teste. Aí o joelho estourou no ônibus, na ida pro primeiro treino."],
			["genivaldo", "No ônibus?!"],
			["dirceu", "Freada de motorista ruim. Hoje esse joelho só serve pra avisar quando vai chover. E vai chover, viu."]]],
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
			["tico", "Eu? Tava na igreja, Expedito. Rezando pelo dono do som. Que Deus conforte ele, cachorro."],
			["expedito", "E o aspirador?"],
			["tico", "Rezei pelo dono do aspirador também. Sou muito religioso. É nós."]]],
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
		if k == "tico_expedito" and int(GS.f("tico_vendas", 0)) < 4: continue   # o Expedito cita o som e o aspirador (som é o 4º)
		if k == "dirceu_tico" and not GS.f("tico_conhece", false): continue
		if k == "dirceu_genivaldo" and int(GS.f("dia", 2)) < 3: continue
		if k == "tico_cicero" and not GS.f("cicero_conhece", false): continue
		GS.setf("enc_" + k, true); GS.setf("enc_dia", d)
		var i := 0
		for fala in (e[1] as Array):
			await M.say(String(fala[0]), String(fala[1]), "enc_%s_%d" % [k, i])
			i += 1
		return
