extends RefCounted
class_name Variado
## PIADA QUE NÃO SE REPETE (22/12/2026): medido em 7 semanas do robô, 26% do que se lia na semana era texto repetido.
## Aqui cada fala, menu ou cartão que volta ganha outra versão na 2ª, 3ª... vez. A 1ª vez é sempre a original.
## Quem chama é o main (say, choose e desfecho). A voz da versão nova vem do falas.json; sem gravação, fica só escrita.

const FALA := {
	# Vardeci
	"Ô patrão! Chegasse na hora. Nóis tá medino as obra de zóio fechado. É ténica nova, nóis viu nas televisão.": [
		"Patrão! O sinhô chegô cedo. Nóis tamém chegamo. Nas rede.",
		"Num arrepara as bagunça, patrão. As bagunça é as obra."],
	"Tonhão! Ocê que é mecanco: as betonera pega nos tranco? Que as minha só pega rezano.": [
		"Tonhão! Mimpresta as chave treze? As minha nóis usô de prumo e ela caiu pra dentro das parede.",
		"Tonhão, meu fio! Dá uma oiada nessa parede. Tá fazeno o mesmo baruio do teu Del Rey."],
	"Seu Osvardo! Veio cobrá as cerveja ou trazê umas? Se fô trazê, as obra anda mais rápido.": [
		"Seu Osvardo! Se veio por causo das conta, nóis tá de capacete. Num tá iscutano nada.",
		"Ô Seu Osvaldo! Tava falano do sinhô agorinha. Bem. Quer dizê... tava falano."],
	"Pega as cuié e assenta aí. Nóis supervéisiona daqui da rede, que é onde os mestre fica.": [
		"Vai assentano aí que nóis fica de zóio. Zóio fechado, mas ligero."],
	"Bão sirviço! As outra metade é as comissão do mestre. O mestre é eu.": [
		"Ficô bão! As metade é tua, as metade é do sindicado. O sindicado é eu."],
	# Tonhão
	"TRIIIIM! TRIIIIM! ...Oxe, é a Nalva. Se eu não atender é pior, meu rei. Se eu atender também.": [
		"TRIIIIM! É a Nalva de novo. Até o toque do telefone tá bravo, meu rei.",
		"TRIIIIM! Três toques já é advertência. Quatro é o chinelo.",
		"TRIIIIM! Se eu jogar esse celular no óleo, ela liga pro óleo.",
		"TRIIIIM! Hoje nem tocou alto. Isso me deu mais medo."],
	# Paredão
	"Ô, o do Del Rey! Aqui é casa de família, parceiro... família grande. Entrada é dez conto.": [
		"Tu de novo, parceiro? A Tia Neide já separou tua cadeira. É a que balança. Dez conto."],
	"Tonhão! A Tia Neide falou que tu ainda deve o conserto do ventilador. Entrada é dez conto, e o ventilador é outro assunto.": [
		"Tonhão, o ventilador caiu ontem. Em cima da jukebox. Dez conto, e tu não olha pra cima."],
	"Seu Osvaldo?! Aqui ninguém anota fiado, hein. Quem anota é a Tia Neide, e ela anota a lápis. Entrada é dez conto.": [
		"Seu Osvaldo! Veio espiar a concorrência? Concorrência paga dez conto também."],
	# Expedito
	"Atenção, bairro! Olha quem tá aqui: o homem do Del Rey que nunca fica pronto. Seis meses na oficina! Seeeis meses! É verdade? ...Ele disse que é verdade.": [
		"Voltamos com ele, o homem da mala! O povo pergunta: cadê a geladeira, Adilson? ...Ele tá emocionado, minha gente!",
		"Exclusivo! Ele voltou ao local da entrevista! Ou tem notícia, ou tem saudade!"],
	"Plantão do Expedito! Tô aqui com o mecânico mais devagar do Brasil. O cliente deixa o carro de manhã e busca no Natal. Qual Natal? Ninguém sabe!": [
		"Olha ele aí, o doutor da graxa! Entrou carro, saiu desculpa! Quantas hoje, Tonhão? ...Ele perdeu a conta, minha gente!"],
	"Atenção! O dono do bar em pessoa! O homem que anota o fiado a lápis pra poder apagar depois. É verdade, Seu Osvaldo? ...Ele não negou!": [
		"De novo o dono do bar! Seu Osvaldo, o bigode é natural? ...Ele mandou eu perguntar pra minha mãe, minha gente!"],
	"Atenção! Eu tenho uma revelação exclusiva, que vai mudar esse bairro pra sempre...": [
		"Agora vai! Mandei o carro do ovo pra outra rua! A revelação é a seguinte..."],
	"...Perdi o furo! Corta! Grava de novo!": ["Esse ovo tá me perseguindo! Corta! CORTA!"],
	"Olha o ovo! Trinta ovo é dez real! Ovo branco, ovo vermelho, ovo de granja e ovo de procedência duvidosa! Corre, Dona Maria, que o motorista não tem freio!": [
		"Olha o ovo! Voltou o ovo! Quem comprou, reclame! Quem não comprou, chore!"],
	# menus que voltam (texto do narrador ou do cenário, sem voz)
	"A Nalva tá esperando. O cliente também. O Fiado também, mas ele espera qualquer coisa.": [
		"Dá pra ouvir a respiração dela. Dá pra ouvir o chinelo também.",
		"O cliente ofereceu um copo d'água pro Tonhão. De pena.",
		"Do outro lado da linha, três crianças idênticas cantam: 'tá ferrado'.",
		"O Fiado abaixou as orelhas. Cachorro sente essas coisas."],
	"E agora, Adilson? O que você fizer aqui cai na tarde do Tonhão e na noite do Osvaldo.": [
		"O Adilson olha pros dois lados. Decisão pequena, estrago grande: o Tonhão e o Osvaldo que se virem depois.",
		"Quem empurra a primeira pedra é o Adilson. Quem junta os caquinhos são os outros dois."],
	"O Tonhão coça a cabeça. Isso vai dar ruim pra alguém. Resta saber pra quem.": [
		"O Tonhão limpa a mão no pano. O pano fica mais limpo que a mão.",
		"O Tonhão tá pensando. Dá pra ouvir a engrenagem. Falta óleo."],
	"O Osvaldo respira fundo e enxuga o mesmo copo pela décima vez.": [
		"O Osvaldo fecha a caderneta devagar. Quando ele fecha devagar, é pior.",
		"O Osvaldo olha pra vassoura. A vassoura olha pro Osvaldo."],
	"E agora?": ["Responde rápido, que tem gente olhando.", "O bairro parou pra ver.", "Qual vai ser?", "Pensa bem. Ou não pensa, que é mais divertido."],
	"E aí? Vai entrar ou vai ficar de enfeite na calçada?": [
		"O Paredão cruzou os braços. São dois braços, mas parecem quatro.",
		"A luz rosa pisca. Metade da rua tá fingindo que não te viu."],
	"E aí, meu bem? Aqui quem não consome, consome a paciência da Tia Neide.": [
		"O ventilador gira torto, a jukebox engasga e a Tia Neide conta moeda sem olhar pra moeda.",
		"Tem um vizinho teu atrás da cortina. Vocês dois vão fingir que não."],
	"Tá no ar! Bira FM, a rádio do bairro! Fala, ouvinte!": [
		"Voltamos com a Bira FM, a rádio que pega até no liquidificador! Fala, ouvinte!",
		"Tá começando o Fala Que Eu Espalho! Já tá ao vivo, hein! Quem fala?",
		"Bira FM, noventa e nove vírgula alguma coisa! Diga, meu ouvinte fiel! Você é o único!"],
	"E aí? Tem novidade pro Plantão ou veio só aparecer na televisão?": [
		"A câmera é de papelão, mas a pressão é de verdade.",
		"O Expedito ajeita a gravata em cima da regata e aproxima o microfone. Bem mais do que precisa.",
		"O cinegrafista é o sobrinho dele. Tá gravando com a tampa na lente."],
	"Ô rapaz, chega aqui! Serviço lá em casa. Eu mando, você faz, e no fim eu falo que ficou ruim. Combinado?": [
		"O Seu Dirceu arrastou a cadeira de praia dois palmos. Seguindo a sombra e você.",
		"O joelho do Seu Dirceu estalou. Vai chover, ou ele vai contar uma história. Talvez os dois."],
	"Na TV: ATLÉTICO PINDURA x ESPORTE CLUBE SAIDEIRA. O bar rachou no meio.": [
		"Na TV: jogo de volta. O juiz é o mesmo, a mãe dele já foi citada duas vezes.",
		"Na TV: Pindura e Saideira de novo. O campeonato só tem dois times."],
	"A Casa das Primas abre na quinta-feira. A Tia Neide tá trocando o forro do sofá.": [
		"Ainda não abriu, parceiro. Bater mais forte não adianta a quinta-feira."],
	"Fala, Tonhão. A peça chegou ou é só sede?": ["Limpa essa mão no macacão, não no meu balcão.", "O de sempre? O de sempre tá na caderneta."],
	"Ih... o Osvaldo tá vindo com a caderneta.": ["Disfarça que ele tá fazendo conta.", "Se ele perguntar, eu morri."],
	"Aqui é jornalismo sério. Sério, mas engraçado.": ["Se eu errar, foi a fonte. Se acertar, fui eu."],
	"Rápida ou de verdade, sô?": ["Curtinha ou comprida, sô?"],
	"O bar inteiro olha pra você.": ["O bar fez silêncio. Até a mosca pousou pra ouvir."],
	"Ninguém nunca fez isso por mim. Tu salvou meu fígado, irmão.": ["De novo? Meu fígado já te chama de padrinho, irmão."],
	"Hum... desconversou, né? Tá bom, tá bom...": ["Fugiu pela tangente, foi? Anotei, viu, rapáiz."],
	"Escapou, foi? Esse aí é liso que nem sabão.": ["Rapáiz, tu tá treinando em casa, é?"],
	"Oxe! Virou o jogo em cima de mim... respeito, rapáiz!": ["Oxe, de novo? Eu criei um monstro, rapáiz!"],
	"Oi, sumido! Ou é a primeira vez? Todo mundo diz que é a primeira vez.": ["Oi, sumido! Sumido desde ontem."],
	"Amanhã eu boto. Amanhã é um dia lindo pra botar dinheiro na lata.": ["Hoje não. A lata tá de dieta."],
	"O Del Rey brilha (de poeira). O que fazer?": ["O Del Rey te olha com um farol só. O outro tá olhando pra padaria.", "Tem um passarinho morando na antena do Del Rey. Ele já chama de casa."],
}

