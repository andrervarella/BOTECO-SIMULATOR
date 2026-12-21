extends RefCounted
## DOMINÓ DO DIA (21/12/2026): a escolha do Adilson de manhã vira o problema do Tonhão à tarde
## e a confusão do Osvaldo à noite. Quarta, sexta e sábado. Cada passo tem as duas saídas prontas.
## Formato de cada desfecho: [título, texto, aspectos, dinheiro, amizade].
## A tarde e a noite seguem o galho que a manhã escolheu.

const DIAS := {
	3: {"titulo": "O bilhete do avestruz",
		"manha": {"cena": "Na calçada da padaria, um bilhete do jogo do bicho: AVESTRUZ, na cabeça, premiado. No verso, escrito à caneta: 'NELSINHO'.",
			"ops": [["Devolver pro Nelsinho", ""], ["Receber o prêmio no lugar dele", "METE O LOUCO"]],
			"res": [["Bicho honesto", "O Nelsinho chorou, abraçou o Adilson e deu cinco reais de comissão. O prêmio era cento e vinte. A gratidão do Nelsinho tem limite, e o limite é cinco.", {"honestidade": 12, "moral": 5}, 5.0, 0],
				["Avestruz no bolso", "O bicheiro pagou vinte em dinheiro e o resto em ficha da quermesse. O Adilson tá com cem fichas no bolso e um Nelsinho procurando bilhete no bairro inteiro, inclusive dentro do bueiro.", {"malandragem": 15, "honestidade": -10}, 20.0, 0]]},
		"tarde": [
			{"pid": "nelsinho", "fala": "Qual foi, TONHÃO! Ganhei no bicho, rapá! Quero botar um turbo na minha Biz. Tenho cento e quinze conto e muita fé, tá ligado?",
			 "ops": [["Instalar um turbo de cano de PVC (R$ 40)", "METE O LOUCO"], ["Ser honesto: 'Biz não leva turbo, Nelsinho'", ""]],
			 "res": [["Turbo de PVC", "O turbo assobia igual chaleira. O Nelsinho jura que tá a 200 por hora. Tá a 30. Uma senhora de andador ultrapassou ele na subida. Ele pagou feliz.", {"gambiarra": 12, "honestidade": -8}, 40.0, 0],
				["Mecânico honesto", "O Nelsinho foi no Juvenal da outra rua, que instalou DOIS turbos. A Biz agora só anda de ré. O Nelsinho diz que é 'modo estacionamento'.", {"honestidade": 12, "moral": 4}, 0.0, 0]]},
			{"pid": "nelsinho", "fala": "Qual foi, Tonhão? Alguém pegou meu bilhete do avestruz, mermão. O Adilson falou que tu tava na padaria hoje cedo. Hein? Hein?",
			 "ops": [["Jurar inocência pela alma da sogra", ""], ["Dedurar o Adilson", "BOTA PILHA"]],
			 "res": [["Pela alma da sogra", "A sogra do Tonhão tá viva e tava ouvindo atrás da porta da oficina. Saiu de lá com um chinelo. O Nelsinho acreditou no Tonhão na hora. Agora ele tem medo da sogra.", {"labia": 10, "moral": 2}, 0.0, 2],
				["Dedo-duro de macacão", "O Nelsinho saiu atrás do Adilson com um rodo. O Adilson se escondeu dentro do Del Rey. O Del Rey não tranca. Foi uma cena.", {"marra": 10, "moral": -4}, 0.0, -6]]}],
		"noite": [
			{"pid": "nelsinho", "fala": "RODADA PRA GERAL, OSVALDO! POR CONTA DO AVESTRUZ, RAPÁ! (ele entrou de Biz pela porta do bar)",
			 "ops": [["Servir a rodada e anotar no nome dele", ""], ["Cobrar adiantado: 'avestruz aqui é à vista'", "DUVIDO!"]],
			 "res": [["Rodada do avestruz", "Doze cervejas na conta do Nelsinho. Ele já tinha torrado o prêmio no turbo, no pastel e num relógio do Tico que só marca quarta-feira. A conta foi pra caderneta. O avestruz voou.", {"resenha": 12, "negociacao": -5}, 15.0, 0],
				["À vista, campeão", "O Nelsinho pagou adiantado, ofendido. Bebeu uma só, de raiva, e passou a noite dizendo que o Osvaldo não confia nele. O bar inteiro concordou com o Osvaldo.", {"negociacao": 12, "pulso": 8}, 9.0, 0]]},
			{"pid": "nelsinho", "fala": "PROCURA-SE BILHETE DO AVESTRUZ! Recompensa: amizade eterna! (o Adilson tá no canto, pagando tudo com ficha da quermesse)",
			 "ops": [["Aceitar ficha da quermesse como dinheiro", ""], ["Entregar o Adilson pro Nelsinho", "BOTA PILHA"]],
			 "res": [["Câmbio do Osvaldo", "Uma ficha, meia cerveja. O Padre passou, viu as fichas no caixa e benzeu o bar sem ninguém pedir. Ninguém entendeu nada, mas o caixa fechou.", {"resenha": 10, "negociacao": 6}, 12.0, 0],
				["Julgamento no balcão", "O Nelsinho e o Adilson resolveram no par ou ímpar, com o bar de plateia. O Adilson ganhou. Ficou com o prêmio E com um inimigo que sabe onde fica o sofá da pensão.", {"resenha": 8, "moral": -3}, 0.0, -3]]}]},

	5: {"titulo": "A caixa de som abandonada",
		"manha": {"cena": "Na esquina, uma caixa de som do tamanho de uma geladeira, com um papel colado: 'DOA-SE. FUNCIONA. ÀS VEZES.'",
			"ops": [["Levar de presente pro Naldo, que vive sem som", ""], ["Vender pro Tico Desapego (R$ 15)", "METE O LOUCO"]],
			"res": [["Presente do ano", "O Naldo chorou abraçado na caixa e prometeu compor uma música pro Adilson. A música é sobre o Del Rey. Tem a palavra 'guincho' no refrão.", {"moral": 10, "honestidade": 8}, 0.0, 0],
				["Negócio da China", "O Tico pagou quinze. Dez minutos depois, já tinha um cartaz: 'CAIXA DE SOM PROFISSIONAL, USADA POR ARTISTA. R$ 80'. O artista é o Adilson, que levou ela nas costas.", {"malandragem": 12, "honestidade": -6}, 15.0, 0]]},
		"tarde": [
			{"pid": "naldo", "fala": "Tonhão, meu irmão: a caixa liga, mas só pega rádio evangélica. Dá um jeito? Eu pago em show.",
			 "ops": [["Gambiarra: ligar no alternador de um Fusca", "METE O LOUCO"], ["Desmontar pra ver como funciona", ""]],
			 "res": [["Paredão de Fusca", "Agora toca tudo, mas só com o Fusca ligado do lado. O pagode vai ter cheiro de gasolina. O Naldo pagou vinte e cinco e chamou de 'som automotivo raiz'.", {"gambiarra": 15}, 25.0, 0],
				["Sobrou peça", "Desmontou, montou, sobraram três peças. A caixa toca, mas só sofrência e de trás pra frente. O Naldo achou artístico e cobrou ingresso.", {"gambiarra": 6, "moral": 3}, 0.0, 0]]},
			{"pid": "tico", "fala": "Tonhão, dá uma revisada nessa caixa? Vou vender pro Naldo por oitenta. Procedência? Caiu do caminhão. O caminhão era o Adilson.",
			 "ops": [["Revisar e cobrar comissão (R$ 20)", ""], ["Avisar o Naldo que a caixa era 'doa-se'", "BOTA PILHA"]],
			 "res": [["Sócio do rolo", "O Tonhão revisou, levou vinte e virou sócio oculto do Tico. Sócio oculto é aquele que leva a culpa quando dá errado.", {"malandragem": 10, "honestidade": -8}, 20.0, 0],
				["Desmancha-prazer", "O Naldo descobriu e foi tirar satisfação com o Tico, com o Adilson e com o papel do 'doa-se'. O papel perdeu. O Tico fugiu pelo telhado. A caixa ficou com o Tonhão de 'prova'.", {"honestidade": 12, "marra": 6}, 0.0, -4]]}],
		"noite": [
			{"pid": "naldo", "fala": "Boa noite, bairro! Som novo, volume máximo, uai! (o copo do Firmino começou a andar sozinho pelo balcão)",
			 "ops": [["Deixar o show rolar", ""], ["Puxar o fio da tomada", "DUVIDO!"]],
			 "res": [["Paredão do Naldo", "O bar lotou. Às onze a Dona Cotinha chamou a polícia. A polícia veio, pediu 'Evidências' e ficou até uma da manhã. A viatura saiu cantando.", {"resenha": 15}, 25.0, 0],
				["Fio puxado", "Silêncio. O Naldo cantou à capela, em protesto, por duas horas seguidas. Foi pior que o som. O Genivaldo pediu pra religar a tomada pelo amor de Deus.", {"pulso": 10, "resenha": -4}, 5.0, 0]]},
			{"pid": "naldo", "fala": "Osvaldo... paguei oitenta numa caixa que tava escrito DOA-SE, sô. Quero saber quem começou essa cadeia de maldade.",
			 "ops": [["Contar a verdade: foi o Adilson", ""], ["Botar a culpa no Fiado", "METE O LOUCO"]],
			 "res": [["A verdade dói (e rima)", "O Naldo compôs 'Adilson Caloteiro' em ritmo de pagode. Virou hit no bairro. O próprio Adilson canta o refrão, porque é bom.", {"honestidade": 10, "resenha": 6}, 0.0, -2],
				["O Fiado leva a culpa", "Todo mundo olhou pro Fiado. O Fiado olhou pra todo mundo. Ninguém acreditou, mas ninguém quis discutir com cachorro. O Naldo deu uma salsicha pra ele em sinal de paz.", {"resenha": 10, "honestidade": -5}, 0.0, 0]]}]},

	6: {"titulo": "O bolo da Dona Cotinha",
		"manha": {"cena": "A Dona Cotinha te entrega um bolo de chocolate pra levar na quermesse do Padre. Cheiro de domingo de vó. O estômago do Adilson roncou alto, de propósito.",
			"ops": [["Entregar o bolo intacto", ""], ["Provar só um pedacinho", "METE O LOUCO"]],
			"res": [["Entregador de confiança", "O bolo chegou perfeito. A Dona Cotinha avisou no grupo que o Adilson é 'um rapaz de Deus'. Três tias mandaram foto de sobrinha solteira.", {"moral": 10, "honestidade": 8}, 0.0, 0],
				["O pedacinho", "O pedacinho virou metade. O Adilson tapou o buraco com pão de forma e leite condensado da vendinha. O bolo ficou com formato de Del Rey. Rebaixado.", {"malandragem": 10, "honestidade": -10}, 0.0, 0]]},
		"tarde": [
			{"pid": "padre", "fala": "Tonhão, meu filho: o liquidificador da paróquia tá possuído, uai. Gira sozinho, de madrugada, e só pra trás.",
			 "ops": [["Consertar com fé e fita isolante", ""], ["Chamar a Dona Zuleide pra benzer", "BOTA PILHA"]],
			 "res": [["Milagre da fita", "Fita isolante, um tapa e uma Ave-Maria. Funcionou. O Padre pagou dez e uma bênção. A bênção não serve pra nada, mas o Tonhão guardou na carteira.", {"gambiarra": 10, "moral": 6}, 10.0, 0],
				["Guerra santa na oficina", "O Padre de um lado, a Zuleide do outro, rezando cada um mais alto. No meio da briga, o liquidificador ligou sozinho, de medo. Os dois disseram que o milagre foi deles.", {"labia": 10, "moral": -2}, 0.0, 0]]},
			{"pid": "cotinha", "fala": "Tonhão, você que é mecânico entende de remendo. Isso aqui no meu bolo foi remendado? Credo, tem pão de forma no recheio!",
			 "ops": [["Defender o amigo: 'isso aí é original de fábrica'", ""], ["Dar o laudo técnico: 'remendo de amador'", "BOTA PILHA"]],
			 "res": [["Laudo de amigo", "O Tonhão jurou que bolo de chocolate vem com pão de forma 'pra dar estrutura'. A Cotinha agora desconfia dos dois. Mas a amizade venceu.", {"labia": 8, "moral": -2}, 0.0, 6],
				["Perito do bolo", "Laudo assinado e carimbado com graxa. A Cotinha postou no grupo com foto do bolo. O Adilson parou de falar com o Tonhão por quatro horas, que é o recorde dele.", {"honestidade": 10}, 0.0, -6]]}],
		"noite": [
			{"pid": "padre", "fala": "Boa noite, Osvaldo. Vim abençoar o pagode. E me vê uma água, sô. Aquela água. A da garrafinha de rótulo de cana.",
			 "ops": [["Servir a 'água benta' do Padre", ""], ["Servir água de verdade", "DUVIDO!"]],
			 "res": [["Água benta da casa", "O Padre cantou 'Evidências' em dueto com o Naldo e deu a bênção no fiado. O bar lotou de beata. Nunca se vendeu tanto guaraná.", {"resenha": 12}, 20.0, 0],
				["Água mesmo", "O Padre olhou a água, olhou o Osvaldo, e foi pro bar do Juvenal. Agora o Juvenal tem bênção e o Osvaldo tem um copo d'água sobrando.", {"honestidade": 10, "resenha": -5}, 0.0, 0]]},
			{"pid": "cotinha", "fala": "Seu Osvaldo! Eu exijo justiça! (ela entrou no bar segurando o bolo remendado como prova do crime)",
			 "ops": [["Fazer um julgamento no balcão, com o bar de júri", "METE O LOUCO"], ["Oferecer um pudim de desculpas (R$ 10)", ""]],
			 "res": [["Tribunal do boteco", "O bar virou júri. O Genivaldo, jurado número um, comeu a prova durante a votação. Caso arquivado por falta de bolo. A Cotinha saiu jurando vingança no grupo.", {"resenha": 15, "moral": -2}, 0.0, 0],
				["O pudim da paz", "A Cotinha aceitou o pudim e a paz. Depois postou no grupo: 'o pudim do Osvaldo é de caixinha'. É. Mas ela comeu tudo.", {"negociacao": 8, "moral": 5}, -10.0, 0]]}]},
}

