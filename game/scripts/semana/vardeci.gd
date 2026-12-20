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
	"adilson": "Ô patrão! Chegou na hora. Tô fazendo a medição da obra de zóio fechado. É técnica nova, vi na televisão.",
	"tonhao": "Tonhão! Tu que é mecânico: betonera pega no tranco? Porque a minha só pega rezando.",
	"osvaldo": "Seu Osvaldo! Veio cobrá a cerveja ou trazê uma? Se fô trazê, a obra anda mais rápido.",
}

const DESCULPAS := [
	"Fica bão, patrão! A parede tá torta, mas é de propósito. É pra chuva escorrê.",
	"A porta abre pra dentro da parede, patrão. É porta de segurança. Ladrão num entra. Nem o sinhô.",
	"Eu ia vim ontem, mas minha vó morreu. De novo. É a terceira esse ano, patrão. Família grande.",
	"A tomada ficô dentro do box do chuvero. É moderno, patrão. Toma banho e carrega o celulá.",
	"O piso tem caimento pro quarto. Quando chovê, o sinhô nem precisa levantá pra bebê água.",
	"A janela do banhero dá pra sala do vizinho. Mas ó: ele também num gostô.",
	"Sobrô um cano, patrão. Num sei de onde. Mas se num tá vazano, é porque num era importante.",
	"O nível tava certo, patrão. Quem tava torto era eu. Sexta-fera é assim memo.",
]

const MATERIAL_ERRADO := [
	"Comprei o azulejo! É de piscina, com golfinho. Teu banhero vai sê o único do bairro com vida marinha.",
	"Num tinha tijolo de seis furo. Trouxe de oito. Fica mais ventilado, patrão.",
	"Trouxe a pia! É de lanchonete, mas cabe três pessoa lavano a mão junto.",
	"As teia é quase de barro. É de isopor, mas pintado ninguém repara.",
	"Comprei a porta. É de geladera, mas fecha que é uma beleza. E acende a luzinha.",
]

## A prensa colou: ele trabalha (um pouco).
const PRENSA_OK := [
	"Tá bom, tá bom! Num precisa gritá. Vô batê a massa agora... dispois do cafezinho.",
	"Carma, patrão! Óia eu pegano a colher. Tá veno? Isso aqui é trabaio.",
]
## A prensa não colou: ele se ofende.
const PRENSA_FALHA := [
	"Ah, é assim? Então vô tirá uns dia pra cuidá da minha saúde mentar. No bar do Osvaldo.",
	"Ofendeu o profissionar! Pedrero também tem sentimento, viu? Hoje num boto mais um tijolo.",
]

const ENTREGA := "Pronto, patrão! Obra entregue! Só num abre a janela do banhero, que ela dá pra sala. E a escada termina no teto, mas isso é charme."

static func pct() -> int:
	return int(GS.f("obra_pct", PCT_INICIO))

static func pronta() -> bool:
	return pct() >= 100

static func asp(tab: Dictionary, me: String) -> String:
	return tab.get(me, "moral")