const CARTAO := {
	"Ouvido de Tupperware": ["Guardou na gaveta de cima, junto com as que você jurou não contar.",
		"Quem contou pediu segredo. Quem contou pra quem contou também tinha pedido.",
		"Fofoca fresca dura dois dias. Três, se tampar.",
		"Você balançou a cabeça com cara de quem já sabia. Não sabia.",
		"Mais uma. Teu ouvido já devia cobrar aluguel."],
	"Servente de luxo": ["Parede de pé, coluna torta. A coluna é a sua.",
		"O Vardeci conferiu no olho, fechou o olho e aprovou.",
		"Ficou tão reto que o Vardeci desconfiou e mediu de novo. Com o chinelo."],
	"Mestre de obras por cinco minutos": ["Assentou mais três. O Vardeci disse que tava torto. Torto tava o Vardeci.",
		"O Vardeci bateu palma de dentro da rede. Sem abrir o olho."],
	"Ofendeu o profissional": ["Ofendeu de novo. Dessa vez ele levou a rede junto, em protesto.",
		"O Vardeci abriu chamado no sindicato. O sindicato é ele. Ganhou."],
	"A obra andou!": ["Duas fiadas numa tarde. O Vardeci pediu pra não espalhar, que pode virar costume.",
		"Andou de novo! O vizinho ligou pra família: 'vem ver, que não acontece duas vezes'."],
	"Patrão compreensivo": ["Você entendeu o lado dele. O lado dele é deitado.",
		"Trocaram um aperto de mão. A tua grudou no cimento."],
	"Adiantamento": ["Foi de novo pra loja, com o teu dinheiro e a mesma lista. Do outro lado do papel agora tem um jogo da velha."],
	"Blefe histórico": ["O Firmino jurou que dessa vez pagava pra ver. Viu o próprio pé, já na calçada.",
		"O Firmino agora vem pro truco de tênis de corrida. Nunca se sabe."],
	"Coluna do Osvaldo": ["Travou de novo. O Osvaldo passou o resto da noite cumprimentando o chão."],
	"Virou sócio da dívida": ["O Nelsinho pediu o megafone 'só pra responder' e anunciou que a dívida agora é franquia. Já tem dois interessados."],
	"Pagou de vergonha": ["Pagou mais um pedaço. Nesse ritmo ele quita na próxima Copa."],
	"Lata cantada": ["Cantou a segunda parte do hino. Ninguém sabia que tinha. Pagaram pra não descobrir a terceira.",
		"Dessa vez cobraram pra deixar ele parar. E ele ainda deu bis."],
	"Desafinou a lata": ["Subiu meio tom e o copo do Firmino rachou. Quase descontaram o copo da lata.",
		"O Fiado uivou junto. Foi quem chegou mais perto da nota."],
	"Empate técnico": ["O Zé Maria olhou pra você. Você olhou pro Zé Maria. O torresmo esfriou.",
		"Ele guardou a piada no bolso da camisa, do lado da caneta que não escreve."],
	"Sacou a cilada": ["Você riu antes dele terminar. Pro Zé Maria, isso é desrespeito à profissão.",
		"Escapou por uma sílaba.", "O Zé Maria pediu o VAR."],
	"Caiu na do Zé Maria!": ["O bar riu por ordem de chegada.", "Até o Fiado entendeu antes de você.", "O Osvaldo anotou na caderneta: 'caiu de novo'."],
	"Quebrou o Zé Maria!": ["O Zé Maria pediu a conta. Ele nunca paga a conta. Foi sério."],
	"Taxa de ofensa": ["Caiu na mesma conversa. O Tonhão já tinha deixado o recibo preenchido."],
	"Sofrência no talo": ["O Genivaldo pediu a mesma música quatro vezes. Na quinta, a sanfona pediu água.",
		"Hoje até o freezer chorou. É defeito, mas combinou."],
	"Respeito de bêbado": ["Ele te chamou de irmão, de pai e de Osvaldo. Tudo no mesmo abraço."],
	"Pagou a conta dele": ["A conta do Genivaldo agora tem o teu CPF e a letra dele."],
	"Barrado na porta": ["O Paredão nem levantou. Abriu um olho. Bastou."],
	"Serviço de boteco": ["Trocou um pedido. O freguês bebeu o que veio e disse que era isso mesmo.", "Saiu tudo certo, menos o que saiu errado. Na média, dá pra chamar de serviço."],
	"Balcão de ouro": ["O Osvaldo foi tão rápido que o Firmino achou que era outro bar.", "Copo cheio, mesa limpa, troco certo. O bairro ficou preocupado."],
	"Pediu cerveja, veio torresmo": ["Trocou tudo de novo. O Firmino pediu a conta e recebeu uma coxinha. Pagou a coxinha."],
	"PF do Osvaldo": ["O feijão é o mesmo de ontem. O Osvaldo chama de 'maturado'.", "Veio um ovo a mais. O Osvaldo pediu pra não acostumar."],
	"Pegou no tranco": ["Desceu, tossiu e pegou. O Vardeci já tinha tirado a areia do caminho. E a rede."],
	"Frango de padaria": ["Mais um frango. Dessa vez sobrou o pescoço e o saquinho da farofa. O Tonhão comeu os dois."],
	"Mecânico vidente": ["De olho fechado outra vez. O cliente fechou junto, de medo."],
	"Apertou o dedo": ["Apertou outro dedo. Agora os dois combinam."],
}