static func dia() -> int: return int(GS.f("dia", 2))
static func hoje() -> Dictionary: return DIAS.get(dia(), {})

## manhã: depois da 1ª ação do Adilson
static func pode_manha() -> bool:
	return GS.current == "adilson" and not hoje().is_empty() and int(GS.f("dom_m_%d" % dia(), -1)) < 0 and int(GS.f("acoes", 3)) == 2

static func manha(S, M) -> void:
	var D: Dictionary = hoje()
	var m: Dictionary = D["manha"]
	M._banner("DOMINÓ DO DIA", String(D["titulo"]))
	await M.narrate(String(m["cena"]))
	var c := await _escolhe(M, "adilson", "E agora, Adilson? O que você fizer aqui cai na tarde do Tonhão e na noite do Osvaldo.", m["ops"])
	GS.setf("dom_m_%d" % dia(), c)
	await _aplica(S, M, m["res"][c], "adilson")

## tarde: começo do turno do Tonhão, no galho que a manhã escolheu
static func pode_tarde() -> bool:
	return GS.current == "tonhao" and not hoje().is_empty() and int(GS.f("dom_m_%d" % dia(), -1)) >= 0 and int(GS.f("dom_t_%d" % dia(), -1)) < 0

static func tarde(S, M) -> void:
	var galho: int = int(GS.f("dom_m_%d" % dia(), 0))
	var b: Dictionary = hoje()["tarde"][galho]
	GS.toast.emit("DOMINÓ: o que o Adilson fez de manhã chegou na oficina", "info")
	await _fala(M, String(b["pid"]), String(b["fala"]))
	var c := await _escolhe(M, "tonhao", "O Tonhão coça a cabeça. Isso vai dar ruim pra alguém. Resta saber pra quem.", b["ops"])
	GS.setf("dom_t_%d" % dia(), c)
	await _aplica(S, M, b["res"][c], "tonhao")

