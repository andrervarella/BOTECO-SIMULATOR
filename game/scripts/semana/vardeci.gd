extends RefCounted
## Vardeci "Meia-Colher": o pedreiro da obra da casa do Adilson, que nunca termina.
## Personagem original. Fala errado e confiante, pede adiantamento e volta com material errado.
## A obra tem um progresso (obra_pct). Chegou em 100, entrega a obra (do jeito dele).

const PCT_INICIO := 35
const ADIANTAMENTO := 20.0
const PAGA_TIJOLO := 3.0          # por tijolo bem assentado
const COMISSAO := 0.5             # o "mestre" fica com metade

## Aspecto que sobe ao dar uma prensa e ao trabalhar na obra.
const ASP_PRENSA := {"adilson": "coragem", "tonhao": "marra", "osvaldo": "pulso"}
const ASP_BICO := {"adilson": "coragem", "tonhao": "gambiarra", "osvaldo": "paciencia"}

const OI := {
	"adilson": "Ô patrão! Chegasse na hora. Nóis tá medino as obra de zóio fechado. É ténica nova, nóis viu nas televisão.",
	"tonhao": "Tonhão! Ocê que é mecanco: as betonera pega nos tranco? Que as minha só pega rezano.",
	"osvaldo": "Seu Osvardo! Veio cobrá as cerveja ou trazê umas? Se fô trazê, as obra anda mais rápido.",
}

const DESCULPAS := [
	"Tem pobrema não, patrão! As parede tá tudo torta, mas é de proprósito. É pras chuva escorrê.",
	"As porta abre pra dentro das parede, patrão. É porta de sigurança. Os ladrão num entra. Nem o sinhô.",
	"Nóis ia vim onti, mas a véia minha vó morreu. Di novo. É as tercera esse ano, patrão. Famía grande só dá pobrema.",
	"As tomada ficô dentro do bóquis do chuvero. É mudérno, patrão. Ocê toma banho e carrega os celulá, tudo junto.",
	"Os piso tem caimento pros quarto. Quando chovê, o sinhô nem carece alevantá pra bebê as água.",
	"As janela do banhero dá pras sala do vizinho. Mas ó: ele tamém num gostô.",
	"Sobrô uns cano, patrão. Nóis num sabe da onde. Mas se num tá vazano, é porque num era importantche.",
	"Os nívi tava certo, patrão. Quem tava torto era eu. Sesta-fera é assim memo.",
	"Nóis num atrasô não, patrão. As obra é que cumeçô cedo demais.",
	"O orçamento era quinhentos. Aí nóis viu que o sinhô tem geladera de duas porta. Agora é mil.",
	"As parede tá fora dos esquadro? Vira as cabeça, patrão. Viu? Retinha.",
	"Nóis esqueceu de pô as porta dos banhero. Mas ó: entra pelas janela, que é mais ventilado.",
	"Os servente foi buscá os cimento na segunda-fera. De qual ano, nóis num perguntô.",
	"Fartô água, fartô luz e fartô vergonha. As duas primera já vortô.",
	"Cinco hora, patrão! As cuié caiu das mão sozinha. Nóis nem percebe, é os corpo que sabe.",
	"Se nóis terminá as obra, o sinhô num vorta mais. Nóis vai ficá cum sodade.",
]

const MATERIAL_ERRADO := [
	"Comprei os azuleijo! É de pissina, com os gorfinho. Teu banhero vai sê os único do bairro com vida marítma.",
	"Num tinha tijolo de seis furo. Nóis truxe de oito. Fica mais ventilado, patrão.",
	"Nóis truxe as pia! É de lanchonete, mas cabe três pessoa lavano as mão junto.",
	"As têia é quase de barro. É de isopô, mas pintado ninguém arrepara.",
	"Comprei as porta. É de geladera, mas fecha que é uma beleza. E acende as luzinha.",
]

## A prensa colou: ele trabalha (um pouco).
const PRENSA_OK := [
	"Tá bão, tá bão! Carece de gritá não. Nóis vai batê as massa agorinha... dispois do cafezim.",
	"Carma, patrão! Óia nóis pegano as cuié. Tá veno? Isso aqui é trabaio.",
]
## A prensa não colou: ele se ofende.
const PRENSA_FALHA := [
	"Ah, é ansim? Então nóis vai tirá uns dia pra cuidá das saúde mentar. No bar do Osvardo.",
	"Ofendeu os profissionar! Pedrero tamém tem sentimento, viu? Hoje nóis num bota mais um tijolo.",
]

const ENTREGA := "Prontim, patrão! As obra tá tudo entregada! Só num abre as janela do banhero, que ela dá pras sala. E as escada acaba nos teto, mas isso aí é xarme."

static func pct() -> int:
	return int(GS.f("obra_pct", PCT_INICIO))

static func pronta() -> bool:
	return pct() >= 100

static func asp(tab: Dictionary, me: String) -> String:
	return tab.get(me, "moral")