static func _vez(chave: String) -> int:
	var d: Dictionary = GS.f("vd_n", {})
	var n: int = int(d.get(chave, 0))
	d = d.duplicate(); d[chave] = n + 1
	GS.setf("vd_n", d)
	return n

## Versão da vez: 0 = original, depois as outras; acabou a lista, roda só entre as novas.
static func _pega(original: String, L: Array, chave: String) -> String:
	if L.is_empty(): return original
	var n := _vez(chave)
	return original if n == 0 else String(L[(n - 1) % L.size()])

static func fala(text: String) -> String:
	if GS.step != "semana" or not FALA.has(text): return text
	return _pega(text, FALA[text], "f" + str(text.hash()))

static func cartao(title: String, text: String) -> String:
	if GS.step != "semana" or not CARTAO.has(title): return text
	return _pega(text, CARTAO[title], "c" + title)

## Sorteio sem repetir: devolve um índice de 0 a n-1 que ainda não saiu; quando todos saíram, começa de novo.
static func sorteia(chave: String, n: int) -> int:
	if n <= 1: return 0
	var d: Dictionary = (GS.f("vd_saco", {}) as Dictionary).duplicate()
	var foi: Array = (d.get(chave, []) as Array).duplicate()
	var livres := []
	for i in n:
		if not foi.has(i) and not foi.has(float(i)): livres.append(i)
	if livres.is_empty():
		var ult: int = int(foi.back())
		foi = [ult]
		for i in n:
			if i != ult: livres.append(i)
	var k: int = livres[randi() % livres.size()]
	foi.append(k); d[chave] = foi
	GS.setf("vd_saco", d)
	return k