## noite: começo do turno do Osvaldo
static func pode_noite() -> bool:
	return GS.current == "osvaldo" and not hoje().is_empty() and int(GS.f("dom_m_%d" % dia(), -1)) >= 0 and int(GS.f("dom_n_%d" % dia(), -1)) < 0

static func noite(S, M) -> void:
	var galho: int = int(GS.f("dom_m_%d" % dia(), 0))
	var b: Dictionary = hoje()["noite"][galho]
	GS.toast.emit("DOMINÓ: a confusão do dia caiu no balcão do Osvaldo", "info")
	await _fala(M, String(b["pid"]), String(b["fala"]))
	var c := await _escolhe(M, "osvaldo", "O Osvaldo respira fundo e enxuga o mesmo copo pela décima vez.", b["ops"])
	GS.setf("dom_n_%d" % dia(), c)
	await _aplica(S, M, b["res"][c], "osvaldo")
	GS.setf("dom_feitos", int(GS.f("dom_feitos", 0)) + 1)

## fala do personagem: o que está entre parênteses é cena (vira narração), o resto é falado
static func _fala(M, pid: String, t: String) -> void:
	var i := t.find(" (")
	if i < 0: await M.say(pid, t); return
	await M.say(pid, t.substr(0, i))
	await M.narrate(t.substr(i + 2).trim_suffix(")"))

static func _escolhe(M, pid: String, texto: String, ops: Array) -> int:
	var opts: Array = []
	for o in ops:
		var d := {"t": String(o[0])}
		if String(o[1]) != "": d["tag"] = String(o[1])
		opts.append(d)
	return await M.choose(pid, texto, opts)

static func _aplica(S, M, r: Array, pid: String) -> void:
	var din: float = float(r[3])
	if din > 0.0: GS.add_money(din, pid, "dominó do dia")
	elif din < 0.0: GS.add_money(din, pid, "dominó do dia")
	if int(r[4]) != 0: S._amz(int(r[4]), "dominó do dia")
	await M.desfecho(String(r[0]), String(r[1]), r[2], "dominó do dia", pid)