## Quem o bairro cumprimenta hoje. As duas primeiras de cada um são as antigas (a 1ª tem voz própria no semana.gd).
const OI := {
	"firmino": ["Senta aí, minino. Ou vai ficar em pé que nem poste, sô?", "Uai, no meu tempo truco era trem sério. Hoje é trem sério também.",
		"Ocê de novo? Tô começando a gostar de ocê, uai. Num conta pra ninguém.", "Chega mais, sô. Tô aqui ganhando de mim mesmo no truco."],
	"gumercindo": ["Bah, tchê! Chega mais que a cuia tá cheia.", "Deus anda devagar, mas tu tá parado mesmo.",
		"Aprochega, vivente. Mas limpa o pé, que o galpão é de respeito.", "Bah, tu some três horas e já me dá saudade, tchê."],
	"genivaldo": ["Eu não tô bêbado... eu tô sentimental.", "Senta... me conta tua vida que eu esqueço a minha.",
		"Hic! Ó ele aí! Ou é dois de você, daí?", "Eu parei de beber, piá. Parei agorinha. Já voltei."],
	"naldo": ["Meu coração é um disco arranhado, irmão. Toca a mesma dor.", "Hoje eu canto até a ex chorar.",
		"Compus uma nova, sô. Chama 'Ela Levou Até o Chuveiro'.", "Tô bem, uai. Só choro em dó menor."],
	"nelsinho": ["Qual foi, meu camarada? Tenho um negócio da China. Da China de Caxias, malandro.", "Fala baixo que o Osvaldo tá olhando a caderneta.",
		"Fala, sangue bom! Te devo alguma coisa? Não? Então senta.", "Se perguntarem, tu não me viu, rapá. Se pagarem, tu viu."],
	"beto": ["Faz uma proposta! Qualquer proposta!", "Tô pensando em vender a caminhonete. Pra mim mesmo.",
		"Ôrra, meu, compro essa tua camisa agora. Com você dentro."],
	"tonhao": ["Fala, chefia. Se for cobrança, eu tô em reunião.", "Tô descansando a vista. Mecânico também é gente.",
		"Oxe, tá pronto já! Só falta começar.", "Se for carro, volta amanhã. Se for cerveja, é agora."],
}
static func oi(pid: String) -> Array:
	var L: Array = OI.get(pid, ["E aí?"])
	var i := sorteia("oi_" + pid, L.size())
	return [L[i], i]

## Conselhos do gaúcho: [fala, o que ficou, chave de voz antiga]
const CONSELHO := [
	["O segredo do churrasco é o mesmo da vida: muito sal e ninguém mexendo no teu fogo.", "Você não entendeu nada, mas saiu se sentindo mais sábio. E com cheiro de fumaça.", ""],
	["Bah, quem empresta dinheiro pra amigo perde os dois. Eu perdi três.", "Ele falou olhando pro Nelsinho. O Nelsinho olhou pro teto. Na rua não tem teto.", "empresta"],
	["Tchê, mulher e carro: quanto mais tu mexe, mais estraga.", "Lá da oficina, o Tonhão concordou com a parte do carro. Baixinho.", ""],
	["Dívida é que nem bergamota, vivente. Tu começa por um gomo e quando vê tá com a mão toda suja.", "Você saiu com fome, com culpa e com cheiro de bergamota.", ""],
	["Homem que discute com freezer perde a razão e ainda fica sem gelo, tchê.", "Você anotou num guardanapo. O guardanapo era a conta dele.", ""],
	["Quem acorda cedo toma mate sozinho. Quem acorda tarde toma o mate dos outro.", "Você decidiu acordar tarde. Já acordava.", ""],
	["Cavalo dado não se olha os dente, guri. Mas Del Rey dado, olha tudo.", "O Del Rey ouviu lá da rua e engasgou.", ""],
]
